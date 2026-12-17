import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor;

/// Snapshot of SQLite and connection properties observed at runtime.
///
/// The database file path is intentionally omitted to avoid leaking local
/// storage paths through logs or diagnostics.
final class StorageRuntimeReport {
  StorageRuntimeReport({
    required this.sqliteVersion,
    required this.sqliteSourceId,
    required List<String> compileOptions,
    required this.threadsafe,
    required this.foreignKeys,
    required this.synchronous,
    required this.busyTimeoutMilliseconds,
    required this.journalMode,
    required this.platform,
    required this.dartVersion,
    required this.inBackgroundIsolate,
  }) : compileOptions = List<String>.unmodifiable(compileOptions);

  final String sqliteVersion;
  final String sqliteSourceId;
  final List<String> compileOptions;

  /// Value parsed from `THREADSAFE=N`, or null if no such compile option exists.
  final int? threadsafe;

  /// SQLite reports this as 1 when foreign-key enforcement is enabled.
  final int? foreignKeys;
  final int? synchronous;
  final int? busyTimeoutMilliseconds;

  /// Read-only observation. This package does not change journal mode.
  final String? journalMode;

  final String platform;
  final String dartVersion;
  final bool inBackgroundIsolate;

  Map<String, Object?> toJson() => <String, Object?>{
    'sqliteVersion': sqliteVersion,
    'sqliteSourceId': sqliteSourceId,
    'compileOptions': compileOptions,
    'threadsafe': threadsafe,
    'foreignKeys': foreignKeys,
    'synchronous': synchronous,
    'busyTimeoutMilliseconds': busyTimeoutMilliseconds,
    'journalMode': journalMode,
    'platform': platform,
    'dartVersion': dartVersion,
    'inBackgroundIsolate': inBackgroundIsolate,
  };
}

/// Reads runtime/library details and connection PRAGMAs from one executor.
///
/// This is an internal helper. The public API exposes the report value, not a
/// general-purpose SQLite reporting or schema API.
Future<StorageRuntimeReport> readStorageRuntimeReport({
  required QueryExecutor executor,
  required bool inBackgroundIsolate,
}) async {
  final sqliteVersion = await _readRequiredString(
    executor,
    'SELECT sqlite_version() AS value',
  );
  final sqliteSourceId = await _readRequiredString(
    executor,
    'SELECT sqlite_source_id() AS value',
  );

  final compileRows = await executor.runSelect(
    'PRAGMA compile_options',
    const <Object?>[],
  );
  final compileOptions = <String>[];
  for (final row in compileRows) {
    if (row.isNotEmpty) {
      final value = row.values.first;
      if (value is String) {
        compileOptions.add(value);
      }
    }
  }

  final threadsafe = _readThreadsafe(compileOptions);
  final foreignKeys = await _readOptionalInt(executor, 'PRAGMA foreign_keys');
  final synchronous = await _readOptionalInt(executor, 'PRAGMA synchronous');
  final busyTimeout = await _readOptionalInt(executor, 'PRAGMA busy_timeout');
  final journalMode = await _readOptionalString(
    executor,
    'PRAGMA journal_mode',
  );

  return StorageRuntimeReport(
    sqliteVersion: sqliteVersion,
    sqliteSourceId: sqliteSourceId,
    compileOptions: compileOptions,
    threadsafe: threadsafe,
    foreignKeys: foreignKeys,
    synchronous: synchronous,
    busyTimeoutMilliseconds: busyTimeout,
    journalMode: journalMode?.toLowerCase(),
    platform: Platform.operatingSystem,
    dartVersion: Platform.version,
    inBackgroundIsolate: inBackgroundIsolate,
  );
}

Future<String> _readRequiredString(QueryExecutor executor, String sql) async {
  final value = await _readFirstValue(executor, sql);
  if (value is String && value.isNotEmpty) {
    return value;
  }
  throw StateError('SQLite did not return a required text value.');
}

Future<String?> _readOptionalString(QueryExecutor executor, String sql) async {
  final value = await _readFirstValue(executor, sql);
  return value is String ? value : null;
}

Future<int?> _readOptionalInt(QueryExecutor executor, String sql) async {
  final value = await _readFirstValue(executor, sql);
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

Future<Object?> _readFirstValue(QueryExecutor executor, String sql) async {
  final rows = await executor.runSelect(sql, const <Object?>[]);
  if (rows.isEmpty || rows.first.isEmpty) return null;
  return rows.first.values.first;
}

int? _readThreadsafe(List<String> compileOptions) {
  final expression = RegExp(r'^THREADSAFE=(\d+)$', caseSensitive: false);
  for (final option in compileOptions) {
    final match = expression.firstMatch(option);
    if (match != null) {
      return int.tryParse(match.group(1)!);
    }
  }
  return null;
}
