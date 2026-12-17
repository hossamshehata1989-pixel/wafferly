// Phase 3 Step 3 (amendment F4): the Engine's typed namespace vocabulary and
// the Drift catalog must be equal. `lib/financial_engine` may not import the
// database (architecture boundary), so the parity check lives in `test/`. A
// later catalog migration and the OperationNamespace enum must change
// together; this test fails on either side alone.
import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/financial_engine/operations/operation_kind.dart';
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/financial_engine/policies/operation_namespace_policy.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart';

import 'support/schema_fixture.dart';

void main() {
  final enumWireNames = {
    for (final namespace in OperationNamespace.values) namespace.wireName,
  };

  test('OperationNamespace values == WafferlyDatabase.operationNamespaceCatalog',
      () {
    expect(WafferlyDatabase.operationNamespaceCatalog, hasLength(2));
    expect(
      WafferlyDatabase.operationNamespaceCatalog.toSet(),
      enumWireNames,
    );
    expect(enumWireNames, {'expense', 'opening_balance'});
  });

  test('the D-13 policy maps onto exactly the OperationNamespace values', () {
    expect(
      OperationNamespacePolicy.d13FirstSliceNamespaces.values.toSet(),
      OperationNamespace.values.toSet(),
    );
    for (final wireName in WafferlyDatabase.operationNamespaceCatalog) {
      expect(
        OperationNamespacePolicy.d13AdmitsWireName(wireName),
        isTrue,
        reason: wireName,
      );
    }
  });

  test('OperationNamespace values == rows of a fresh file-backed database, '
      'and no non-D-13 kind is in the live catalog', () async {
    final temp = await TempWafferlyDatabase.open();
    try {
      final rows = await temp.database
          .customSelect(
            'SELECT operation_namespace FROM operation_namespaces '
            'ORDER BY operation_namespace',
          )
          .get();
      final live = [
        for (final row in rows) row.read<String>('operation_namespace'),
      ];

      expect(live, hasLength(2));
      expect(live.toSet(), enumWireNames);
      expect(live.toSet(), WafferlyDatabase.operationNamespaceCatalog.toSet());

      final admittedKinds = OperationNamespacePolicy.d13FirstSliceNamespaces
          .keys
          .toSet();
      for (final kind in OperationKind.values) {
        if (admittedKinds.contains(kind)) continue;
        expect(live, isNot(contains(kind.wireName)), reason: kind.wireName);
      }
      expect(live, isNot(contains('correction')));
      expect(live, isNot(contains('deletion')));
    } finally {
      await temp.dispose();
    }
  });
}
