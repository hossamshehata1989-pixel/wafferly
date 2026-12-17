// Phase 3.1 Step 2: governed catalogs (Option C), the account-type composite
// FK, namespace FK coverage, and the fail-closed baseline guard (Owner
// amendment E). All cases run against the real generated schema on
// file-backed temp databases.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:wafferly/infrastructure/database/wafferly_database.dart';
import 'package:wafferly/infrastructure/database/wafferly_database_holder.dart';
import 'package:wafferly_storage/wafferly_storage.dart';

import 'support/schema_fixture.dart';

const _od02SchemaPath =
    'lib/infrastructure/database/schema/schema_v4_prime86_successor.drift';

const _accountTypeTuples = <(String, String, String)>[
  ('cash', 'liquidity', 'asset'),
  ('bank', 'liquidity', 'asset'),
  ('wallet', 'liquidity', 'asset'),
  ('debitCard', 'liquidity', 'asset'),
  ('investment', 'investments', 'asset'),
  ('gold', 'investments', 'asset'),
  ('stocks', 'investments', 'asset'),
  ('certificates', 'investments', 'asset'),
  ('debt', 'liabilities', 'liability'),
  ('loan', 'liabilities', 'liability'),
  ('creditCard', 'liabilities', 'liability'),
  ('installment', 'liabilities', 'liability'),
  ('lent', 'receivable', 'asset'),
  ('rosca', 'receivable', 'asset'),
  ('realSaving', 'savings', 'asset'),
  ('savingCircle', 'receivable', 'asset'),
];

const _fkFailed = 'FOREIGN KEY constraint failed';

void main() {
  group('account_types catalog and composite FK', () {
    test('the catalog seed equals the plan list (16 rows, no moneyBorrowed) '
        'and the production constant', () {
      return withFixture(standardAccounts: false, (fx) async {
        final rows = await fx.rows(
          'SELECT type_code, group_code, nature_code FROM account_types',
        );
        final actual = {
          for (final r in rows)
            (r['type_code'], r['group_code'], r['nature_code']),
        };
        expect(actual, _accountTypeTuples.toSet());
        expect(rows, hasLength(16));
        expect(
          WafferlyDatabase.accountTypeCatalog.toSet(),
          _accountTypeTuples.toSet(),
        );
        expect(
          await fx.count('account_types', "type_code = 'moneyBorrowed'"),
          0,
        );
      });
    });

    test(
      'PRAGMA foreign_key_list: accounts(type_code, group_code, '
      'nature_code) -> account_types(type_code, group_code, nature_code)',
      () {
        return withFixture(standardAccounts: false, (fx) async {
          final fks = await _foreignKeys(fx, 'accounts');
          expect(
            fks,
            contains(
              'account_types:type_code>type_code,group_code>group_code,'
              'nature_code>nature_code',
            ),
          );
        });
      },
    );

    test('positive: one Account per catalog tuple (16) commits', () {
      return withFixture(standardAccounts: false, (fx) async {
        for (final (type, group, nature) in _accountTypeTuples) {
          await fx.account('a_$type', type: type, group: group, nature: nature);
        }
        expect(await fx.count('accounts'), 16);
        expect(await fx.rows('PRAGMA foreign_key_check'), isEmpty);
      });
    });

    for (final (label, type, group, nature) in const [
      ('unknown type_code', 'savingsJar', 'liquidity', 'asset'),
      (
        'excluded legacy moneyBorrowed',
        'moneyBorrowed',
        'liabilities',
        'liability',
      ),
      ('known type with wrong group', 'cash', 'investments', 'asset'),
      ('known type/group with wrong nature', 'cash', 'liquidity', 'liability'),
      ('case variant of a known type', 'Cash', 'liquidity', 'asset'),
    ]) {
      test('negative: $label is rejected by the composite FK', () {
        return withFixture(standardAccounts: false, (fx) async {
          await expectLater(
            fx.account('bad', type: type, group: group, nature: nature),
            rejectedWith(_fkFailed),
          );
          expect(await fx.count('accounts'), 0);
          expect(
            await fx.count('ledger_accounts', "ledger_account_id = 'la_bad'"),
            0,
          );
        });
      });
    }

    for (final column in ['type_code', 'group_code', 'nature_code']) {
      test('negative: NULL $column is rejected', () {
        return withFixture(standardAccounts: false, (fx) async {
          final values = {
            'type_code': "'cash'",
            'group_code': "'liquidity'",
            'nature_code': "'asset'",
          }..[column] = 'NULL';
          // The mapped Ledger Account exists, so the BEFORE INSERT currency
          // trigger passes and the NOT NULL constraint is what rejects.
          await expectLater(
            fx.db.transaction(() async {
              await fx.sql(
                'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
                'chart_account_id, currency_code, linked_account_id, '
                "linked_account_nature) VALUES ('b1', 'la_n1', "
                "'account_asset', 'EGP', 'n1', 'asset')",
              );
              await fx.sql(
                'INSERT INTO accounts(book_id, account_id, name, group_code, '
                'type_code, nature_code, currency_code, ledger_account_id, '
                "created_at_utc) VALUES ('b1', 'n1', 'N', "
                "${values['group_code']}, ${values['type_code']}, "
                "${values['nature_code']}, 'EGP', 'la_n1', '$fxCreatedAt')",
              );
            }),
            rejectedWith('NOT NULL constraint failed: accounts.$column'),
          );
          expect(await fx.count('accounts'), 0);
          expect(
            await fx.count('ledger_accounts', "ledger_account_id = 'la_n1'"),
            0,
          );
        });
      });
    }

    test('negative: duplicate type_code (and so duplicate triple) is '
        'rejected', () {
      return withFixture(standardAccounts: false, (fx) async {
        await expectLater(
          fx.sql(
            'INSERT INTO account_types(type_code, group_code, nature_code) '
            "VALUES ('cash', 'liquidity', 'asset')",
          ),
          rejectedWith('UNIQUE constraint failed: account_types.type_code'),
        );
        await expectLater(
          fx.sql(
            'INSERT INTO account_types(type_code, group_code, nature_code) '
            "VALUES ('cash', 'savings', 'asset')",
          ),
          rejectedWith('UNIQUE constraint failed: account_types.type_code'),
        );
        expect(await fx.count('account_types'), 16);
      });
    });

    test('negative: UPDATE and DELETE on account_types are rejected', () {
      return withFixture(standardAccounts: false, (fx) async {
        await expectLater(
          fx.sql(
            "UPDATE account_types SET group_code = 'savings' "
            "WHERE type_code = 'cash'",
          ),
          rejectedWith('account_types are immutable'),
        );
        await expectLater(
          fx.sql("DELETE FROM account_types WHERE type_code = 'stocks'"),
          rejectedWith('account_types are immutable'),
        );
        expect(await fx.count('account_types'), 16);
        expect(
          await fx.value(
            "SELECT group_code FROM account_types WHERE type_code = 'cash'",
          ),
          'liquidity',
        );
      });
    });

    group('retained semantic guards', () {
      test('Temporary Debt system Account: valid mapping commits', () {
        return withFixture(standardAccounts: false, (fx) async {
          await fx.account(
            'tmp',
            type: 'debt',
            group: 'liabilities',
            nature: 'liability',
            origin: 'system',
            systemKey: 'temp_debt_account',
          );
          expect(await fx.count('accounts', "account_id = 'tmp'"), 1);
        });
      });

      test('Temporary Debt: valid catalog tuple other than debt is rejected '
          'by the semantic CHECK', () {
        return withFixture(standardAccounts: false, (fx) async {
          await expectLater(
            fx.account(
              'tmp',
              type: 'loan',
              group: 'liabilities',
              nature: 'liability',
              origin: 'system',
              systemKey: 'temp_debt_account',
            ),
            rejectedWith('CHECK constraint failed'),
          );
          expect(await fx.count('accounts'), 0);
        });
      });

      test('Temporary Debt key on a user-origin Account is rejected', () {
        return withFixture(standardAccounts: false, (fx) async {
          await expectLater(
            fx.account(
              'tmp',
              type: 'debt',
              group: 'liabilities',
              nature: 'liability',
              systemKey: 'temp_debt_account',
            ),
            rejectedWith('CHECK constraint failed'),
          );
        });
      });

      test('user Account classification may change before posted history '
          '(within the catalog) and is frozen after it', () {
        return withFixture((fx) async {
          await fx.sql(
            "UPDATE accounts SET type_code = 'wallet' WHERE account_id = 'cash2'",
          );
          await expectLater(
            fx.sql(
              "UPDATE accounts SET type_code = 'gold' "
              "WHERE account_id = 'cash2'",
            ),
            rejectedWith(_fkFailed),
          );
          await fx.postedExpense('t1', operationId: 'op1');
          await expectLater(
            fx.sql(
              "UPDATE accounts SET type_code = 'bank' "
              "WHERE account_id = 'cash1'",
            ),
            rejectedWith('posted Account classification is immutable'),
          );
        });
      });

      test('system Account classification is immutable from creation', () {
        return withFixture(standardAccounts: false, (fx) async {
          await fx.account(
            'tmp',
            type: 'debt',
            group: 'liabilities',
            nature: 'liability',
            origin: 'system',
            systemKey: 'temp_debt_account',
          );
          await expectLater(
            fx.sql(
              "UPDATE accounts SET type_code = 'loan' WHERE account_id = 'tmp'",
            ),
            rejectedWith(
              'System Account classification and ledger mapping are immutable',
            ),
          );
        });
      });

      test('Expense source eligibility: savings asset allowed, receivable '
          'rejected', () {
        return withFixture(standardAccounts: false, (fx) async {
          await fx.account(
            'sav',
            type: 'realSaving',
            group: 'savings',
            nature: 'asset',
          );
          await fx.account(
            'rec',
            type: 'lent',
            group: 'receivable',
            nature: 'asset',
          );
          await fx.receipt('expense', 'op1');
          await fx.draftTransaction(
            't_sav',
            type: 'expense',
            operationId: 'op1',
            from: 'sav',
            category: 'food',
          );
          await expectLater(
            fx.draftTransaction(
              't_rec',
              type: 'expense',
              operationId: 'op1',
              from: 'rec',
              category: 'food',
            ),
            rejectedWith(
              'ordinary Expense source must be liquidity or real savings asset',
            ),
          );
        });
      });
    });
  });

  group('operation_namespaces catalog', () {
    test('catalog equals exactly expense + opening_balance', () {
      return withFixture(standardAccounts: false, (fx) async {
        final rows = await fx.rows(
          'SELECT operation_namespace FROM operation_namespaces '
          'ORDER BY operation_namespace',
        );
        expect(
          [for (final r in rows) r['operation_namespace']],
          ['expense', 'opening_balance'],
        );
        expect(WafferlyDatabase.operationNamespaceCatalog, [
          'expense',
          'opening_balance',
        ]);
      });
    });

    test('negative: UPDATE and DELETE are rejected', () {
      return withFixture(standardAccounts: false, (fx) async {
        await expectLater(
          fx.sql(
            "UPDATE operation_namespaces SET operation_namespace = 'income' "
            "WHERE operation_namespace = 'expense'",
          ),
          rejectedWith('operation_namespaces are immutable'),
        );
        await expectLater(
          fx.sql(
            'DELETE FROM operation_namespaces '
            "WHERE operation_namespace = 'opening_balance'",
          ),
          rejectedWith('operation_namespaces are immutable'),
        );
        expect(await fx.count('operation_namespaces'), 2);
      });
    });

    test('negative: blank namespace is rejected by the catalog CHECK', () {
      return withFixture(standardAccounts: false, (fx) async {
        await expectLater(
          fx.sql(
            "INSERT INTO operation_namespaces(operation_namespace) VALUES ('  ')",
          ),
          rejectedWith('CHECK constraint failed'),
        );
      });
    });
  });

  group('namespace coverage: the six real namespace-bearing columns', () {
    test('item C: exactly six columns exist; opening_balance_details and '
        'reconciliation_details have none', () {
      return withFixture(standardAccounts: false, (fx) async {
        final rows = await fx.rows(
          "SELECT m.name AS t, p.name AS c FROM sqlite_master m, "
          "pragma_table_info(m.name) p WHERE m.type = 'table' "
          "AND p.name LIKE '%operation_namespace%' "
          'AND m.name <> \'operation_namespaces\' ORDER BY t, c',
        );
        expect(
          [for (final r in rows) '${r['t']}.${r['c']}'],
          [
            'financial_corrections.operation_namespace',
            'financial_idempotency_receipts.operation_namespace',
            'financial_invalidations.operation_namespace',
            'idempotency_transactions.operation_namespace',
            'tracking_starts.opening_balance_operation_namespace',
            'transactions.operation_namespace',
          ],
        );
        for (final table in [
          'opening_balance_details',
          'reconciliation_details',
        ]) {
          final columns = await fx.rows(
            "SELECT name FROM pragma_table_info('$table')",
          );
          expect(
            columns.map((c) => c['name']),
            isNot(contains(contains('namespace'))),
            reason: table,
          );
        }
      });
    });

    test('item C: the OD-02 source declares no namespace column on '
        'opening_balance_details or reconciliation_details', () {
      final source = File(_od02SchemaPath).readAsStringSync();
      for (final table in [
        'opening_balance_details',
        'reconciliation_details',
      ]) {
        final start = source.indexOf('CREATE TABLE $table (');
        expect(start, isNonNegative, reason: table);
        final end = source.indexOf(');', start);
        expect(
          source.substring(start, end),
          isNot(contains('namespace')),
          reason: table,
        );
      }
    });

    test('PRAGMA foreign_key_list: every column reaches the catalog through '
        'one root FK on the Receipt', () {
      return withFixture(standardAccounts: false, (fx) async {
        expect(
          await _foreignKeys(fx, 'financial_idempotency_receipts'),
          contains(
            'operation_namespaces:operation_namespace>operation_namespace',
          ),
        );
        const receiptTriple =
            'financial_idempotency_receipts:book_id>book_id,'
            'operation_namespace>operation_namespace,operation_id>operation_id';
        for (final table in [
          'transactions',
          'financial_corrections',
          'financial_invalidations',
          'idempotency_transactions',
        ]) {
          expect(
            await _foreignKeys(fx, table),
            contains(receiptTriple),
            reason: table,
          );
        }
        expect(
          await _foreignKeys(fx, 'idempotency_transactions'),
          contains(
            'transactions:book_id>book_id,'
            'operation_namespace>operation_namespace,'
            'operation_id>operation_id,transaction_id>transaction_id',
          ),
        );
        expect(
          await _foreignKeys(fx, 'tracking_starts'),
          contains(
            'idempotency_transactions:book_id>book_id,'
            'opening_balance_operation_namespace>operation_namespace,'
            'opening_balance_operation_id>operation_id,'
            'opening_balance_result_ordinal>ordinal',
          ),
        );
      });
    });

    group('1/6 financial_idempotency_receipts (direct FK)', () {
      test('positive: expense and opening_balance', () {
        return withFixture(standardAccounts: false, (fx) async {
          await fx.receipt('expense', 'op1');
          await fx.receipt('opening_balance', 'op1');
          expect(await fx.count('financial_idempotency_receipts'), 2);
        });
      });

      for (final namespace in [
        'not_registered',
        'Expense',
        'expense ',
        ' expense',
        'income',
        'correction',
      ]) {
        test('negative: "$namespace" rejected by the catalog FK', () {
          return withFixture(standardAccounts: false, (fx) async {
            await expectLater(
              fx.receipt(namespace, 'op1'),
              rejectedWith(_fkFailed),
            );
            expect(await fx.count('financial_idempotency_receipts'), 0);
          });
        });
      }

      test('negative: whitespace-only rejected by the shape CHECK', () {
        return withFixture(standardAccounts: false, (fx) async {
          await expectLater(
            fx.receipt('   ', 'op1'),
            rejectedWith('CHECK constraint failed'),
          );
        });
      });
    });

    group('2/6 transactions', () {
      Future<void> insertTransaction(SchemaFixture fx) => fx.draftTransaction(
        't1',
        type: 'income',
        namespace: 'not_registered',
        operationId: 'op1',
        to: 'cash1',
      );

      test(
        'negative: unregistered namespace rejected (receipt guard first)',
        () {
          return withFixture((fx) async {
            await expectLater(
              insertTransaction(fx),
              rejectedWith('Transaction must match its operation Receipt'),
            );
            expect(await fx.count('transactions'), 0);
          });
        },
      );

      test('negative (FK edge isolated: receipt guard dropped on this temp '
          'file): rejected by the composite FK', () {
        return withFixture((fx) async {
          await fx.sql('DROP TRIGGER transaction_receipt_initiator_guard');
          await expectLater(insertTransaction(fx), rejectedWith(_fkFailed));
          expect(await fx.count('transactions'), 0);
        });
      });

      test('namespace and transaction_type are independent domains', () {
        return withFixture((fx) async {
          await fx.receipt('expense', 'op_a');
          await fx.draftTransaction(
            't_a',
            type: 'income',
            operationId: 'op_a',
            to: 'cash1',
          );
          await fx.receipt('opening_balance', 'op_b');
          await fx.draftTransaction(
            't_b',
            type: 'expense',
            namespace: 'opening_balance',
            operationId: 'op_b',
            from: 'cash1',
            category: 'food',
          );
          expect(
            await fx.rows(
              'SELECT operation_namespace, transaction_type FROM transactions '
              'ORDER BY transaction_id',
            ),
            [
              {'operation_namespace': 'expense', 'transaction_type': 'income'},
              {
                'operation_namespace': 'opening_balance',
                'transaction_type': 'expense',
              },
            ],
          );
        });
      });
    });

    group('3/6 financial_corrections and 4/6 financial_invalidations', () {
      Future<void> insertCorrection(SchemaFixture fx) => fx.sql(
        'INSERT INTO financial_corrections(book_id, correction_id, '
        'original_transaction_id, replacement_transaction_id, reason_code, '
        'initiated_by_principal_id, occurred_at_utc, local_date, '
        'time_zone_id, operation_namespace, operation_id) VALUES '
        "('b1', 'c1', 't_o', 't_r', 'x', 'p1', ?, ?, ?, 'not_registered', "
        "'op_c')",
        [fxOccurredAt, fxLocalDate, fxTimeZone],
      );

      Future<void> insertInvalidation(SchemaFixture fx) => fx.sql(
        'INSERT INTO financial_invalidations(book_id, invalidation_id, '
        'original_transaction_id, reason_code, initiated_by_principal_id, '
        'occurred_at_utc, local_date, time_zone_id, operation_namespace, '
        "operation_id) VALUES ('b1', 'i1', 't_o', 'x', 'p1', ?, ?, ?, "
        "'not_registered', 'op_i')",
        [fxOccurredAt, fxLocalDate, fxTimeZone],
      );

      Future<void> setup(SchemaFixture fx) async {
        await fx.postedExpense('t_o', operationId: 'op_o');
        await fx.receipt('expense', 'op_r');
        await fx.draftTransaction(
          't_r',
          type: 'expense',
          operationId: 'op_r',
          from: 'cash1',
          category: 'food',
        );
      }

      test('corrections: rejected (receipt guard), then by FK alone', () {
        return withFixture((fx) async {
          await setup(fx);
          await expectLater(
            insertCorrection(fx),
            rejectedWith('Correction must match its operation Receipt'),
          );
          await fx.sql(
            'DROP TRIGGER financial_correction_receipt_initiator_guard',
          );
          await expectLater(insertCorrection(fx), rejectedWith(_fkFailed));
          expect(await fx.count('financial_corrections'), 0);
        });
      });

      test('invalidations: rejected (receipt guard), then by FK alone', () {
        return withFixture((fx) async {
          await setup(fx);
          await expectLater(
            insertInvalidation(fx),
            rejectedWith('Invalidation must match its operation Receipt'),
          );
          await fx.sql(
            'DROP TRIGGER financial_invalidation_receipt_initiator_guard',
          );
          await expectLater(insertInvalidation(fx), rejectedWith(_fkFailed));
          expect(await fx.count('financial_invalidations'), 0);
        });
      });
    });

    group('5/6 idempotency_transactions', () {
      test('negative: unregistered namespace rejected (result guard), then '
          'by FK alone', () {
        return withFixture((fx) async {
          await fx.postedExpense('t1', operationId: 'op1', withResult: false);
          await expectLater(
            fx.result('not_registered', 'op1', 1, 't1'),
            rejectedWith(
              'Replay result may only reference a matching posted '
              'Transaction',
            ),
          );
          await fx.sql('DROP TRIGGER idempotency_transaction_result_guard');
          await expectLater(
            fx.result('not_registered', 'op1', 1, 't1'),
            rejectedWith(_fkFailed),
          );
          expect(await fx.count('idempotency_transactions'), 0);
        });
      });

      test('negative: cross-link - result namespace differs from its '
          'Transaction namespace (both registered)', () {
        return withFixture((fx) async {
          await fx.postedExpense('t1', operationId: 'op1', withResult: false);
          await fx.receipt('opening_balance', 'op1');
          await expectLater(
            fx.result('opening_balance', 'op1', 1, 't1'),
            rejectedWith(
              'Opening Balance D-13 result must match its positive '
              'Tracking Start',
            ),
          );
          await fx.sql('DROP TRIGGER idempotency_transaction_result_guard');
          await fx.sql(
            'DROP TRIGGER idempotency_opening_balance_tracking_start_guard',
          );
          await expectLater(
            fx.result('opening_balance', 'op1', 1, 't1'),
            rejectedWith(_fkFailed),
          );
          expect(await fx.count('idempotency_transactions'), 0);
        });
      });

      test('positive: matching expense result', () {
        return withFixture((fx) async {
          await fx.postedExpense('t1', operationId: 'op1');
          expect(await fx.count('idempotency_transactions'), 1);
          expect(await fx.rows('PRAGMA foreign_key_check'), isEmpty);
        });
      });
    });

    group('6/6 tracking_starts.opening_balance_operation_namespace', () {
      test('positive: opening_balance result chain commits', () {
        return withFixture((fx) async {
          await fx.accountWithOpeningBalance('ob1', amount: 5000);
          expect(
            await fx.value(
              'SELECT opening_balance_operation_namespace FROM tracking_starts '
              "WHERE account_id = 'ob1'",
            ),
            'opening_balance',
          );
          expect(await fx.rows('PRAGMA foreign_key_check'), isEmpty);
        });
      });

      for (final namespace in ['not_registered', 'expense']) {
        test('negative: "$namespace" rejected by the tracking_starts CHECK '
            '(earliest constraint)', () {
          return withFixture(standardAccounts: false, (fx) async {
            await expectLater(
              fx.db.transaction(() async {
                await fx.insertAccountRows(
                  'acc',
                  type: 'cash',
                  group: 'liquidity',
                  nature: 'asset',
                );
                await fx.trackingStart(
                  'acc',
                  state: 'positive_confirmed',
                  namespace: namespace,
                  operationId: 'ob_acc',
                  ordinal: 1,
                );
              }),
              rejectedWith('CHECK constraint failed'),
            );
            expect(await fx.count('accounts'), 0);
            expect(await fx.count('tracking_starts'), 0);
          });
        });
      }

      test('negative: registered namespace without a D-13 result fails at '
          'COMMIT (deferred FK), leaving nothing behind', () {
        return withFixture(standardAccounts: false, (fx) async {
          await expectLater(
            fx.db.transaction(() async {
              await fx.insertAccountRows(
                'acc',
                type: 'cash',
                group: 'liquidity',
                nature: 'asset',
              );
              await fx.trackingStart(
                'acc',
                state: 'positive_confirmed',
                namespace: 'opening_balance',
                operationId: 'ob_missing',
                ordinal: 1,
              );
            }),
            rejectedWith(_fkFailed),
          );
          expect(await fx.count('accounts'), 0);
          expect(await fx.count('tracking_starts'), 0);
          expect(
            await fx.count('ledger_accounts', "ledger_account_id = 'la_acc'"),
            0,
          );
        });
      });
    });
  });

  group('fail-closed baseline guard (Owner amendment E)', () {
    late Directory directory;
    late String path;

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('wafferly_guard_test_');
      path = '${directory.path}${Platform.pathSeparator}wafferly.sqlite';
    });

    tearDown(() async {
      // A failed holder open closes its database without awaiting; on Windows
      // the file can stay locked briefly.
      for (var attempt = 0; attempt < 50; attempt++) {
        try {
          if (await directory.exists()) await directory.delete(recursive: true);
          return;
        } on FileSystemException {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
      }
    });

    WafferlyDatabase openForeground() => WafferlyDatabase(
      createStorageExecutor(
        absoluteFilePath: path,
        options: schemaTestOptions,
        inBackgroundIsolate: false,
      ),
      storageOptions: schemaTestOptions,
      inBackgroundIsolate: false,
    );

    Future<void> createBaseline() async {
      final database = openForeground();
      await database.customSelect('SELECT 1').get();
      await database.close();
    }

    void rawEdit(String statements) {
      final raw = sqlite.sqlite3.open(path);
      try {
        raw.execute(statements);
      } finally {
        raw.dispose();
      }
    }

    void createOd02File() {
      final raw = sqlite.sqlite3.open(path);
      try {
        raw.execute('PRAGMA foreign_keys = ON');
        raw.execute(File(_od02SchemaPath).readAsStringSync());
        raw.execute(
          "INSERT INTO currencies(code, minor_unit_scale, input_enabled) "
          "VALUES ('EGP', 2, 1)",
        );
        raw.execute('PRAGMA user_version = 1');
      } finally {
        raw.dispose();
      }
    }

    (int, int, List<String>) rawInventory() {
      final raw = sqlite.sqlite3.open(path);
      try {
        final userVersion =
            raw.select('PRAGMA user_version').first.values.first as int;
        final objects =
            raw.select('SELECT COUNT(*) AS c FROM sqlite_master').first['c']
                as int;
        final catalogs = [
          for (final row in raw.select(
            "SELECT name FROM sqlite_master WHERE name IN "
            "('account_types', 'operation_namespaces')",
          ))
            row['name'] as String,
        ];
        return (userVersion, objects, catalogs);
      } finally {
        raw.dispose();
      }
    }

    Future<void> expectGuardFailure(String reason) async {
      final database = openForeground();
      try {
        await expectLater(
          database.customSelect('SELECT 1').get(),
          throwsA(
            isA<WafferlyBaselineException>().having(
              (e) => e.reason,
              'reason',
              reason,
            ),
          ),
        );
      } finally {
        await database.close();
      }
    }

    test('a fresh Phase 3 baseline passes and reopens', () async {
      await createBaseline();
      final database = openForeground();
      try {
        await database.customSelect('SELECT 1').get();
        await database.verifyBaselineCatalogs();
      } finally {
        await database.close();
      }
    });

    test('a stale OD-02 user_version=1 file fails closed and is not '
        'modified', () async {
      createOd02File();
      final before = rawInventory();
      expect(before.$1, 1);
      expect(before.$3, isEmpty);

      await expectGuardFailure('catalog_missing');

      final after = rawInventory();
      expect(after.$1, before.$1);
      expect(after.$2, before.$2);
      expect(after.$3, isEmpty);
    });

    test('an extra account_types row (catalog INSERT is not blocked by SQL) '
        'fails closed on the next open', () async {
      await createBaseline();
      rawEdit(
        'INSERT INTO account_types(type_code, group_code, nature_code) '
        "VALUES ('moneyBorrowed', 'liabilities', 'liability')",
      );
      await expectGuardFailure('account_types_rows');
    });

    test('a changed account_types mapping fails closed', () async {
      await createBaseline();
      rawEdit(
        'DROP TRIGGER account_types_no_update; '
        "UPDATE account_types SET group_code = 'savings' "
        "WHERE type_code = 'cash';",
      );
      await expectGuardFailure('account_types_rows');
    });

    test('a missing namespace row fails closed', () async {
      await createBaseline();
      rawEdit(
        'DROP TRIGGER operation_namespaces_no_delete; '
        'DELETE FROM operation_namespaces '
        "WHERE operation_namespace = 'opening_balance';",
      );
      await expectGuardFailure('operation_namespaces_rows');
    });

    test('an extra namespace row fails closed', () async {
      await createBaseline();
      rawEdit(
        "INSERT INTO operation_namespaces(operation_namespace) VALUES ('income')",
      );
      await expectGuardFailure('operation_namespaces_rows');
    });

    test(
      'non-fatal through the app holder (background isolate): a stale '
      'OD-02 file -> state failed, sanitized diagnostic, no database',
      () async {
        createOd02File();
        final lines = <String>[];
        final holder = WafferlyDatabaseHolder(
          resolveDatabaseFilePath: () async => path,
          log: lines.add,
        );
        final state = await holder.open();
        expect(state, WafferlyDatabaseState.failed);
        expect(holder.database, isNull);
        expect(holder.diagnostic!.reason, 'error');
        expect(holder.diagnostic!.errorType, 'WafferlyBaselineException');
        for (final line in lines) {
          expect(line, isNot(contains(directory.path)));
        }
        expect(rawInventory().$3, isEmpty);
      },
    );
  });
}

/// FK edges of [table] as `parent:from>to,from>to` strings.
Future<Set<String>> _foreignKeys(SchemaFixture fx, String table) async {
  final rows = await fx.rows(
    "SELECT id, seq, \"table\" AS parent, \"from\" AS f, \"to\" AS t "
    "FROM pragma_foreign_key_list('$table') ORDER BY id, seq",
  );
  final byId = <Object?, List<Map<String, Object?>>>{};
  for (final row in rows) {
    byId.putIfAbsent(row['id'], () => []).add(row);
  }
  return {
    for (final edge in byId.values)
      '${edge.first['parent']}:'
          '${edge.map((r) => '${r['f']}>${r['t']}').join(',')}',
  };
}
