/// Per-connection options for the Wafferly SQLite storage foundation.
final class DatabaseOptions {
  const DatabaseOptions({required this.busyTimeout});

  /// Required SQLite busy timeout.
  ///
  /// The value is validated when a connection is opened. It must be a
  /// non-negative, whole number of milliseconds within signed int32 range.
  final Duration busyTimeout;
}
