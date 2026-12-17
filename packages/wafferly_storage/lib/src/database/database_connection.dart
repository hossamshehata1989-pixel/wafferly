import 'dart:io';

import 'package:drift/drift.dart'
    show
        DatabaseConnectionUser,
        OpeningDetails,
        QueryExecutor,
        QueryExecutorUser;
import 'package:drift/native.dart' show NativeDatabase;

import 'database_options.dart';
import 'pragma_policy.dart';
import 'storage_exceptions.dart';
import 'storage_runtime_report.dart';

/// Owns one Drift QueryExecutor and its associated connection lifecycle.
///
/// `QueryExecutor` is a low-level internal Drift API. Its use is contained in
/// this package. A reference obtained before `close()` is not guarded by this
/// wrapper after closure and must not be used afterward.
final class _StorageExecutorUser extends QueryExecutorUser {
  _StorageExecutorUser();

  @override
  int get schemaVersion => 0;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

final class StorageConnection {
  StorageConnection._({
    required QueryExecutor executor,
    required this.openingReport,
  }) : _executor = executor;

  final QueryExecutor _executor;
  final StorageRuntimeReport openingReport;
  Future<void>? _closeFuture;

  /// Low-level executor. Its lifetime is bounded by this connection.
  ///
  /// Accessing this getter after [close] throws [StorageClosedException]. A
  /// previously obtained executor reference is not wrapped and must not be
  /// used after [close].
  QueryExecutor get executor {
    if (isClosed) throw const StorageClosedException();
    return _executor;
  }

  bool get isClosed => _closeFuture != null;

  /// Reads fresh values from this connection.
  ///
  /// Throws [StorageClosedException] after the connection has been closed.
  Future<StorageRuntimeReport> readRuntimeReport() async {
    if (isClosed) throw const StorageClosedException();
    return readStorageRuntimeReport(
      executor: _executor,
      inBackgroundIsolate: openingReport.inBackgroundIsolate,
    );
  }

  /// Closes the executor. Repeated or concurrent close calls share one Future.
  Future<void> close() {
    return _closeFuture ??= _executor.close();
  }
}

/// Opens an isolated SQLite file connection using the pinned Drift runtime.
///
/// The caller owns the absolute path and must create its parent directory.
/// This function does not create directories, select a default location, or
/// modify journal mode. Drift migrations are disabled because this foundation
/// deliberately has no schema or GeneratedDatabase.
Future<StorageConnection> openStorageConnection({
  required String absoluteFilePath,
  required DatabaseOptions options,
  bool inBackgroundIsolate = true,
}) {
  return _openStorageConnection(
    absoluteFilePath: absoluteFilePath,
    options: options,
    inBackgroundIsolate: inBackgroundIsolate,
    setupFault: StorageSetupFaultForTesting.none,
  );
}

/// Internal test-only opener. Not exported from the package barrel.
Future<StorageConnection> openStorageConnectionForTesting({
  required String absoluteFilePath,
  required DatabaseOptions options,
  required bool inBackgroundIsolate,
  required StorageSetupFaultForTesting setupFault,
}) {
  return _openStorageConnection(
    absoluteFilePath: absoluteFilePath,
    options: options,
    inBackgroundIsolate: inBackgroundIsolate,
    setupFault: setupFault,
  );
}

Future<StorageConnection> _openStorageConnection({
  required String absoluteFilePath,
  required DatabaseOptions options,
  required bool inBackgroundIsolate,
  required StorageSetupFaultForTesting setupFault,
}) async {
  final file = _validateFilePath(absoluteFilePath);
  final busyTimeoutMilliseconds = _validateBusyTimeout(options.busyTimeout);
  final parentExists = await file.parent.exists();
  if (!parentExists) {
    throw const InvalidStoragePathException(
      'The parent directory must already exist; Storage Foundation does not create directories.',
    );
  }

  QueryExecutor? executor;
  try {
    final setup = createPragmaSetup(
      busyTimeoutMilliseconds: busyTimeoutMilliseconds,
      setupFault: setupFault,
    );

    if (inBackgroundIsolate) {
      executor = NativeDatabase.createInBackground(
        file,
        setup: setup,
        enableMigrations: false,
        readPool: 0,
      );
    } else {
      executor = NativeDatabase(file, setup: setup, enableMigrations: false);
    }

    // Force the native connection and setup callback to run before reading the
    // report. No QueryExecutorUser/ensureOpen is used, so this package does not
    // initialize or mutate a schema version.
    await executor.ensureOpen(_StorageExecutorUser());

    final report = await readStorageRuntimeReport(
      executor: executor,
      inBackgroundIsolate: inBackgroundIsolate,
    );
    _validateRequiredPragmas(
      report,
      expectedBusyTimeoutMilliseconds: busyTimeoutMilliseconds,
    );

    return StorageConnection._(executor: executor, openingReport: report);
  } catch (error, stackTrace) {
    if (executor != null) {
      try {
        await executor.close();
      } catch (_) {
        // Preserve the original open/setup/validation failure. T6 separately
        // verifies that the failed connection releases its file on Windows.
      }
    }
    Error.throwWithStackTrace(error, stackTrace);
  }
}

File _validateFilePath(String absoluteFilePath) {
  final lowerPath = absoluteFilePath.toLowerCase();
  if (absoluteFilePath.trim().isEmpty) {
    throw const InvalidStoragePathException(
      'The database path must not be empty.',
    );
  }
  if (lowerPath == ':memory:') {
    throw const InvalidStoragePathException(
      'In-memory SQLite paths are not allowed.',
    );
  }
  if (lowerPath.startsWith('file:')) {
    throw const InvalidStoragePathException(
      'SQLite file: URIs are not allowed.',
    );
  }

  final file = File(absoluteFilePath);
  if (!file.isAbsolute) {
    throw const InvalidStoragePathException(
      'The database path must be absolute.',
    );
  }
  return file;
}

int _validateBusyTimeout(Duration busyTimeout) {
  final microseconds = busyTimeout.inMicroseconds;
  if (microseconds < 0) {
    throw const InvalidStorageOptionsException(
      'busyTimeout must not be negative.',
    );
  }
  if (microseconds % Duration.microsecondsPerMillisecond != 0) {
    throw const InvalidStorageOptionsException(
      'busyTimeout must be a whole number of milliseconds.',
    );
  }

  final milliseconds = microseconds ~/ Duration.microsecondsPerMillisecond;
  if (milliseconds > 0x7fffffff) {
    throw const InvalidStorageOptionsException(
      'busyTimeout must not exceed the signed int32 millisecond range.',
    );
  }
  return milliseconds;
}

void _validateRequiredPragmas(
  StorageRuntimeReport report, {
  required int expectedBusyTimeoutMilliseconds,
}) {
  _requireSetting(
    setting: 'foreign_keys',
    expected: 1,
    actual: report.foreignKeys,
  );
  _requireSetting(
    setting: 'synchronous',
    expected: 2,
    actual: report.synchronous,
  );
  _requireSetting(
    setting: 'busy_timeout',
    expected: expectedBusyTimeoutMilliseconds,
    actual: report.busyTimeoutMilliseconds,
  );
}

void _requireSetting({
  required String setting,
  required Object expected,
  required Object? actual,
}) {
  if (actual != expected) {
    throw StorageConfigurationException(
      setting: setting,
      expected: expected,
      actual: actual,
    );
  }
}

/// Creates the Drift executor for a schema-owning Drift database.
///
/// Applies the same path, busy-timeout and parent-directory rules as
/// [openStorageConnection], and the same per-connection PRAGMA setup. Unlike
/// [openStorageConnection], Drift migrations stay enabled so the owning
/// database can create its schema. The executor opens lazily on first use; the
/// owning database must call [verifyStoragePragmas] when it opens.
///
/// The caller owns the absolute path and must create its parent directory.
QueryExecutor createStorageExecutor({
  required String absoluteFilePath,
  required DatabaseOptions options,
  bool inBackgroundIsolate = true,
}) {
  final file = _validateFilePath(absoluteFilePath);
  final busyTimeoutMilliseconds = _validateBusyTimeout(options.busyTimeout);
  if (!file.parent.existsSync()) {
    throw const InvalidStoragePathException(
      'The parent directory must already exist; Storage Foundation does not create directories.',
    );
  }

  final setup = createPragmaSetup(
    busyTimeoutMilliseconds: busyTimeoutMilliseconds,
  );
  if (inBackgroundIsolate) {
    return NativeDatabase.createInBackground(file, setup: setup, readPool: 0);
  }
  return NativeDatabase(file, setup: setup);
}

/// Fail-closed check of the required PRAGMAs on [database]'s connection.
///
/// Reads through [database] (not its raw executor), so it can be called from
/// inside Drift's `onCreate` and `beforeOpen` callbacks. Throws
/// [StorageConfigurationException] when foreign_keys, synchronous or
/// busy_timeout differ from the required values.
Future<StorageRuntimeReport> verifyStoragePragmas(
  DatabaseConnectionUser database, {
  required DatabaseOptions options,
  required bool inBackgroundIsolate,
}) async {
  final busyTimeoutMilliseconds = _validateBusyTimeout(options.busyTimeout);
  final report = await _readRuntimeReportThroughDatabase(
    database,
    inBackgroundIsolate: inBackgroundIsolate,
  );
  _validateRequiredPragmas(
    report,
    expectedBusyTimeoutMilliseconds: busyTimeoutMilliseconds,
  );
  return report;
}

/// Same report as `readStorageRuntimeReport`, read through Drift's public
/// `customSelect` so it uses the zone-resolved executor during opening.
Future<StorageRuntimeReport> _readRuntimeReportThroughDatabase(
  DatabaseConnectionUser database, {
  required bool inBackgroundIsolate,
}) async {
  Future<List<Object?>> firstValues(String sql) async {
    final rows = await database.customSelect(sql).get();
    return [
      for (final row in rows)
        if (row.data.isNotEmpty) row.data.values.first,
    ];
  }

  Future<Object?> firstValue(String sql) async {
    final values = await firstValues(sql);
    return values.isEmpty ? null : values.first;
  }

  Future<String> requiredString(String sql) async {
    final value = await firstValue(sql);
    if (value is String && value.isNotEmpty) return value;
    throw StateError('SQLite did not return a required text value.');
  }

  Future<int?> optionalInt(String sql) async {
    final value = await firstValue(sql);
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  final sqliteVersion = await requiredString(
    'SELECT sqlite_version() AS value',
  );
  final sqliteSourceId = await requiredString(
    'SELECT sqlite_source_id() AS value',
  );
  final compileOptions = (await firstValues(
    'PRAGMA compile_options',
  )).whereType<String>().toList();

  int? threadsafe;
  final threadsafeExpression = RegExp(
    r'^THREADSAFE=(\d+)$',
    caseSensitive: false,
  );
  for (final option in compileOptions) {
    final match = threadsafeExpression.firstMatch(option);
    if (match != null) {
      threadsafe = int.tryParse(match.group(1)!);
      break;
    }
  }

  final foreignKeys = await optionalInt('PRAGMA foreign_keys');
  final synchronous = await optionalInt('PRAGMA synchronous');
  final busyTimeout = await optionalInt('PRAGMA busy_timeout');
  final journalMode = await firstValue('PRAGMA journal_mode');

  return StorageRuntimeReport(
    sqliteVersion: sqliteVersion,
    sqliteSourceId: sqliteSourceId,
    compileOptions: compileOptions,
    threadsafe: threadsafe,
    foreignKeys: foreignKeys,
    synchronous: synchronous,
    busyTimeoutMilliseconds: busyTimeout,
    journalMode: journalMode is String ? journalMode.toLowerCase() : null,
    platform: Platform.operatingSystem,
    dartVersion: Platform.version,
    inBackgroundIsolate: inBackgroundIsolate,
  );
}
