/// Base type for expected Storage Foundation failures.
sealed class StorageException implements Exception {
  const StorageException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The supplied SQLite file path is not an accepted absolute file path.
final class InvalidStoragePathException extends StorageException {
  const InvalidStoragePathException(super.message);
}

/// The supplied storage options are outside the supported range.
final class InvalidStorageOptionsException extends StorageException {
  const InvalidStorageOptionsException(super.message);
}

/// A required SQLite setting did not match its expected value.
final class StorageConfigurationException extends StorageException {
  const StorageConfigurationException({
    required this.setting,
    required this.expected,
    required this.actual,
  }) : super('SQLite setting "$setting" did not match the required value.');

  final String setting;
  final Object? expected;
  final Object? actual;
}

/// An operation was requested after its StorageConnection was closed.
final class StorageClosedException extends StorageException {
  const StorageClosedException()
    : super('The StorageConnection is already closed.');
}
