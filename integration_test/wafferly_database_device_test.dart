import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart';
import 'package:wafferly/infrastructure/database/wafferly_database_holder.dart';

/// Phase 2.6 device check. Does NOT call main(): it opens the database through
/// a fresh holder at getApplicationSupportDirectory()/database/wafferly.sqlite.
/// It never deletes the file and never touches Hive.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Drift database opens on device with the storage policy', (
    tester,
  ) async {
    final holder = WafferlyDatabaseHolder(log: debugPrint);

    final state = await tester.runAsync(holder.open);
    final diagnostic = holder.diagnostic!;
    debugPrint('DEVICE ${diagnostic.toLogLine()}');
    debugPrint(
      'DEVICE platform=${Platform.operatingSystem} '
      'os=${Platform.operatingSystemVersion}',
    );

    expect(state, WafferlyDatabaseState.opened, reason: diagnostic.toLogLine());

    final support = await tester.runAsync(getApplicationSupportDirectory);
    final file = File(
      '${support!.path}${Platform.pathSeparator}database'
      '${Platform.pathSeparator}wafferly.sqlite',
    );
    expect(file.existsSync(), isTrue);

    expect(diagnostic.sqliteVersion, isNotEmpty);
    expect(diagnostic.userVersion, 1);
    expect(diagnostic.foreignKeys, 1);
    expect(diagnostic.synchronous, 2);
    expect(diagnostic.busyTimeoutMilliseconds, 5000);
    expect(diagnostic.inBackgroundIsolate, isTrue);

    final database = holder.database!;
    final checks = await tester.runAsync(() => _readChecks(database));
    debugPrint('DEVICE checks=$checks');

    expect(checks!['table'], 22);
    expect(checks['index'], 18);
    expect(checks['trigger'], 59);
    expect(checks['view'], 1);
    expect(checks['currencies'], 6);
    expect(checks['chart_accounts'], 7);
    expect(checks['integrity_check'], 'ok');
    expect(checks['foreign_key_violations'], 0);

    await tester.runAsync(database.close);
  });
}

Future<Map<String, Object?>> _readChecks(WafferlyDatabase database) async {
  Future<Object?> single(String sql) async =>
      (await database.customSelect(sql).getSingle()).data.values.first;

  final result = <String, Object?>{};
  for (final type in ['table', 'index', 'trigger', 'view']) {
    result[type] = await single(
      "SELECT COUNT(*) FROM sqlite_master WHERE type = '$type' "
      "AND name NOT LIKE 'sqlite_%' AND sql IS NOT NULL",
    );
  }
  result['currencies'] = await single('SELECT COUNT(*) FROM currencies');
  result['chart_accounts'] = await single(
    'SELECT COUNT(*) FROM chart_accounts',
  );
  result['integrity_check'] = await single('PRAGMA integrity_check');
  result['foreign_key_violations'] =
      (await database.customSelect('PRAGMA foreign_key_check').get()).length;
  return result;
}
