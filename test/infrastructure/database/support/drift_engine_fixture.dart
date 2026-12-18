// Shared fixture of the Phase 3 gate tests (chunk G1a): the real Drift path on
// a file-backed temp database opened by WafferlyDatabaseHolder with its
// production settings, with close-and-reopen of the same file.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:wafferly/core/money/money.dart';
import 'package:wafferly/financial_engine/commands/expense/expense_intent.dart';
import 'package:wafferly/financial_engine/commands/shared/transaction_metadata.dart';
import 'package:wafferly/financial_engine/execution/operation_execution_envelope.dart';
import 'package:wafferly/financial_engine/execution_context/execution_context.dart';
import 'package:wafferly/financial_engine/idempotency/idempotency_record.dart';
import 'package:wafferly/financial_engine/idempotency/operation_identity_key.dart';
import 'package:wafferly/financial_engine/operations/expense_operation.dart';
import 'package:wafferly/financial_engine/operations/operation_namespace.dart';
import 'package:wafferly/financial_engine/results/operation_result.dart';
import 'package:wafferly/infrastructure/database/drift_account_opening_service.dart';
import 'package:wafferly/infrastructure/database/drift_financial_engine_factory.dart';
import 'package:wafferly/infrastructure/database/drift_idempotency_store.dart';
import 'package:wafferly/infrastructure/database/drift_time_zone_resolver.dart';
import 'package:wafferly/infrastructure/database/wafferly_database.dart'
    show WafferlyDatabase;
import 'package:wafferly/infrastructure/database/wafferly_database_holder.dart';

const _created = '2026-12-01T00:00:00.000Z';

/// The fixed UTC clock of every Engine in these tests.
final gateClock = DateTime.utc(2026, 12, 18, 8);

/// 23:30 UTC on 17 Dec is 01:30 on 18 Dec in Etc/GMT-2 (UTC+02:00).
final gateInstant = DateTime.utc(2026, 12, 17, 23, 30);

/// Every table an Expense or an account opening may write.
const gateTables = [
  'ledger_accounts',
  'accounts',
  'tracking_starts',
  'financial_idempotency_receipts',
  'transactions',
  'opening_balance_details',
  'journals',
  'ledger_entries',
  'idempotency_transactions',
];

/// All rows of every [gateTables] table, in a stable order.
typedef GateSnapshot = Map<String, List<Map<String, Object?>>>;

final class DriftEngineFixture {
  DriftEngineFixture._(this.directory, this.path, this._holder);

  final Directory directory;
  final String path;
  WafferlyDatabaseHolder? _holder;

  WafferlyDatabaseHolder get holder => _holder!;

  WafferlyDatabase get db => holder.database!;

  /// Opens a new temp database with Book `b1` (owner `p1`), its system Ledger
  /// Accounts, two categories and two liquidity Accounts, `wallet` and
  /// `wallet2`, opened through the real Engine as `not_entered`.
  static Future<DriftEngineFixture> open() async {
    final directory = await Directory.systemTemp.createTemp(
      'wafferly_gate_g1a_',
    );
    final path = '${directory.path}${Platform.pathSeparator}wafferly.sqlite';
    final fixture = DriftEngineFixture._(
      directory,
      path,
      await _openHolder(path),
    );
    await fixture._seed();
    return fixture;
  }

  static Future<WafferlyDatabaseHolder> _openHolder(String path) async {
    final holder = WafferlyDatabaseHolder(
      resolveDatabaseFilePath: () async => path,
      log: (_) {},
    );
    expect(await holder.open(), WafferlyDatabaseState.opened);
    return holder;
  }

  /// Closes the database; the file stays.
  Future<void> close() async {
    final holder = _holder;
    _holder = null;
    await holder?.database?.close();
  }

  /// Opens the same file again through a new holder.
  Future<void> openAgain() async {
    expect(_holder, isNull, reason: 'close() first');
    _holder = await _openHolder(path);
    expect(holder.diagnostic!.fileExistedBefore, isTrue);
  }

  Future<void> reopen() async {
    await close();
    await openAgain();
  }

  Future<void> dispose() async {
    await close();
    if (await directory.exists()) await directory.delete(recursive: true);
  }

  /// A new Engine from the real factory on the current holder.
  DriftFinancialEngine engine() => DriftFinancialEngineFactory.create(
    holder: holder,
    timeZoneResolver: const FixedOffsetTimeZoneResolver(),
    utcClock: () => gateClock,
  );

  Future<void> sql(String statement, [List<Object?> args = const []]) =>
      db.customStatement(statement, args);

  Future<List<Map<String, Object?>>> rows(String query) async => [
    for (final row in await db.customSelect(query).get()) row.data,
  ];

  Future<Object?> pragma(String name) async =>
      (await rows('PRAGMA $name')).single.values.first;

  Future<GateSnapshot> snapshot() async => {
    for (final table in gateTables)
      table: await rows('SELECT * FROM $table ORDER BY 1, 2, 3, 4'),
  };

  Future<IdempotencyRecord?> storedRecord(
    OperationNamespace namespace,
    String operationId,
  ) => DriftIdempotencyStore(db).findRecord(
    OperationIdentityKey(
      bookId: 'b1',
      namespace: namespace,
      operationId: operationId,
    ).encode(),
  );

  Future<void> expectIntegrity() async {
    expect(await rows('PRAGMA foreign_key_check'), isEmpty);
    expect(await rows('PRAGMA integrity_check'), [
      {'integrity_check': 'ok'},
    ]);
  }

  Future<void> _seed() async {
    await sql(
      "INSERT INTO principals(principal_id, created_at_utc) VALUES ('p1', "
      "'$_created')",
    );
    await sql(
      'INSERT INTO books(book_id, owner_principal_id, name, '
      'base_currency_code, time_zone_id, created_at_utc) '
      "VALUES ('b1', 'p1', 'Book', 'EGP', 'Etc/GMT-2', '$_created')",
    );
    await sql(
      'INSERT INTO members(book_id, member_id, display_name) '
      "VALUES ('b1', 'owner', 'Owner')",
    );
    await sql(
      'INSERT INTO categories(book_id, category_id, name, created_at_utc) '
      "VALUES ('b1', 'dailyTransport', 'Daily transport', '$_created'), "
      "('b1', 'bills', 'Bills', '$_created')",
    );
    await sql(
      'INSERT INTO ledger_accounts(book_id, ledger_account_id, '
      "chart_account_id, currency_code) VALUES ('b1', 'la_expense', "
      "'expense', 'EGP'), ('b1', 'la_obe', 'opening_balance_equity', 'EGP')",
    );
    for (final accountId in ['wallet', 'wallet2']) {
      expect(
        await openGateAccount(
          engine(),
          accountId,
          opening: DriftNotEnteredOpening(occurredAt: gateInstant),
        ),
        isA<DriftAccountOpened>(),
      );
    }
  }
}

OperationScope gateScope() =>
    OperationScope(bookId: 'b1', initiatedByPrincipalId: 'p1');

ExecutionContext gateContext(String key) => ExecutionContext(
  idempotencyKey: key,
  actorMemberId: 'owner',
  source: 'manual',
  commandType: 'Phase3GateG1a',
);

ExpenseOperation gateExpense(
  String key, {
  String account = 'wallet',
  String amount = '25.75',
  String category = 'dailyTransport',
  String currency = 'EGP',
  DateTime? occurredAt,
}) => ExpenseOperation(
  intent: ExpenseIntent(
    sourceAccountId: account,
    amount: Money.parse(amount),
    categoryId: category,
    isExceptional: false,
    actorMemberId: 'owner',
  ),
  metadata: TransactionMetadata(
    occurredAt: occurredAt ?? gateInstant,
    note: 'bus',
    paymentMethod: 'cash',
    currencyCode: currency,
  ),
  context: gateContext(key),
);

Future<OperationResult> runGateExpense(
  DriftFinancialEngine engine,
  ExpenseOperation operation,
) => engine.execute(operation, operation.context, scope: gateScope());

DriftPositiveOpening gatePositive({
  String amount = '1500.25',
  DateTime? occurredAt,
}) => DriftPositiveOpening(
  amount: Money.parse(amount),
  occurredAt: occurredAt ?? gateInstant,
  paymentMethod: 'cash',
  note: 'opening',
);

DriftAccountOpeningRequest gateAccountRequest(
  String accountId, {
  DriftOpeningState? opening,
}) => DriftAccountOpeningRequest(
  accountId: accountId,
  name: 'Account $accountId',
  typeCode: 'cash',
  groupCode: 'liquidity',
  natureCode: 'asset',
  currencyCode: 'EGP',
  opening: opening ?? gatePositive(),
);

Future<DriftAccountOpeningResult> openGateAccount(
  DriftFinancialEngine engine,
  String accountId, {
  DriftOpeningState? opening,
  String key = 'ob-1',
}) => engine.openAccount(
  gateAccountRequest(accountId, opening: opening),
  gateContext(key),
  scope: gateScope(),
);

List<String> createdIds(OperationResult? result) =>
    (result! as OperationSucceeded).summary.createdTransactionIds;

Matcher failedWith(String fragment) => isA<OperationFailed>().having(
  (result) => result.error.toString(),
  'error',
  contains(fragment),
);

Matcher openingFailedWith(String fragment) =>
    isA<DriftAccountOpeningFailed>().having(
      (result) => result.error.toString(),
      'error',
      contains(fragment),
    );

Matcher openingConflict(String reason) => isA<DriftAccountOpeningConflict>()
    .having((result) => result.reason, 'reason', reason);

Matcher openedAccount({required bool replayed}) => isA<DriftAccountOpened>()
    .having((result) => result.replayed, 'replayed', replayed);
