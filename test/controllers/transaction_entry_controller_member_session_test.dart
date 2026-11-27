import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:wafferly/constants/transaction_constants.dart';
import 'package:wafferly/controllers/transaction_entry_controller.dart';
import 'package:wafferly/features/members/models/member_model.dart';
import 'package:wafferly/models/account.dart';
import 'package:wafferly/models/transaction.dart';
import 'package:wafferly/services/transaction_application_service.dart';
import 'package:wafferly/widgets/expense_entry/member/member_selector.dart';

class _UnusedTransactionApplicationService
    implements TransactionApplicationService {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory hiveDirectory;

  setUpAll(() async {
    hiveDirectory = await Directory.systemTemp.createTemp(
      'wafferly_member_session_test_',
    );
    Hive.init(hiveDirectory.path);

    final accountAdapter = AccountAdapter();
    if (!Hive.isAdapterRegistered(accountAdapter.typeId)) {
      Hive.registerAdapter<Account>(accountAdapter);
    }

    final memberAdapter = MemberModelAdapter();
    if (!Hive.isAdapterRegistered(memberAdapter.typeId)) {
      Hive.registerAdapter<MemberModel>(memberAdapter);
    }

    await Hive.openBox<Account>('accounts');
    await Hive.openBox<MemberModel>('members');
  });

  setUp(() async {
    await Hive.box<Account>('accounts').clear();
    await Hive.box<MemberModel>('members').clear();

    await Hive.box<MemberModel>('members').putAll({
      'me': const MemberModel(
        id: 'member-me',
        name: 'ME',
        relationshipId: 'me',
        isOwner: true,
      ),
      'family': const MemberModel(
        id: 'member-family',
        name: 'Family Member',
        relationshipId: 'family',
      ),
    });
  });

  tearDownAll(() async {
    await Hive.close();
    if (await hiveDirectory.exists()) {
      await hiveDirectory.delete(recursive: true);
    }
  });

  TransactionEntryController createController() {
    return TransactionEntryController(
      transactionService: _UnusedTransactionApplicationService(),
    );
  }

  group('Transaction entry member session', () {
    test('switching between Expense and Income restores original ME', () {
      final controller = createController();
      addTearDown(controller.dispose);

      expect(controller.selectedMemberId, 'member-me');

      controller.selectMember('member-family');
      expect(controller.selectedMemberId, 'member-family');

      controller.setTransactionType(TransactionType.income);
      expect(controller.selectedMemberId, 'member-me');

      controller.selectMember('member-family');
      expect(controller.selectedMemberId, 'member-family');

      controller.setTransactionType(TransactionType.expense);
      expect(controller.selectedMemberId, 'member-me');

      // Transfer is neutral and does not clear the current session choice.
      controller.selectMember('member-family');
      controller.setTransactionType(TransactionType.transfer);
      expect(controller.selectedMemberId, 'member-family');
      controller.setTransactionType(TransactionType.expense);
      expect(controller.selectedMemberId, 'member-family');

      // Crossing from Expense to Income after the Transfer visit resets to ME.
      controller.setTransactionType(TransactionType.income);
      expect(controller.selectedMemberId, 'member-me');
    });

    test('a new controller starts a fresh page session at ME', () {
      final firstSession = createController();
      firstSession.selectMember('member-family');
      expect(firstSession.selectedMemberId, 'member-family');
      firstSession.dispose();

      final secondSession = createController();
      addTearDown(secondSession.dispose);

      expect(secondSession.selectedMemberId, 'member-me');
    });

    test('editing a transaction with NULL actor does not synthesize ME', () {
      final controller = createController();
      addTearDown(controller.dispose);

      final historicalTransaction = Transaction(
        id: 'historical-null-actor',
        amount: 125,
        type: TransactionType.expense,
        date: DateTime(2026, 1, 15),
        fromAccountId: 'missing-account-is-allowed-for-this-controller-test',
        actorMemberId: null,
      );

      controller.loadTransaction(historicalTransaction);

      expect(controller.isEditing, isTrue);
      expect(controller.selectedMemberId, isNull);

      // Only an explicit member selection adds an Actor to this edit.
      controller.selectMember('member-family');
      expect(controller.selectedMemberId, 'member-family');
    });

    test('editing an existing Actor displays the stored member unchanged', () {
      final controller = createController();
      addTearDown(controller.dispose);

      final historicalTransaction = Transaction(
        id: 'historical-family-actor',
        amount: 90,
        type: TransactionType.expense,
        date: DateTime(2026, 2, 10),
        fromAccountId: 'missing-account-is-allowed-for-this-controller-test',
        actorMemberId: 'member-family',
      );

      controller.loadTransaction(historicalTransaction);

      expect(controller.isEditing, isTrue);
      expect(controller.selectedMemberId, 'member-family');
    });
  });

  testWidgets(
    'a single available member can be explicitly selected for a NULL Actor',
    (tester) async {
      late BuildContext sheetContext;
      String? selectedMemberId;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              sheetContext = context;
              return const Scaffold(body: SizedBox.shrink());
            },
          ),
        ),
      );

      await MemberSelector.show(
        context: sheetContext,
        members: const [
          MemberModel(
            id: 'member-me',
            name: 'ME',
            relationshipId: 'me',
            isOwner: true,
          ),
        ],
        selectedMemberId: null,
        onSelected: (memberId) => selectedMemberId = memberId,
        anchorKey: GlobalKey(),
      );

      expect(selectedMemberId, 'member-me');
    },
  );

  test('expense form reset does not overwrite the session member', () {
    final source = File(
      'lib/controllers/transaction_entry_controller.dart',
    ).readAsStringSync();

    final resetStart = source.indexOf('void _resetExpenseForm()');
    final resetEnd = source.indexOf('void _resetTransferForm()', resetStart);

    expect(resetStart, greaterThanOrEqualTo(0));
    expect(resetEnd, greaterThan(resetStart));

    final resetBody = source.substring(resetStart, resetEnd);
    expect(resetBody, isNot(contains('_sessionMemberId =')));
    expect(resetBody, isNot(contains('_selectedMemberId =')));
  });
}
