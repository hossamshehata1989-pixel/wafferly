// main.dart

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'infrastructure/database/wafferly_database_holder.dart';

import 'features/members/controllers/members_controller.dart';
import 'features/members/models/member_model.dart';

import 'models/account.dart';
import 'models/budget.dart';
import 'models/goal.dart';

import 'models/enums/account_enums.dart';
import 'models/enums/budget_period.dart';
import 'models/enums/goal_status.dart';

import 'models/transaction.dart';
import 'models/ledger_entry.dart';
import 'models/enums/entry_type.dart';
import 'models/enums/ledger_purpose.dart';
import 'models/ledger_account.dart';
import 'models/enums/ledger_account_type.dart';

import 'adapters/account_migration_adapter.dart';

import 'screens/main_navigation.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';

import 'features/settings/controller/settings_controller.dart';
import 'features/analysis/registry/category_registry.dart';


import 'models/enums/goal_type.dart';

import 'models/goal_activity.dart';

import 'models/commitment.dart';
import 'models/schedule_rule.dart';
import 'models/schedule_occurrence.dart';

import 'models/enums/commitment_type.dart';
import 'models/enums/commitment_status.dart';
import 'models/enums/commitment_amount_mode.dart';
import 'models/enums/frequency.dart';
import 'models/enums/schedule_occurrence_status.dart';

import 'services/financial_action_engine.dart';
import 'services/providers/commitment_action_provider.dart';
import 'services/schedule_occurrence_service.dart';
import 'services/schedule_evaluator.dart';


// NEW imports for Engine and Application Service
import 'bootstrap/financial_engine_bootstrap.dart';
import 'financial_engine/engine/financial_operation_engine.dart';
import 'services/transaction_application_service.dart';
import 'services/transaction_query_service.dart';
import 'core/money/money.dart';
import 'core/planning/bootstrap/planning_engine_bootstrap.dart';
import 'core/planning/engine/planning_engine.dart';
import 'core/planning/infrastructure/persistence/hive_allocation_record.dart';
import 'credit_card/domain/credit_card_profile.dart';
import 'credit_card/infrastructure/hive_credit_card_profile_repository.dart';
import 'application/credit_card/credit_card_financing_application_service.dart';
import 'services/manual_reserve_application_service.dart';

import 'services/balance_service.dart';
import 'features/members/services/member_seeder.dart';
import 'core/planning/services/available_balance_projection_service.dart';
import 'services/goal_allocation_service.dart';
import 'services/goal_funding_projection_service.dart';
import 'services/reserved_money_projection_service.dart';
import 'services/ledger_account_seeder.dart';

import 'services/schedule_rule_service.dart';
import 'services/scheduled_execution_journal.dart';



import 'models/financing/financing_contract.dart';
import 'models/financing/financing_schedule.dart';
import 'models/financing/financing_installment.dart';
import 'models/financing/statement_installment_contribution.dart';
import 'models/financing/financing_conversion_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // ====================================================
  // Debug Flags
  // ====================================================

  const bool resetDb =
      false; // Set to true to clear alldata on app start (for testing)
  const bool runFinancialActionEngineTest = false;

  // ====================================================
  // Optional DB Reset
  // ====================================================

  if (resetDb) {
    await Hive.deleteBoxFromDisk('accounts');
    await Hive.deleteBoxFromDisk('transactions');
    await Hive.deleteBoxFromDisk('ledger_entries');
    await Hive.deleteBoxFromDisk('ledger_accounts');
    await Hive.deleteBoxFromDisk('budgets');
    await Hive.deleteBoxFromDisk('goals');
    await Hive.deleteBoxFromDisk('members');
    await Hive.deleteBoxFromDisk('credit_card_profiles');
  }

  // ====================================================
  // Account & Transaction Adapters
  // ====================================================

  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(AccountMigrationAdapter());
  }

  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(AccountNatureAdapter());
  }

  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(AccountGroupAdapter());
  }

  if (!Hive.isAdapterRegistered(10)) {
    Hive.registerAdapter(TransactionAdapter());
  }

  // ====================================================
  // Ledger Foundation
  // ====================================================

  if (!Hive.isAdapterRegistered(20)) {
    Hive.registerAdapter(EntryTypeAdapter());
  }

  if (!Hive.isAdapterRegistered(21)) {
    Hive.registerAdapter(LedgerPurposeAdapter());
  }

  if (!Hive.isAdapterRegistered(22)) {
    Hive.registerAdapter(LedgerEntryAdapter());
  }

  // ====================================================
  // LedgerAccount Foundation
  // ====================================================

  if (!Hive.isAdapterRegistered(30)) {
    Hive.registerAdapter(LedgerAccountTypeAdapter());
  }

  if (!Hive.isAdapterRegistered(31)) {
    Hive.registerAdapter(LedgerAccountAdapter());
  }

  // ====================================================
  // Budget Engine
  // ====================================================

  if (!Hive.isAdapterRegistered(40)) {
    Hive.registerAdapter(BudgetPeriodAdapter());
  }

  if (!Hive.isAdapterRegistered(41)) {
    Hive.registerAdapter(BudgetAdapter());
  }

  // ====================================================
  // Goals Foundation
  // ====================================================

  if (!Hive.isAdapterRegistered(60)) {
    Hive.registerAdapter(GoalAdapter());
  }

  if (!Hive.isAdapterRegistered(61)) {
    Hive.registerAdapter(GoalStatusAdapter());
  }

  if (!Hive.isAdapterRegistered(62)) {
    Hive.registerAdapter(GoalTypeAdapter());
  }

  // ====================================================
  // Members Feature
  // ====================================================

  if (!Hive.isAdapterRegistered(70)) {
    Hive.registerAdapter(MemberModelAdapter());
  }

  if (!Hive.isAdapterRegistered(90)) {
    Hive.registerAdapter(GoalActivityAdapter());
  }


  // ====================================================
  // Commitment Foundation
  // ====================================================

  if (!Hive.isAdapterRegistered(91)) {
    Hive.registerAdapter(CommitmentTypeAdapter());
  }

  if (!Hive.isAdapterRegistered(92)) {
    Hive.registerAdapter(CommitmentStatusAdapter());
  }

  if (!Hive.isAdapterRegistered(93)) {
    Hive.registerAdapter(CommitmentAmountModeAdapter());
  }

  if (!Hive.isAdapterRegistered(94)) {
    Hive.registerAdapter(FrequencyAdapter());
  }

  if (!Hive.isAdapterRegistered(95)) {
    Hive.registerAdapter(ScheduleRuleAdapter());
  }

  if (!Hive.isAdapterRegistered(98)) {
    Hive.registerAdapter(ScheduleOccurrenceAdapter());
  }

  if (!Hive.isAdapterRegistered(99)) {
    Hive.registerAdapter(ScheduleOccurrenceStatusAdapter());
  }

  if (!Hive.isAdapterRegistered(96)) {
    Hive.registerAdapter(CommitmentAdapter());
  }


  // ====================================================
  // Financing Contract Foundation
  // ====================================================

  if (!Hive.isAdapterRegistered(110)) {
    Hive.registerAdapter(FinancingContractAdapter());
  }
  if (!Hive.isAdapterRegistered(111)) {
    Hive.registerAdapter(FinancingScheduleAdapter());
  }
  if (!Hive.isAdapterRegistered(112)) {
    Hive.registerAdapter(FinancingInstallmentAdapter());
  }
  if (!Hive.isAdapterRegistered(113)) {
    Hive.registerAdapter(StatementInstallmentContributionAdapter());
  }
  if (!Hive.isAdapterRegistered(114)) {
    Hive.registerAdapter(FinancingConversionEventAdapter());
  }

  if (!Hive.isAdapterRegistered(100)) {
    Hive.registerAdapter(CreditCardProfileAdapter());
  }

  // ====================================================
  // Planning Allocation Persistence
  // ====================================================

  if (!Hive.isAdapterRegistered(97)) {
    Hive.registerAdapter(HiveAllocationRecordAdapter());
  }

  // ====================================================
  // Open Boxes
  // ====================================================

  await Hive.openBox<Account>('accounts');
  await Hive.openBox<CreditCardProfile>('credit_card_profiles');
  await Hive.openBox<FinancingContract>('financing_contracts');
  await Hive.openBox<FinancingSchedule>('financing_schedules');
  await Hive.openBox<FinancingInstallment>('financing_installments');
  await Hive.openBox<StatementInstallmentContribution>(
    'statement_installment_contributions',
  );
  await Hive.openBox<FinancingConversionEvent>(
    'financing_conversion_events',
  );

  await Hive.openBox<Transaction>('transactions');
  await Hive.openBox<Map>('financial_corrections');
  await Hive.openBox<Map>('financial_invalidations');
  await Hive.openBox<Map>('financial_idempotency');
  await Hive.openBox<Map>('financial_traceability');
  await Hive.openBox<LedgerEntry>('ledger_entries');
  await Hive.openBox<LedgerAccount>('ledger_accounts');
  await LedgerAccountSeeder().seedIfNeeded();
  await Hive.openBox<Budget>('budgets');
  await Hive.openBox<Goal>('goals');
  await Hive.openBox<MemberModel>('members');
  await MemberSeeder.ensureOwnerExists();
  await Hive.openBox<HiveAllocationRecord>('planning_allocations');
  await Hive.openBox<GoalActivity>('goal_activities');
  await Hive.openBox<Commitment>('commitments');

  await Hive.openBox<ScheduleRule>('schedule_rules');
  await Hive.openBox<ScheduleOccurrence>('schedule_occurrences');
  await Hive.openBox<Map>(ScheduledExecutionJournal.boxName);

  // ====================================================
  // Financial Action Engine Test
  // ====================================================

  if (runFinancialActionEngineTest) {
    {
      final engine = FinancialActionEngine(
        providers: [
CommitmentActionProvider(
  evaluator: const ScheduleEvaluator(),
  occurrenceService: ScheduleOccurrenceService(
  ruleService: ScheduleRuleService(),
),
)        ],
      );

      final contexts = await engine.getActions(today: DateTime.now());

      debugPrint('');
      debugPrint('========== FINANCIAL ACTION ENGINE ==========');
      debugPrint('TOTAL ACTIONS: ${contexts.length}');
      debugPrint('');

      for (final context in contexts) {
        debugPrint(
          '${context.action.state.name.toUpperCase()} | '
          '${context.action.kind.name} | '
          '${context.action.title} | '
          '${context.action.amount}',
        );
      }

      debugPrint('=============================================');
    }
  }

  // ====================================================
  // Initialize Registries
  // ====================================================

  CategoryRegistry.initialize();
  // ====================================================
  // Create shared services
  // ====================================================

  final transactionBox = Hive.box<Transaction>('transactions');

  // ====================================================
  // Planning Engine + Planning Read Side
  // ====================================================

  final allocationRepository =
      PlanningEngineBootstrap.createProductionAllocationRepository();

  final availableBalanceProjectionService = AvailableBalanceProjectionService(
    allocationRepository: allocationRepository,
  );

  // ====================================================
  // Financial Engine
  // ====================================================

  final balanceService = BalanceService(
    availableBalanceProjectionService: availableBalanceProjectionService,
  );

  // ====================================================
  // Planning Engine
  // ====================================================

  final planningEngine = PlanningEngineBootstrap.create(
    allocationRepository: allocationRepository,
    availableBalanceProjectionService: availableBalanceProjectionService,
    accountBalanceProvider: (accountId) =>
        Money.fromDouble(balanceService.getBalance(accountId)),
  );

  final engineContext = FinancialEngineBootstrap.create(
    balanceService: balanceService,
    transactionBox: transactionBox,
    correctionBox: Hive.box<Map>('financial_corrections'),
    invalidationBox: Hive.box<Map>('financial_invalidations'),
    idempotencyBox: Hive.box<Map>('financial_idempotency'),
    traceabilityBox: Hive.box<Map>('financial_traceability'),
    allocationRepository: allocationRepository,
    creditCardProfileRepository: HiveCreditCardProfileRepository(
      Hive.box<CreditCardProfile>('credit_card_profiles'),
    ),
  );

  // ====================================================
  // Drift database (Phase 2.6): opened once, non-fatal, not a source of truth
  // ====================================================
  await WafferlyDatabaseHolder.shared.open();

  final engine = engineContext.engine;
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MembersController()),
        ChangeNotifierProvider(
          create: (_) => SettingsController()..loadSettings(),
        ),

        Provider<FinancialOperationEngine>(create: (_) => engine),

        Provider<PlanningEngine>(create: (_) => planningEngine),

        Provider<GoalFundingProjectionService>(
          create: (_) => GoalFundingProjectionService(
            allocationRepository: allocationRepository,
          ),
        ),

        Provider<ReservedMoneyProjectionService>(
          create: (_) => ReservedMoneyProjectionService(
            allocationRepository: allocationRepository,
          ),
        ),

        Provider<GoalAllocationService>(
          create: (context) => GoalAllocationService(
            engine: context.read<PlanningEngine>(),
            projectionService: context.read<GoalFundingProjectionService>(),
          ),
        ),

        Provider<AvailableBalanceProjectionService>(
          create: (_) => availableBalanceProjectionService,
        ),

        Provider<ManualReserveApplicationService>(
          create: (_) =>
              ManualReserveApplicationService(engine: planningEngine),
        ),

        Provider<TransactionQueryService>(
          create: (_) => const TransactionQueryService(),
        ),

        Provider<TransactionApplicationService>(
          create: (context) => TransactionApplicationService(
            engine: engine,
            transactionQueryService: context.read<TransactionQueryService>(),
          ),
        ),

        Provider<CreditCardFinancingApplicationService>(
          create: (_) => CreditCardFinancingApplicationService(),
        ),
        
      ],
      child: const WafferlyApp(),
    ),
  );
}

class WafferlyApp extends StatelessWidget {
  const WafferlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wafferly',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.darkTheme,
      home: const MainNavigation(),
    );
  }
}
