/// Isolated SQLite storage foundation for Wafferly.
///
/// This library intentionally exports no schema or application repositories.
library wafferly_storage;

export 'src/database/database_options.dart';
export 'src/database/database_connection.dart'
    show
        StorageConnection,
        createStorageExecutor,
        openStorageConnection,
        verifyStoragePragmas;
export 'src/database/storage_exceptions.dart';
export 'src/database/storage_runtime_report.dart';
