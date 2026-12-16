import 'package:drift/native.dart' show DatabaseSetup;

/// Internal setup faults used only to prove fail-closed behavior in tests.
///
/// This enum is deliberately not exported from the package barrel.
enum StorageSetupFaultForTesting { none, disableForeignKeys, reduceSynchronous }

/// Creates a setup callback that captures only primitive/enum values so it can
/// be sent to Drift's background isolate.
DatabaseSetup createPragmaSetup({
  required int busyTimeoutMilliseconds,
  StorageSetupFaultForTesting setupFault = StorageSetupFaultForTesting.none,
}) {
  return (database) {
    database.execute('PRAGMA foreign_keys = ON');
    database.execute('PRAGMA synchronous = FULL');
    database.execute('PRAGMA busy_timeout = $busyTimeoutMilliseconds');

    // Test-only corruption happens after the normal policy has been applied.
    switch (setupFault) {
      case StorageSetupFaultForTesting.none:
        break;
      case StorageSetupFaultForTesting.disableForeignKeys:
        database.execute('PRAGMA foreign_keys = OFF');
        break;
      case StorageSetupFaultForTesting.reduceSynchronous:
        database.execute('PRAGMA synchronous = NORMAL');
        break;
    }
  };
}
