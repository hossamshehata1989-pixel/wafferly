// Phase 3 Step 4a: unit tests for the Drift path's explicit value policies
// (Owner decisions D1, D7, D8) and the D-2 key codec.
import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/core/money/money.dart';
import 'package:wafferly/financial_engine/execution/operation_execution_envelope.dart';
import 'package:wafferly/financial_engine/idempotency/operation_identity_key.dart';
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/infrastructure/database/drift_persistence_mappers.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';

Matcher _persistenceFailure(String reason) => throwsA(
  isA<DriftPersistenceException>().having((e) => e.reason, 'reason', reason),
);

void main() {
  group('FixedOffsetTimeZoneResolver (D8, 4a fixed offsets only)', () {
    const resolver = FixedOffsetTimeZoneResolver();
    final lateUtc = DateTime.utc(2026, 12, 17, 23, 30);

    test('resolves UTC and Etc/GMT±N with the IANA sign convention', () {
      expect(resolver.localDateOf(lateUtc, 'UTC'), '2026-12-17');
      expect(resolver.localDateOf(lateUtc, 'Etc/UTC'), '2026-12-17');
      expect(resolver.localDateOf(lateUtc, 'Etc/GMT'), '2026-12-17');
      expect(resolver.localDateOf(lateUtc, 'Etc/GMT-2'), '2026-12-18');
      expect(resolver.localDateOf(lateUtc, 'Etc/GMT-14'), '2026-12-18');
      expect(
        resolver.localDateOf(DateTime.utc(2026, 1, 1, 5), 'Etc/GMT+12'),
        '2025-12-31',
      );
      expect(resolver.localDateOf(lateUtc, 'Etc/GMT+0'), '2026-12-17');
    });

    test('rejects every other zone, including Africa/Cairo', () {
      for (final zone in [
        'Africa/Cairo',
        'Europe/London',
        'Etc/GMT+13',
        'Etc/GMT-15',
        'Etc/GMT+02',
        'Etc/GMT2',
        'utc',
        'UTC ',
        '',
      ]) {
        expect(
          () => resolver.localDateOf(lateUtc, zone),
          throwsA(isA<UnsupportedTimeZoneException>()),
          reason: "'$zone'",
        );
      }
    });

    test('requires a UTC instant (the device zone is never used)', () {
      expect(
        () => resolver.localDateOf(DateTime(2026, 12, 17), 'UTC'),
        throwsArgumentError,
      );
    });
  });

  group('MinorUnits (D8: exact, reject excess precision)', () {
    test('converts exactly at scales 0, 2 and 3', () {
      expect(MinorUnits.fromMoney(Money.parse('25.75'), 2), 2575);
      expect(MinorUnits.fromMoney(Money.parse('25.7'), 2), 2570);
      expect(MinorUnits.fromMoney(Money.parse('1.234'), 3), 1234);
      expect(MinorUnits.fromMoney(Money.parse('10'), 0), 10);
      expect(MinorUnits.fromMoney(Money.parse('0.01'), 2), 1);
      expect(
        MinorUnits.fromMoney(Money.parse('90000000000000'), 2),
        9000000000000000,
      );
    });

    test('rejects excess precision instead of rounding', () {
      expect(
        () => MinorUnits.fromMoney(Money.parse('25.755'), 2),
        _persistenceFailure('excess_minor_unit_precision'),
      );
      expect(
        () => MinorUnits.fromMoney(Money.parse('10.5'), 0),
        _persistenceFailure('excess_minor_unit_precision'),
      );
    });

    test('rejects zero, negative, out-of-range and invalid scale', () {
      expect(
        () => MinorUnits.fromMoney(Money.zero, 2),
        _persistenceFailure('non_positive_amount'),
      );
      expect(
        () => MinorUnits.fromMoney(Money.parse('-1'), 2),
        _persistenceFailure('non_positive_amount'),
      );
      expect(
        () => MinorUnits.fromMoney(Money.parse('90000000000000.01'), 2),
        _persistenceFailure('amount_out_of_range'),
      );
      expect(
        () => MinorUnits.fromMoney(Money.parse('1'), 4),
        _persistenceFailure('invalid_minor_unit_scale'),
      );
    });
  });

  group('TransactionSourceCodes (D8: explicit mapper)', () {
    test('maps only the listed sources', () {
      expect(TransactionSourceCodes.toCode('manual'), 'manual');
      // Step 4b: the Planner's Opening Balance source.
      expect(
        TransactionSourceCodes.toCode('account_creation'),
        'account_creation',
      );
      for (final source in [
        'Manual',
        'Account_Creation',
        'credit_card_charge',
        '',
        'ui text',
      ]) {
        expect(
          () => TransactionSourceCodes.toCode(source),
          _persistenceFailure('unsupported_source'),
          reason: "'$source'",
        );
      }
    });
  });

  group('DriftLedgerAccountResolver (D7)', () {
    test('maps exactly the Planner symbols expense_account and '
        'opening_balance_equity to their system Chart Account identities',
        () {
      final symbols = DriftLedgerAccountResolver.symbolicChartAccounts;
      expect(symbols.keys.toSet(), {
        driftExpenseAccountSymbol,
        driftOpeningBalanceEquitySymbol,
      });
      expect(driftExpenseAccountSymbol, 'expense_account');
      expect(driftOpeningBalanceEquitySymbol, 'opening_balance_equity');
      final expense = symbols[driftExpenseAccountSymbol]!;
      expect(
        (expense.chartAccountId, expense.accountClass, expense.normalSide),
        ('expense', 'expense', 'debit'),
      );
      final equity = symbols[driftOpeningBalanceEquitySymbol]!;
      expect(
        (equity.chartAccountId, equity.accountClass, equity.normalSide),
        ('opening_balance_equity', 'equity', 'credit'),
      );
    });
  });

  group('OperationIdentityKey (D-2 key codec)', () {
    test('round-trips losslessly, including delimiter-like characters', () {
      for (final (book, id) in [
        ('b1', 'op-1'),
        ('a|b', 'c'),
        ('a', 'b|c'),
        ('"quoted"', r'back\slash'),
        ('كتاب', 'عملية'),
        ('b,1', '[x]'),
      ]) {
        for (final namespace in OperationNamespace.values) {
          final key = OperationIdentityKey(
            bookId: book,
            namespace: namespace,
            operationId: id,
          );
          final decoded = OperationIdentityKey.decode(key.encode());
          expect(decoded, key);
          expect(decoded.bookId, book);
          expect(decoded.operationId, id);
          expect(decoded.namespace, namespace);
        }
      }
    });

    test('distinct tuples never share an encoding', () {
      String encode(String book, OperationNamespace ns, String id) =>
          OperationIdentityKey(
            bookId: book,
            namespace: ns,
            operationId: id,
          ).encode();
      final keys = {
        encode('a|b', OperationNamespace.expense, 'c'),
        encode('a', OperationNamespace.expense, 'b|c'),
        encode('b1', OperationNamespace.expense, 'x'),
        encode('b2', OperationNamespace.expense, 'x'),
        encode('b1', OperationNamespace.openingBalance, 'x'),
      };
      expect(keys, hasLength(5));
    });

    test('rejects malformed keys and empty components', () {
      for (final key in [
        '',
        'op-1',
        '["d2","b1","expense"]',
        '["d2","b1","income","x"]',
        '["d2","b1","correction","x"]',
        '["xx","b1","expense","x"]',
        '["d2","","expense","x"]',
        '["d2","b1","expense"," "]',
        '["d2","b1","expense",1]',
        '{"d2":1}',
      ]) {
        expect(
          () => OperationIdentityKey.decode(key),
          throwsFormatException,
          reason: key,
        );
      }
      expect(
        () => OperationIdentityKey(
          bookId: ' ',
          namespace: OperationNamespace.expense,
          operationId: 'x',
        ),
        throwsArgumentError,
      );
    });
  });

  group('ScopedRequestIdentity (Principal isolation)', () {
    test('round-trips and distinguishes Principals', () {
      final p1 = ScopedRequestIdentity(
        principalId: 'p1',
        requestFingerprint: 'abc',
      );
      final p2 = ScopedRequestIdentity(
        principalId: 'p2',
        requestFingerprint: 'abc',
      );
      expect(p1.encode(), isNot(p2.encode()));
      final decoded = ScopedRequestIdentity.decode(p1.encode());
      expect(decoded.principalId, 'p1');
      expect(decoded.requestFingerprint, 'abc');
      expect(
        ScopedRequestIdentity(principalId: 'a|b', requestFingerprint: 'c')
            .encode(),
        isNot(
          ScopedRequestIdentity(principalId: 'a', requestFingerprint: 'b|c')
              .encode(),
        ),
      );
    });

    test('rejects malformed values and empty components', () {
      for (final value in [
        '',
        'abc',
        '["d2req","p1"]',
        '["xx","p1","abc"]',
        '["d2req","","abc"]',
        '["d2req","p1"," "]',
      ]) {
        expect(
          () => ScopedRequestIdentity.decode(value),
          throwsFormatException,
          reason: value,
        );
      }
    });
  });

  group('OperationScope (D2)', () {
    test('requires a non-empty Book and Principal', () {
      expect(
        () => OperationScope(bookId: '', initiatedByPrincipalId: 'p1'),
        throwsArgumentError,
      );
      expect(
        () => OperationScope(bookId: 'b1', initiatedByPrincipalId: '  '),
        throwsArgumentError,
      );
      final scope = OperationScope(bookId: 'b1', initiatedByPrincipalId: 'p1');
      expect(scope.bookId, 'b1');
      expect(scope.initiatedByPrincipalId, 'p1');
    });
  });
}
