import 'dart:async';
import 'dart:io';

import 'package:drift/isolate.dart' show DriftRemoteException;
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:path_provider/path_provider.dart'
    show getApplicationSupportDirectory, getTemporaryDirectory;
import 'package:sqlite3/sqlite3.dart' show sqlite3;
import 'package:wafferly_storage/wafferly_storage.dart';

import 'wafferly_database.dart';

/// Lifecycle state of the single app-wide Drift database.
enum WafferlyDatabaseState { notStarted, opening, opened, failed }

/// Sanitized outcome of [WafferlyDatabaseHolder.open].
///
/// Never contains file paths, exception messages, SQL or row data.
final class WafferlyDatabaseDiagnostic {
  const WafferlyDatabaseDiagnostic({
    required this.state,
    required this.reason,
    required this.elapsedMilliseconds,
    required this.inBackgroundIsolate,
    this.setting,
    this.errorType,
    this.fileExistedBefore,
    this.sqliteVersion,
    this.userVersion,
    this.foreignKeys,
    this.synchronous,
    this.busyTimeoutMilliseconds,
  });

  final WafferlyDatabaseState state;

  /// One of: opened, timeout, configuration, path, error.
  final String reason;
  final int elapsedMilliseconds;
  final bool inBackgroundIsolate;

  /// PRAGMA name, only when [reason] is `configuration`.
  final String? setting;

  /// Dart type name of the innermost cause, only when [reason] is `error`.
  final String? errorType;
  final bool? fileExistedBefore;
  final String? sqliteVersion;
  final int? userVersion;
  final int? foreignKeys;
  final int? synchronous;
  final int? busyTimeoutMilliseconds;

  String toLogLine() {
    final fields = <String>[
      'state=${state.name}',
      if (state != WafferlyDatabaseState.opened) 'reason=$reason',
      if (setting != null) 'setting=$setting',
      if (errorType != null) 'error_type=$errorType',
      'elapsed_ms=$elapsedMilliseconds',
      if (fileExistedBefore != null) 'existed_before=$fileExistedBefore',
      if (sqliteVersion != null) 'sqlite=$sqliteVersion',
      if (userVersion != null) 'user_version=$userVersion',
      if (foreignKeys != null) 'fk=$foreignKeys',
      if (synchronous != null) 'sync=$synchronous',
      if (busyTimeoutMilliseconds != null) 'busy_ms=$busyTimeoutMilliseconds',
      'bg=$inBackgroundIsolate',
    ];
    return '[wafferly.db] ${fields.join(' ')}';
  }
}

/// Resolves the absolute database file path; may create its parent directory.
typedef WafferlyDatabasePathResolver = Future<String> Function();

/// Creates the (unopened) database for an absolute file path.
typedef WafferlyDatabaseFactory =
    Future<WafferlyDatabase> Function(String absoluteFilePath);

/// Owns the single app-wide [WafferlyDatabase].
///
/// [open] runs once, never throws and is bounded by [openTimeout]. A failure
/// is non-fatal: the state becomes [WafferlyDatabaseState.failed] and the app
/// continues on Hive, which remains the source of truth. There is no
/// lifecycle close/reopen.
final class WafferlyDatabaseHolder {
  WafferlyDatabaseHolder({
    WafferlyDatabasePathResolver? resolveDatabaseFilePath,
    WafferlyDatabaseFactory? databaseFactory,
    this.openTimeout = const Duration(seconds: 10),
    void Function(String line)? log,
  }) : _resolveDatabaseFilePath =
           resolveDatabaseFilePath ?? _defaultDatabaseFilePath,
       _databaseFactory = databaseFactory ?? _defaultDatabaseFactory,
       _log = log ?? debugPrint;

  /// The application's single holder, opened once from `main`.
  static final WafferlyDatabaseHolder shared = WafferlyDatabaseHolder();

  static const DatabaseOptions storageOptions = DatabaseOptions(
    busyTimeout: Duration(milliseconds: 5000),
  );
  static const bool inBackgroundIsolate = true;

  static bool _sqliteTempDirectoryConfigured = false;

  final WafferlyDatabasePathResolver _resolveDatabaseFilePath;
  final WafferlyDatabaseFactory _databaseFactory;
  final void Function(String line) _log;
  final Duration openTimeout;

  WafferlyDatabaseState _state = WafferlyDatabaseState.notStarted;
  WafferlyDatabaseDiagnostic? _diagnostic;
  WafferlyDatabase? _database;
  Future<WafferlyDatabaseState>? _openFuture;

  WafferlyDatabaseState get state => _state;
  WafferlyDatabaseDiagnostic? get diagnostic => _diagnostic;

  /// Non-null only while [state] is [WafferlyDatabaseState.opened].
  WafferlyDatabase? get database =>
      _state == WafferlyDatabaseState.opened ? _database : null;

  /// Opens the database once. Repeated calls return the same Future.
  Future<WafferlyDatabaseState> open() => _openFuture ??= _open();

  Future<WafferlyDatabaseState> _open() async {
    _state = WafferlyDatabaseState.opening;
    final stopwatch = Stopwatch()..start();

    WafferlyDatabase? created;
    var closeIssued = false;
    void closeCreatedWithoutAwaiting() {
      final database = created;
      if (database == null || closeIssued) return;
      closeIssued = true;
      unawaited(database.close().catchError((Object _) {}));
    }

    bool? fileExistedBefore;
    final attempt = () async {
      await _configureSqliteTempDirectory();
      final path = await _resolveDatabaseFilePath();
      fileExistedBefore = File(path).existsSync();
      created = await _databaseFactory(path);
      if (_state != WafferlyDatabaseState.opening) {
        closeCreatedWithoutAwaiting();
        return null;
      }
      final database = created!;
      // Forces the open: atomic onCreate and the beforeOpen PRAGMA check.
      await database.customSelect('SELECT 1').get();
      final report = await verifyStoragePragmas(
        database,
        options: storageOptions,
        inBackgroundIsolate: inBackgroundIsolate,
      );
      final userVersionRow = await database
          .customSelect('PRAGMA user_version')
          .getSingle();
      if (_state != WafferlyDatabaseState.opening) {
        closeCreatedWithoutAwaiting();
        return null;
      }
      return (
        database: database,
        report: report,
        userVersion: userVersionRow.data.values.first as int?,
      );
    }();

    try {
      final result = await attempt.timeout(openTimeout);
      if (result != null && _state == WafferlyDatabaseState.opening) {
        _database = result.database;
        _state = WafferlyDatabaseState.opened;
        _diagnostic = WafferlyDatabaseDiagnostic(
          state: WafferlyDatabaseState.opened,
          reason: 'opened',
          elapsedMilliseconds: stopwatch.elapsedMilliseconds,
          inBackgroundIsolate: inBackgroundIsolate,
          fileExistedBefore: fileExistedBefore,
          sqliteVersion: result.report.sqliteVersion,
          userVersion: result.userVersion,
          foreignKeys: result.report.foreignKeys,
          synchronous: result.report.synchronous,
          busyTimeoutMilliseconds: result.report.busyTimeoutMilliseconds,
        );
      }
    } on TimeoutException {
      attempt.ignore();
      _fail(
        reason: 'timeout',
        elapsedMilliseconds: stopwatch.elapsedMilliseconds,
        fileExistedBefore: fileExistedBefore,
      );
      closeCreatedWithoutAwaiting();
    } catch (error) {
      final cause = _innermostCause(error);
      _fail(
        reason: switch (cause) {
          StorageConfigurationException() => 'configuration',
          InvalidStoragePathException() || FileSystemException() => 'path',
          _ => 'error',
        },
        setting: cause is StorageConfigurationException ? cause.setting : null,
        errorType:
            cause is StorageConfigurationException ||
                cause is InvalidStoragePathException ||
                cause is FileSystemException
            ? null
            : cause.runtimeType.toString(),
        elapsedMilliseconds: stopwatch.elapsedMilliseconds,
        fileExistedBefore: fileExistedBefore,
      );
      closeCreatedWithoutAwaiting();
    }

    final diagnostic = _diagnostic;
    if (kDebugMode && diagnostic != null) {
      _log(diagnostic.toLogLine());
    }
    return _state;
  }

  void _fail({
    required String reason,
    required int elapsedMilliseconds,
    String? setting,
    String? errorType,
    bool? fileExistedBefore,
  }) {
    if (_state != WafferlyDatabaseState.opening) return;
    _state = WafferlyDatabaseState.failed;
    _database = null;
    _diagnostic = WafferlyDatabaseDiagnostic(
      state: WafferlyDatabaseState.failed,
      reason: reason,
      setting: setting,
      errorType: errorType,
      elapsedMilliseconds: elapsedMilliseconds,
      inBackgroundIsolate: inBackgroundIsolate,
      fileExistedBefore: fileExistedBefore,
    );
  }

  /// Background-isolate errors arrive nested in DriftRemoteException wrappers.
  static Object _innermostCause(Object error) {
    var cause = error;
    while (cause is DriftRemoteException) {
      cause = cause.remoteCause;
    }
    return cause;
  }

  /// Android only, once per process, before the first connection exists.
  static Future<void> _configureSqliteTempDirectory() async {
    if (_sqliteTempDirectoryConfigured || !Platform.isAndroid) return;
    sqlite3.tempDirectory = (await getTemporaryDirectory()).path;
    _sqliteTempDirectoryConfigured = true;
  }

  static Future<String> _defaultDatabaseFilePath() async {
    final separator = Platform.pathSeparator;
    final support = await getApplicationSupportDirectory();
    final directory = Directory('${support.path}${separator}database');
    await directory.create(recursive: true);
    return '${directory.path}${separator}wafferly.sqlite';
  }

  static Future<WafferlyDatabase> _defaultDatabaseFactory(
    String absoluteFilePath,
  ) async {
    return WafferlyDatabase(
      createStorageExecutor(
        absoluteFilePath: absoluteFilePath,
        options: storageOptions,
        inBackgroundIsolate: inBackgroundIsolate,
      ),
      storageOptions: storageOptions,
      inBackgroundIsolate: inBackgroundIsolate,
    );
  }
}
