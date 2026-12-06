import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:wafferly/controllers/transaction_entry_controller.dart';
import 'package:wafferly/credit_card/domain/credit_card_profile.dart';
import 'package:wafferly/application/credit_card/credit_card_first_due_date_policy.dart';
import 'package:wafferly/credit_card/infrastructure/hive_credit_card_profile_repository.dart';
import 'package:wafferly/core/planning/bootstrap/planning_engine_bootstrap.dart';
import 'package:wafferly/core/planning/services/available_balance_projection_service.dart';
import 'package:wafferly/models/account.dart';
import 'package:wafferly/models/enums/account_enums.dart';
import 'package:wafferly/services/balance_service.dart';
import 'package:wafferly/theme/app_colors.dart';
import 'package:wafferly/theme/responsive_metrics.dart';
import 'package:wafferly/widgets/bottom_sheet/sheet_footer.dart';
import 'package:wafferly/widgets/bottom_sheet/wafferly_bottom_sheet.dart';
import 'package:wafferly/screens/accounts/add_account/add_account_screen.dart';
import 'package:wafferly/models/enums/section_type.dart';
import 'package:wafferly/features/transactions/models/expense_payment_mode.dart';
import 'package:wafferly/features/members/models/member_model.dart';
import 'package:wafferly/widgets/expense_entry/member/member_selector.dart';
import 'package:wafferly/config/category_config.dart';
import 'package:wafferly/config/category_type.dart';
import 'package:wafferly/l10n/app_localizations.dart';
import 'package:wafferly/utils/category_icons.dart';
import 'package:wafferly/widgets/shared/credit_card_visual.dart';

/// Installment screen palette. Keep responsive metrics independent from theme changes.
const Color _screenNavy = Color(0xFF071326);
const Color _surfaceNavy = Color(0xFF14243D);
const Color _surfaceNavyLight = Color(0xFF1B2E4A);
const Color _neonPurple = Color(0xFFD36BFF);
const Color _neonPurpleBright = Color(0xFFB52CF2);
const Color _neonPurpleDeep = Color(0xFF7124C8);
const Color _neonTeal = Color(0xFF00D8D0);

/// The payment sheet consumes the app-wide responsive metric definitions.
/// Compact height follows ResponsiveMetrics.isCompactHeight (the shared
/// project threshold), rather than introducing a page-local 820dp threshold.
bool _isShortResponsiveScreen(BuildContext context) =>
    ResponsiveMetrics.of(context).isCompactHeight;

/// Wide layout is based on the shared Mobile / Tablet / Desktop classification.
bool _isLargeResponsiveScreen(BuildContext context) {
  final metrics = ResponsiveMetrics.of(context);
  return metrics.isTablet || metrics.isDesktop;
}

/// Apply the central design tokens only in the growth direction. This keeps
/// already-approved compact-phone values stable while allowing wider/taller
/// viewports to use the project's shared size, text, spacing and height scales.
double _metricSize(BuildContext context, double value) {
  final metrics = ResponsiveMetrics.of(context);
  return metrics.sizeScale > 1.0 ? metrics.size(value) : value;
}

double _metricText(BuildContext context, double value) {
  final metrics = ResponsiveMetrics.of(context);
  return metrics.textScale > 1.0 ? metrics.text(value) : value;
}

double _metricSpacing(BuildContext context, double value) {
  final metrics = ResponsiveMetrics.of(context);
  return metrics.spacingScale > 1.0 ? metrics.spacing(value) : value;
}

double _metricHeight(BuildContext context, double value) {
  final metrics = ResponsiveMetrics.of(context);
  return metrics.heightScale > 1.0 ? metrics.h(value) : value;
}

Future<bool> showPaymentMethodSheet({
  required BuildContext context,
  required TransactionEntryController controller,
  ExpensePaymentMode? initialMode,
  bool installmentOnly = false,
}) async {
  if (installmentOnly) {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => _InstallmentFullScreenPage(
          controller: controller,
          initialMode: initialMode,
        ),
      ),
    );
    return result ?? false;
  }

  final media = MediaQuery.of(context);
  final availableHeight = media.size.height - media.viewInsets.bottom;
  final compactScreen = media.size.width < 390;
  final maxSheetHeight =
      (availableHeight > 0 ? availableHeight : media.size.height) *
      (compactScreen ? .92 : .86);
  final result = await WafferlyBottomSheet.show<bool>(
    context: context,
    scrollable: false,
    bodyPadding: EdgeInsets.fromLTRB(
      compactScreen ? 5 : 8,
      compactScreen ? 2 : 4,
      compactScreen ? 5 : 8,
      compactScreen ? 3 : 6,
    ),
    child: Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 430, maxHeight: maxSheetHeight),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(2, 0, 2, 4),
          child: _PaymentMethodSheet(
            controller: controller,
            initialMode: initialMode,
            installmentOnly: false,
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}

class _InstallmentFullScreenPage extends StatelessWidget {
  const _InstallmentFullScreenPage({
    required this.controller,
    this.initialMode,
  });

  final TransactionEntryController controller;
  final ExpensePaymentMode? initialMode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _screenNavy,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _PaymentMethodSheet(
              controller: controller,
              initialMode: initialMode,
              installmentOnly: true,
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodSheet extends StatefulWidget {
  const _PaymentMethodSheet({
    required this.controller,
    this.initialMode,
    this.installmentOnly = false,
  });

  final TransactionEntryController controller;
  final ExpensePaymentMode? initialMode;
  final bool installmentOnly;

  @override
  State<_PaymentMethodSheet> createState() => _PaymentMethodSheetState();
}

class _PaymentMethodSheetState extends State<_PaymentMethodSheet> {
  late Future<_PaymentSources> _future;
  ExpensePaymentMode _mode = ExpensePaymentMode.fullPayment;
  String? _financingSourceId;
  int _installmentMonths = 6;
  double _downPayment = 0;
  String? _downPaymentAccountId;
  late DateTime _firstDueDate;
  bool _firstDueDateManuallySet = false;
  final GlobalKey _memberAnchorKey = GlobalKey();
  bool _savingPlan = false;
  String? _installmentErrorMessage;

  TransactionEntryController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _mode = widget.installmentOnly
        ? (widget.initialMode ?? controller.expensePaymentMode)
        : ExpensePaymentMode.fullPayment;
    _future = _loadSources();
    _downPayment = 0;
    _firstDueDate = _addMonths(controller.selectedDate, 1);
    _future.then((sources) {
      if (!mounted || _financingSourceId != null) return;

      // When this flow was opened from a Credit Card transaction, preserve
      // that exact originating card as the financing source. In all other
      // flows, leave the dropdown empty until the user explicitly chooses.
      final lockedId = controller.lockedCreditCardSourceAccountId;
      if (lockedId == null || lockedId.isEmpty) return;

      _CreditCardSource? lockedCard;
      for (final card in sources.creditCards) {
        if (card.account.id == lockedId) {
          lockedCard = card;
          break;
        }
      }
      if (lockedCard == null) return;

      setState(() {
        _financingSourceId = lockedCard!.account.id;
        _firstDueDate = _defaultFirstDueDate(lockedCard!);
      });
    });
  }

  double _parseAmount() => double.tryParse(controller.amount) ?? 0;

  /// The credit card that opened a locked installment flow is the canonical
  /// financing source. Do not infer its identity from the mutable UI selection.
  String? get _effectiveFinancingSourceId {
    final lockedId = controller.lockedCreditCardSourceAccountId;
    if (lockedId != null && lockedId.isNotEmpty) return lockedId;
    return _financingSourceId;
  }

  bool _isSameFinancingCard(String accountId) =>
      accountId == _effectiveFinancingSourceId;

  String _currencyCode() {
    // The financing dropdown intentionally starts empty. Never pass a null
    // key to Hive: Box.get expects a non-null key and would throw a cast error.
    final financingSourceId = _effectiveFinancingSourceId;
    if (financingSourceId == null || financingSourceId.isEmpty) {
      return controller.currentCurrency;
    }

    final selected =
        Hive.box<Account>('accounts').get(financingSourceId);
    if (selected != null && selected.currency.trim().isNotEmpty) {
      return selected.currency;
    }
    return controller.currentCurrency;
  }

  DateTime _defaultFirstDueDate(_CreditCardSource card) {
    final transactionDate = controller.selectedDate;
    final profile = card.profile;
    return CreditCardFirstDueDatePolicy.defaultFirstDueDate(
      referenceDate: transactionDate,
      statementDay: profile.statementDay,
      paymentDueDay: profile.paymentDueDay,
      dueDateCalculationMethod: profile.dueDateCalculationMethod,
      dueDaysAfterStatement: profile.dueDaysAfterStatement,
      weekendHolidayPolicy: profile.weekendHolidayPolicy,
    );
  }

  void _selectFinancingCard(_CreditCardSource card) {
    setState(() {
      _financingSourceId = card.account.id;
      _installmentErrorMessage = null;
      _firstDueDateManuallySet = false;
      _firstDueDate = _defaultFirstDueDate(card);
    });
  }

  void _selectFinancingProvider(Account account) {
    setState(() {
      _financingSourceId = account.id;
      _installmentErrorMessage = null;
      _firstDueDateManuallySet = false;
      _firstDueDate = _addMonths(controller.selectedDate, 1);
    });
  }


  Widget _buildFinancingSourceDropdown(
    BuildContext context,
    _PaymentSources sources,
  ) {
    final t = AppLocalizations.of(context)!;
    final shortScreen = _isShortResponsiveScreen(context);
    final compact = MediaQuery.sizeOf(context).width < 430;
    final largeScreen = _isLargeResponsiveScreen(context);

    final selectedId = _effectiveFinancingSourceId;
    _CreditCardSource? selectedCard;
    Account? selectedProvider;

    for (final card in sources.creditCards) {
      if (card.account.id == selectedId) {
        selectedCard = card;
        break;
      }
    }
    if (selectedCard == null) {
      for (final provider in sources.financingProviders) {
        if (provider.id == selectedId) {
          selectedProvider = provider;
          break;
        }
      }
    }

    // Compact only this financing-source trigger; the picker sheet keeps its approved sizing.
    final fieldHeight = shortScreen ? 42.0 : (compact ? 46.0 : (_metricHeight(context, 50.0)));
    final leadingSize = shortScreen ? 24.0 : (_metricSize(context, 28.0));

    Widget leading;
    String title;
    String subtitle;
    if (selectedCard != null) {
      leading = _creditCardSourceLeading(selectedCard);
      title = selectedCard.account.name;
      subtitle =
          'Available ${selectedCard.available.toStringAsFixed(0)} ${selectedCard.account.currency}';
    } else if (selectedProvider != null) {
      leading = _accountSourceLeading(
        selectedProvider,
        Icons.account_balance_outlined,
      );
      title = selectedProvider.provider?.trim().isNotEmpty == true
          ? selectedProvider.provider!
          : selectedProvider.name;
      subtitle = 'Financing Provider';
    } else {
      leading = Icon(
        Icons.account_balance_wallet_outlined,
        color: _neonTeal,
        size: shortScreen ? 18 : (_metricSize(context, 20)),
      );
      title = t.selectInstallmentAccount;
      subtitle = '';
    }

    final field = Container(
      height: fieldHeight,
      decoration: BoxDecoration(
        color: _surfaceNavy,
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [_surfaceNavyLight, _screenNavy, _surfaceNavy],
        ),
        borderRadius: BorderRadius.circular(shortScreen ? 12 : 15),
        border: Border.all(
          color: _neonPurple.withOpacity(.78),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _neonPurple.withOpacity(.18),
            blurRadius: 12,
            spreadRadius: .2,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(shortScreen ? 12 : 15),
          onTap: () => _showFinancingSourcePicker(sources),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: shortScreen ? 6 : 8,
              end: shortScreen ? 6 : 8,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: leadingSize,
                  height: leadingSize,
                  child: Center(child: leading),
                ),
                SizedBox(width: shortScreen ? 6 : 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selectedCard == null && selectedProvider == null
                              ? Colors.white70
                              : Colors.white,
                          fontSize: shortScreen ? 11 : (_metricText(context, 12.5)),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white60,
                            fontSize: shortScreen ? 9 : (_metricText(context, 10)),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: _neonTeal,
                  size: shortScreen ? 18 : (_metricSize(context, 20)),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!largeScreen) return field;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: FractionallySizedBox(
        widthFactor: .78,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: field,
        ),
      ),
    );
  }

  Future<void> _showFinancingSourcePicker(_PaymentSources sources) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _screenNavy,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        final screenHeight = MediaQuery.sizeOf(sheetContext).height;
        final selectedId = _effectiveFinancingSourceId;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: screenHeight * .78),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              children: [
                const _CompactSheetHandle(),
                const Padding(
                  padding: EdgeInsets.only(left: 4, top: 4, bottom: 8),
                  child: Text(
                    'Financing Source',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                ...sources.creditCards.map((card) {
                  return _CompactSourceCard(
                    icon: Icons.credit_card_outlined,
                    leadingWidget: _creditCardSourceLeading(card),
                    color: _neonPurple,
                    title: card.account.name,
                    subtitle:
                        'Available ${card.available.toStringAsFixed(2)} ${card.account.currency}',
                    selected: selectedId == card.account.id,
                    onTap: () {
                      _selectFinancingCard(card);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
                ...sources.financingProviders.map((account) {
                  final providerName = account.provider?.trim().isNotEmpty == true
                      ? account.provider!
                      : account.name;
                  return _CompactSourceCard(
                    icon: Icons.account_balance_outlined,
                    leadingWidget: _accountSourceLeading(
                      account,
                      Icons.account_balance_outlined,
                    ),
                    color: _neonTeal,
                    title: providerName,
                    subtitle: 'Financing Provider',
                    selected: selectedId == account.id,
                    onTap: () {
                      _selectFinancingProvider(account);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
                if (sources.creditCards.isEmpty &&
                    sources.financingProviders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 18),
                    child: Text(
                      'No financing sources available',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white60),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickMember() async {
    await MemberSelector.show(
      context: context,
      members: controller.availableMembers,
      selectedMemberId: controller.selectedMemberId,
      onSelected: (memberId) {
        if (!mounted) return;
        setState(() => controller.selectMember(memberId));
      },
      anchorKey: _memberAnchorKey,
    );
  }

  Future<void> _editNote() async {
    final savedNote = await showDialog<String>(
      context: context,
      builder: (_) => _TransactionNoteDialog(initialNote: controller.note),
    );
    if (savedNote == null || !mounted) return;
    setState(() => controller.setNote(savedNote));
  }

  Future<_PaymentSources> _loadSources() async {
    // Read directly from the canonical Hive Account box. This keeps the
    // payment-method sheet independent from the legacy liquidity-only
    // `availableAccounts` getter used by the old selector.
    final accounts = Hive.box<Account>('accounts').values
        .where(
          (a) =>
              a.bookId == 'default' &&
              !a.isArchived &&
              a.id != 'liability.temp_debt',
        )
        .toList();

    final liquidity = accounts
        .where((a) => a.group == AccountGroup.liquidity)
        .toList();
    final savings = accounts
        .where((a) => a.group == AccountGroup.savings)
        .toList();
    final prepaid = accounts.where((a) => a.type == 'prepaid').toList();
    // Credit cards are identified by their canonical technical type.
    // Do not depend on the liability group here, so old/migrated cards still
    // appear in the Expense payment source list.
    final allCreditCardAccounts = accounts
        .where((a) => a.type == 'creditCard')
        .toList();
    var financingCardAccounts = List<Account>.of(allCreditCardAccounts);
    final financingProviders = widget.installmentOnly &&
            controller.isCreditCardInstallmentOnly
        ? <Account>[]
        : accounts
            .where(
              (a) => a.group == AccountGroup.liabilities && a.type == 'installment',
            )
            .toList();

    // In a credit-card-origin installment flow, only the card that launched
    // this screen is a valid financing source. Never show other cards here.
    final lockedFinancingCardId = controller.lockedCreditCardSourceAccountId;
    if (lockedFinancingCardId != null && lockedFinancingCardId.isNotEmpty) {
      financingCardAccounts = financingCardAccounts
          .where((a) => a.id == lockedFinancingCardId)
          .toList();
    }

    final allocationRepository =
        PlanningEngineBootstrap.createProductionAllocationRepository();
    final projectionService = AvailableBalanceProjectionService(
      allocationRepository: allocationRepository,
    );
    final balanceService = BalanceService(
      availableBalanceProjectionService: projectionService,
    );

    final balances = <String, double>{};
    for (final account in [...liquidity, ...savings, ...prepaid]) {
      balances[account.id] = await balanceService
          .getAvailableBalanceFromPlanning(account.id);
    }

    final profileRepository = HiveCreditCardProfileRepository(
      Hive.box<CreditCardProfile>('credit_card_profiles'),
    );
    final downPaymentCreditCards = <_CreditCardSource>[];
    for (final account in allCreditCardAccounts) {
      final profile = await profileRepository.findByAccountId(account.id);
      if (profile == null) continue;

      final rawBalance = balanceService.getBalance(account.id);
      final outstanding = rawBalance < 0 ? -rawBalance : 0.0;
      final available = (profile.creditLimit.toDouble() - outstanding)
          .clamp(0.0, double.infinity)
          .toDouble();

      downPaymentCreditCards.add(
        _CreditCardSource(
          account: account,
          profile: profile,
          outstanding: outstanding,
          available: available,
        ),
      );
    }
    final financingCardIds = financingCardAccounts.map((a) => a.id).toSet();
    final creditCards = downPaymentCreditCards
        .where((card) => financingCardIds.contains(card.account.id))
        .toList();

    return _PaymentSources(
      liquidity: liquidity,
      savings: savings,
      prepaid: prepaid,
      creditCards: creditCards,
      downPaymentCreditCards: downPaymentCreditCards,
      financingProviders: financingProviders,
      balances: balances,
    );
  }

  void _selectFullAccount(Account account) {
    controller.setExpensePaymentMode(ExpensePaymentMode.fullPayment);
    controller.selectAccount(account.id, account.name);
    Navigator.of(context).pop();
  }

  void _selectCreditCard(_CreditCardSource card) {
    controller.setExpensePaymentMode(ExpensePaymentMode.fullPayment);
    controller.selectAccount(card.account.id, card.account.name);
    Navigator.of(context).pop();
  }

  Future<void> _executeInstallmentPlan() async {
    final amount = _parseAmount();

    debugPrint(
      'INSTALLMENT BUTTON PRESSED: '
      'mode=$_mode amount=$amount '
      'financingSourceId=$_financingSourceId '
      'downPayment=$_downPayment '
      'downPaymentAccountId=$_downPaymentAccountId '
      'months=$_installmentMonths '
      'firstDueDate=$_firstDueDate',
    );

    final effectiveFinancingSourceId = _effectiveFinancingSourceId;
    if (effectiveFinancingSourceId == null) {
      _showInstallmentError(AppLocalizations.of(context)!.pleaseSelectAccount);
      return;
    }

    if (amount <= 0) {
      _showInstallmentError('Enter the purchase amount first.');
      return;
    }

    if (_mode == ExpensePaymentMode.downPaymentInstallment) {
      late final _PaymentSources sourceInventory;
      try {
        sourceInventory = await _future;
      } catch (error) {
        _showInstallmentError('Unable to validate the down-payment source: $error');
        return;
      }

      final validationMessage = _validateDownPayment(
        sourceInventory,
        purchaseAmount: amount,
      );
      if (validationMessage != null) {
        _showInstallmentError(validationMessage);
        return;
      }
    }

    final sourceAccount =
        Hive.box<Account>('accounts').get(effectiveFinancingSourceId);

    if (sourceAccount == null) {
      _showInstallmentError('The selected financing source is unavailable.');
      return;
    }

    if (sourceAccount.type != 'creditCard') {
      _showInstallmentError(
        'Financing-company installment execution is not connected yet. '
        'Credit Card installment execution is supported now.',
      );
      return;
    }

    if (_mode == ExpensePaymentMode.downPaymentInstallment &&
        (_downPaymentAccountId == null || _downPaymentAccountId!.isEmpty)) {
      _showInstallmentError('Select a valid source for the down payment.');
      return;
    }

    final financed = _mode == ExpensePaymentMode.downPaymentInstallment
        ? (amount - _downPayment).clamp(0.0, amount).toDouble()
        : amount;

    debugPrint(
      'INSTALLMENT EXECUTE: '
      'creditCard=${sourceAccount.id} '
      'purchase=$amount '
      'downPayment=${_mode == ExpensePaymentMode.downPaymentInstallment ? _downPayment : 0} '
      'financed=$financed '
      'months=$_installmentMonths',
    );

    setState(() => _savingPlan = true);

    try {
      // Keep the controller's payment mode synchronized with the sheet.
      // This is important for downstream transaction state and reset logic.
      controller.setExpensePaymentMode(_mode);

      final result = await controller.saveCreditCardInstallment(
        creditCardAccountId: effectiveFinancingSourceId,
        installmentCount: _installmentMonths,
        firstDueDate: _firstDueDate,
        downPayment: _mode == ExpensePaymentMode.downPaymentInstallment
            ? _downPayment
            : 0,
        downPaymentAccountId: _mode == ExpensePaymentMode.downPaymentInstallment
            ? _downPaymentAccountId
            : null,
      );

      debugPrint(
        'INSTALLMENT RESULT: '
        'success=${result.success} '
        'action=${result.action} '
        'error=${result.errorMessage}',
      );

      if (!mounted) return;

      if (result.success) {
        // The controller owns the financial write. Only dismiss the sheet
        // after it explicitly reports success.
        Navigator.of(context).pop(true);
        return;
      }

      _showInstallmentError(
        result.errorMessage ?? 'Installment could not be completed.',
      );
    } catch (error, stackTrace) {
      debugPrint('INSTALLMENT EXECUTION ERROR: $error');
      debugPrint('$stackTrace');

      if (!mounted) return;

      _showInstallmentError('Installment could not be saved: $error');
    } finally {
      if (mounted) {
        setState(() => _savingPlan = false);
      }
    }
  }

  void _showInstallmentError(String message) {
    if (!mounted) return;

    // Keep the validation feedback inside the modal sheet so it cannot be
    // hidden behind the bottom sheet by the page's ScaffoldMessenger.
    setState(() => _installmentErrorMessage = message);
  }

  String? _downPaymentAmountError(double purchaseAmount) {
    final t = AppLocalizations.of(context)!;
    if (_downPayment <= 0) return t.enterValidAmount;
    if (purchaseAmount <= 0) return t.enterValidAmount;
    if (_downPayment >= purchaseAmount) {
      return t.downPaymentMustBeLessThanPurchaseAmount;
    }
    return null;
  }

  String? _downPaymentSourceCapacityError(
    _PaymentSources sources, {
    required double purchaseAmount,
  }) {
    final currencyCode = _currencyCode();
    final selectedId = _downPaymentAccountId;
    if (selectedId == null || selectedId.isEmpty) {
      final hasEligibleLiquiditySource = [
        ...sources.liquidity,
        ...sources.savings,
        ...sources.prepaid,
      ].any(
        (account) => account.type != 'creditCard' &&
            account.currency == currencyCode &&
            (sources.balances[account.id] ?? 0) + 0.000001 >= _downPayment,
      );
      final hasEligibleCardSource = sources.downPaymentCreditCards.any((card) {
        if (card.account.currency != currencyCode) return false;
        final requiredCredit = _isSameFinancingCard(card.account.id)
            ? purchaseAmount
            : _downPayment;
        return card.available + 0.000001 >= requiredCredit;
      });
      return hasEligibleLiquiditySource || hasEligibleCardSource
          ? null
          : AppLocalizations.of(context)!.creditCardPaymentInsufficientBalance;
    }

    for (final account in [
      ...sources.liquidity,
      ...sources.savings,
      ...sources.prepaid,
    ]) {
      if (account.id != selectedId) continue;
      if (account.currency != currencyCode ||
          (sources.balances[account.id] ?? 0) + 0.000001 < _downPayment) {
        return AppLocalizations.of(context)!.creditCardPaymentInsufficientBalance;
      }
      return null;
    }

    for (final card in sources.downPaymentCreditCards) {
      if (card.account.id != selectedId) continue;
      if (card.account.currency != currencyCode) {
        return AppLocalizations.of(context)!.creditCardPaymentInsufficientBalance;
      }
      // ADR-077 permits using the financing card itself for the down payment.
      // In that case the selected card must be able to cover the whole purchase,
      // not only the down-payment slice.
      final requiredCredit = _isSameFinancingCard(card.account.id)
          ? purchaseAmount
          : _downPayment;
      if (card.available + 0.000001 < requiredCredit) {
        return AppLocalizations.of(context)!.creditCardPaymentInsufficientBalance;
      }
      return null;
    }

    return AppLocalizations.of(context)!.pleaseSelectAccount;
  }

  String? _validateDownPayment(
    _PaymentSources sources, {
    required double purchaseAmount,
  }) {
    final amountError = _downPaymentAmountError(purchaseAmount);
    if (amountError != null) return amountError;
    if (_downPaymentAccountId == null || _downPaymentAccountId!.isEmpty) {
      return AppLocalizations.of(context)!.pleaseSelectAccount;
    }
    return _downPaymentSourceCapacityError(
      sources,
      purchaseAmount: purchaseAmount,
    );
  }

  DateTime _addMonths(DateTime date, int months) {
    final target = DateTime(date.year, date.month + months, 1);
    final lastDay = DateTime(target.year, target.month + 1, 0).day;
    final day = date.day > lastDay ? lastDay : date.day;
    return DateTime(target.year, target.month, day);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_PaymentSources>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 280,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Unable to load payment sources: ${snapshot.error}',
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }

        final sources = snapshot.data!;
        final canInstallment =
            sources.creditCards.isNotEmpty ||
            sources.financingProviders.isNotEmpty;

        if (!canInstallment && _mode != ExpensePaymentMode.fullPayment) {
          _mode = ExpensePaymentMode.fullPayment;
        }

        if (widget.installmentOnly) {
          if (!canInstallment) {
            return Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 8),
                  child: _ResponsivePaymentSheetHeader(
                    title: AppLocalizations.of(context)!.installmentDetails,
                    subtitle: AppLocalizations.of(context)!.configureInstallmentDetails,
                    compactSubtitle: AppLocalizations.of(context)!.configureFinancing,
                    icon: Icons.bar_chart_rounded,
                    onClose: () => Navigator.pop(context),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        AppLocalizations.of(context)!.noInstallmentSourceAvailable,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          final compact = MediaQuery.sizeOf(context).width < 430;
          final shortScreen = _isShortResponsiveScreen(context);
          return Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  compact ? 12 : (_metricSpacing(context, 16)),
                  shortScreen ? 3 : (compact ? 7 : (_metricSpacing(context, 10))),
                  compact ? 12 : (_metricSpacing(context, 16)),
                  shortScreen ? 2 : (compact ? 5 : (_metricSpacing(context, 8))),
                ),
                child: _ResponsivePaymentSheetHeader(
                  title: AppLocalizations.of(context)!.installmentDetails,
                  subtitle: AppLocalizations.of(context)!.configureInstallmentDetails,
                  compactSubtitle: AppLocalizations.of(context)!.configureFinancing,
                  icon: Icons.bar_chart_rounded,
                  onClose: () => Navigator.pop(context),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsetsDirectional.fromSTEB(
                    compact ? 10 : (_metricSpacing(context, 14)),
                    shortScreen ? 1 : (_metricSpacing(context, 4)),
                    compact ? 10 : (_metricSpacing(context, 14)),
                    shortScreen ? 4 : (_metricSpacing(context, 12)),
                  ),
                  child: _buildInstallment(
                    sources,
                    downPayment: _mode == ExpensePaymentMode.downPaymentInstallment,
                    showDownPaymentToggle: true,
                  ),
                ),
              ),
              _buildInstallmentActionBar(),
            ],
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ResponsivePaymentSheetHeader(
              title: AppLocalizations.of(context)!.paymentMethod,
              subtitle: AppLocalizations.of(context)!.howDoYouWantToPay,
              compactSubtitle: AppLocalizations.of(context)!.chooseHowToPay,
              icon: Icons.account_balance_wallet_outlined,
              onClose: () => Navigator.pop(context),
            ),
            SizedBox(height: MediaQuery.sizeOf(context).width < 430 ? 6 : 10),
            // Full Payment is now a dedicated screen. Installment has its own
            // entry point and sheet, so do not show mode tabs here.
            _buildFullPayment(sources),
          ],
        );
      },
    );
  }

  Widget _buildFullPayment(_PaymentSources sources) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    final sectionGap = compact ? 8.0 : 14.0;
    final cardGap = compact ? 6.0 : 10.0;
    return Column(
      key: const ValueKey('full-payment'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel(
          icon: Icons.payments_outlined,
          title: 'Money You Have',
          subtitle: 'Pay from your existing money',
          color: AppColors.primary,
        ),
        SizedBox(height: cardGap),
        ...sources.liquidity.map(
          (account) => _SourceCard(
            account: account,
            amountLabel:
                '${account.currency} ${(sources.balances[account.id] ?? 0).toStringAsFixed(0)}',
            secondaryLabel:
                'Available ${(sources.balances[account.id] ?? 0).toStringAsFixed(0)}',
            selected: controller.selectedAccountId == account.id,
            accent: _accentForAccount(account),
            onTap: () => _selectFullAccount(account),
          ),
        ),
        if (sources.savings.isNotEmpty) ...[
          SizedBox(height: sectionGap),
          const _SectionLabel(
            icon: Icons.savings_outlined,
            title: 'Savings',
            subtitle: 'Use a savings account when accessible',
            color: AppColors.accountSaving,
          ),
          SizedBox(height: cardGap),
          ...sources.savings.map(
            (account) => _SourceCard(
              account: account,
              amountLabel:
                  '${account.currency} ${(sources.balances[account.id] ?? 0).toStringAsFixed(0)}',
              secondaryLabel:
                  'Available ${(sources.balances[account.id] ?? 0).toStringAsFixed(0)}',
              selected: controller.selectedAccountId == account.id,
              accent: AppColors.accountSaving,
              onTap: () => _selectFullAccount(account),
            ),
          ),
        ],
        if (sources.prepaid.isNotEmpty) ...[
          SizedBox(height: sectionGap),
          const _SectionLabel(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Prepaid Accounts',
            subtitle: 'Only prepaid products with a spendable balance',
            color: AppColors.accountWallet,
          ),
          SizedBox(height: cardGap),
          ...sources.prepaid.map(
            (account) => _SourceCard(
              account: account,
              amountLabel:
                  '${account.currency} ${(sources.balances[account.id] ?? 0).toStringAsFixed(0)}',
              secondaryLabel:
                  'Available ${(sources.balances[account.id] ?? 0).toStringAsFixed(0)}',
              selected: controller.selectedAccountId == account.id,
              accent: AppColors.accountWallet,
              onTap: () => _selectFullAccount(account),
            ),
          ),
        ],
        if (sources.creditCards.isNotEmpty) ...[
          SizedBox(height: sectionGap),
          const _SectionLabel(
            icon: Icons.credit_card_outlined,
            title: 'Credit Cards',
            subtitle: 'Pay with credit — creates a card charge',
            color: Color(0xFFD36BFF),
          ),
          SizedBox(height: cardGap),
          ...sources.creditCards.map(
            (card) => _CreditCardSourceCard(
              source: card,
              selected: controller.selectedAccountId == card.account.id,
              onTap: () => _selectCreditCard(card),
            ),
          ),
        ],
        SizedBox(height: compact ? 8 : 12),
        SheetFooter(
          actions: [
            FilledButton.icon(
              onPressed: () async {
                final navigator = Navigator.of(context);
                navigator.pop();
                await navigator.push(
                  MaterialPageRoute(
                    builder: (_) => const AddAccountScreen(
                      sectionType: SectionType.liquidity,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Account'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInstallment(
    _PaymentSources sources, {
    required bool downPayment,
    bool showDownPaymentToggle = false,
  }) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    final amount = _parseAmount();
    final currencyCode = _currencyCode();
    final financed = downPayment
        ? (amount - _downPayment).clamp(0.0, amount).toDouble()
        : amount;
    final monthly = _installmentMonths <= 0
        ? 0.0
        : financed / _installmentMonths;

    // Keep the complete source inventory for display. Eligibility is evaluated
    // separately so an account is never silently hidden by the picker filter.
    final downPaymentAccountsById = <String, Account>{};
    for (final account in [
      ...sources.liquidity,
      ...sources.savings,
      ...sources.prepaid,
    ]) {
      // A legacy credit-card record may still carry the old liquidity group.
      // Render it only in the credit-card section, where available credit is used.
      if (account.type == 'creditCard') continue;
      downPaymentAccountsById[account.id] = account;
    }
    final allDownPaymentAccounts = downPaymentAccountsById.values.toList();
    final allDownPaymentCards = sources.downPaymentCreditCards;

    bool accountCanFundDownPayment(Account account) =>
        account.currency == currencyCode &&
        (sources.balances[account.id] ?? 0) + 0.000001 >= _downPayment;

    bool cardCanFundDownPayment(_CreditCardSource card) {
      if (card.account.currency != currencyCode) return false;
      final isSameFinancingCard = _isSameFinancingCard(card.account.id);
      final requiredCredit = isSameFinancingCard ? amount : _downPayment;
      return card.available + 0.000001 >= requiredCredit;
    }

    final eligibleDownPaymentAccounts = allDownPaymentAccounts
        .where(accountCanFundDownPayment)
        .toList();
    final eligibleDownPaymentCards = allDownPaymentCards
        .where(cardCanFundDownPayment)
        .toList();

    if (downPayment && _downPaymentAccountId != null) {
      final stillEligible =
          eligibleDownPaymentAccounts.any(
            (a) => a.id == _downPaymentAccountId,
          ) ||
          eligibleDownPaymentCards.any(
            (c) => c.account.id == _downPaymentAccountId,
          );
      if (!stillEligible) _downPaymentAccountId = null;
    }

    if (downPayment && _downPaymentAccountId == null) {
      if (eligibleDownPaymentAccounts.isNotEmpty) {
        _downPaymentAccountId = eligibleDownPaymentAccounts.first.id;
      } else if (eligibleDownPaymentCards.isNotEmpty) {
        _downPaymentAccountId = eligibleDownPaymentCards.first.account.id;
      }
    }

    return Column(
      key: ValueKey(downPayment ? 'down-payment' : 'installment'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPurchaseSummary(context, sources),
        SizedBox(height: shortScreen ? 4 : (compact ? 10 : (_metricSpacing(context, 18)))),
        const _CompactSectionTitle(
          icon: Icons.account_balance_outlined,
          title: 'Financing Source',
          color: Color(0xFFD36BFF),
        ),
        SizedBox(height: shortScreen ? 3 : (compact ? 6 : (_metricSpacing(context, 8)))),
        _buildFinancingSourceDropdown(context, sources),
        SizedBox(height: shortScreen ? 4 : (compact ? 9 : (_metricSpacing(context, 18)))),
        Row(
          children: [
            Icon(
              Icons.layers_outlined,
              color: _neonTeal,
              size: shortScreen ? 16 : (compact ? 19 : (_metricSize(context, 21))),
            ),
            SizedBox(width: shortScreen ? 4 : (compact ? 6 : 8)),
            Text(
              'Installment Plan',
              style: TextStyle(
                color: Colors.white,
                fontSize: shortScreen ? 11.5 : (compact ? 13 : (_metricText(context, 17))),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        SizedBox(height: shortScreen ? 3 : (compact ? 7 : (_metricSpacing(context, 16)))),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(shortScreen ? 5 : (compact ? 10 : (_metricSpacing(context, 16)))),
          decoration: BoxDecoration(
            color: _surfaceNavy,
            borderRadius: BorderRadius.circular(shortScreen ? 12 : 20),
            border: Border.all(color: _neonPurple.withOpacity(.78), width: 1.2),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_surfaceNavyLight, _screenNavy, _surfaceNavy],
            ),
            boxShadow: [
              BoxShadow(color: _neonPurple.withOpacity(.17), blurRadius: 15, spreadRadius: 0.4),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _CompactSectionTitle(
                      icon: Icons.timelapse_outlined,
                      title: compact ? 'First Installment' : 'First Installment Due',
                      color: _neonTeal,
                    ),
                  ),
                  _CompactDateButton(
                    date: _firstDueDate,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                        initialDate: _firstDueDate,
                      );
                      if (picked != null && mounted) {
                        setState(() {
                          _firstDueDate = picked;
                          _firstDueDateManuallySet = true;
                        });
                      }
                    },
                  ),
                ],
              ),
              SizedBox(height: shortScreen ? 3 : (compact ? 7 : (_metricSpacing(context, 16)))),
              Text(
                AppLocalizations.of(context)!.period,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: shortScreen ? 8.5 : (compact ? 10 : (_metricText(context, 12))),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: shortScreen ? 4 : (_metricSpacing(context, 8))),
              Row(
                children: [
                  ..._quickInstallmentPeriods.map((months) {
                    final selected = _installmentMonths == months;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 4),
                        child: InkWell(
                          onTap: () => setState(() => _installmentMonths = months),
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            height: shortScreen ? 32 : (compact ? 33 : (_metricHeight(context, 42))),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? _neonPurpleBright : _screenNavy,
                              gradient: selected
                                  ? const LinearGradient(
                                      colors: [_neonPurpleBright, _neonPurpleDeep],
                                    )
                                  : null,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected ? const Color(0xFFEAC0FF) : Colors.white12,
                              ),
                              boxShadow: selected
                                  ? [BoxShadow(color: _neonPurple.withOpacity(.42), blurRadius: 12, spreadRadius: 0.5)]
                                  : null,
                            ),
                            child: Text(
                              '$months',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: shortScreen ? 9.5 : (compact ? 9.5 : (_metricText(context, 12))),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  Expanded(
                    child: InkWell(
                      onTap: _showInstallmentPlanPicker,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        height: shortScreen ? 32 : (compact ? 34 : (_metricHeight(context, 42))),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _screenNavy,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.more,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: shortScreen ? 9.5 : (compact ? 10 : (_metricText(context, 11))),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (showDownPaymentToggle) ...[
                SizedBox(height: shortScreen ? 5 : (compact ? 12 : (_metricSpacing(context, 16)))),
                const Divider(color: Colors.white24, height: 1),
                SizedBox(height: shortScreen ? 4 : (compact ? 8 : (_metricSpacing(context, 12)))),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.downPayment,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: shortScreen ? 12 : (compact ? 13 : (_metricText(context, 14))),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Semantics(
                      button: true,
                      toggled: downPayment,
                      label: AppLocalizations.of(context)!.downPayment,
                      child: GestureDetector(
                        key: const ValueKey('down-payment-toggle'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() {
                            final enabled = !downPayment;
                            _mode = enabled
                                ? ExpensePaymentMode.downPaymentInstallment
                                : ExpensePaymentMode.installment;
                            _installmentErrorMessage = null;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeOut,
                          width: _metricSize(context, 42),
                          height: _metricHeight(context, 24),
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: downPayment
                                ? _neonTeal.withOpacity(.42)
                                : _surfaceNavy,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: downPayment
                                  ? _neonTeal
                                  : Colors.white38,
                              width: 1,
                            ),
                          ),
                          child: AnimatedAlign(
                            duration: const Duration(milliseconds: 160),
                            curve: Curves.easeOut,
                            alignment: downPayment
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              width: _metricSize(context, 16),
                              height: _metricHeight(context, 16),
                              decoration: BoxDecoration(
                                color: downPayment
                                    ? _neonTeal
                                    : Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: downPayment
                                    ? [
                                        BoxShadow(
                                          color: _neonTeal.withOpacity(.35),
                                          blurRadius: 5,
                                        ),
                                      ]
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (downPayment) ...[
                  SizedBox(height: shortScreen ? 4 : (compact ? 8 : (_metricSpacing(context, 10)))),
                  Row(
                    children: [
                      Expanded(
                        child: _AmountField(
                          label: AppLocalizations.of(context)!.downPayment,
                          value: _downPayment,
                          currency: currencyCode,
                          errorText: _downPaymentAmountError(amount) ??
                              _downPaymentSourceCapacityError(
                                sources,
                                purchaseAmount: amount,
                              ),
                          onChanged: (value) => setState(() {
                            _downPayment = value;
                            _installmentErrorMessage = null;
                          }),
                        ),
                      ),
                      SizedBox(width: compact ? 8 : 10),
                      Expanded(
                        child: _CompactSourcePicker(
                          title: 'Pay From',
                          selectedTitle: _selectedDownPaymentSourceTitle(
                            sources,
                            _downPaymentAccountId,
                          ),
                          onTap: () => _showDownPaymentSourcePicker(
                            sources,
                            allDownPaymentAccounts,
                            allDownPaymentCards,
                            eligibleAccountIds: eligibleDownPaymentAccounts
                                .map((account) => account.id)
                                .toSet(),
                            eligibleCardIds: eligibleDownPaymentCards
                                .map((card) => card.account.id)
                                .toSet(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
              SizedBox(height: shortScreen ? 4 : (compact ? 12 : (_metricSpacing(context, 16)))),
              Row(
                children: [
                  Expanded(
                    child: _ReadOnlyMetric(
                      label: AppLocalizations.of(context)!.amountToFinance,
                      value: '$currencyCode ${financed.toStringAsFixed(2)}',
                    ),
                  ),
                  SizedBox(width: shortScreen ? 6 : (compact ? 8 : 10)),
                  Expanded(
                    child: _ReadOnlyMetric(
                      label: AppLocalizations.of(context)!.monthlyInstallment,
                      value: '$currencyCode ${monthly.toStringAsFixed(2)}',
                    ),
                  ),
                ],
              ),
              if (_installmentErrorMessage != null) ...[
                SizedBox(height: compact ? 10 : (_metricSpacing(context, 12))),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 10 : (_metricSpacing(context, 12)),
                    vertical: compact ? 9 : (_metricSpacing(context, 11)),
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0x22FF5252),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0x88FF6B6B)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Color(0xFFFF7777),
                        size: 17,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          _installmentErrorMessage!,
                          style: TextStyle(
                            color: const Color(0xFFFFB4B4),
                            fontSize: compact ? 11 : (_metricText(context, 12)),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  void _toggleExceptionalWithNotice() {
    final enabling = !controller.isExceptional;
    setState(() => controller.toggleExceptional());

    // The confirmation is intentionally transient and appears only when
    // exceptional mode is enabled. It does not occupy layout space.
    if (!enabling || !mounted) return;

    final t = AppLocalizations.of(context)!;
    final shortScreen = _isShortResponsiveScreen(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                color: Color(0xFFFFD45C),
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  t.exceptionalExpense,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(milliseconds: 1600),
          behavior: SnackBarBehavior.floating,
          width: shortScreen ? 210 : _metricSize(context, 230),
          backgroundColor: const Color(0xFF211A35),
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: const Color(0xFFFFD45C).withOpacity(.55),
              width: 1,
            ),
          ),
        ),
      );
  }

  Widget _buildInstallmentActionBar() {
    final t = AppLocalizations.of(context)!;
    final exceptional = controller.isExceptional;
    final shortScreen = _isShortResponsiveScreen(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          shortScreen ? 6 : _metricSpacing(context, 14),
          shortScreen ? 2 : _metricSpacing(context, 8),
          shortScreen ? 6 : _metricSpacing(context, 14),
          shortScreen ? 3 : _metricSpacing(context, 12),
        ),
        child: SizedBox(
          // Keep the previously approved action-area height and outer spacing.
          // The exceptional star is now an integrated segment inside Add.
          height: shortScreen ? 44 : _metricHeight(context, 58),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: shortScreen ? 116 : _metricSize(context, 146),
                height: shortScreen ? 30 : _metricHeight(context, 38),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF7C20D8),
                      Color(0xFFB12BEB),
                      Color(0xFF7624C7),
                    ],
                  ),
                  border: Border.all(
                    color: const Color(0xFFE9B6FF),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFB12BEB).withOpacity(.35),
                      blurRadius: 14,
                      spreadRadius: .5,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Tooltip(
                      message: t.exceptional,
                      child: InkWell(
                        onTap: _toggleExceptionalWithNotice,
                        borderRadius: BorderRadius.circular(22),
                        child: SizedBox(
                          width: shortScreen ? 30 : _metricSize(context, 38),
                          height: shortScreen ? 30 : _metricHeight(context, 38),
                          child: Icon(
                            Icons.star_rounded,
                            size: shortScreen ? 17 : _metricSize(context, 20),
                            color: exceptional
                                ? const Color(0xFFFFC107)
                                : Colors.white70,
                          ),
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: shortScreen ? 18 : _metricHeight(context, 22),
                      color: Colors.white.withOpacity(.42),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _savingPlan ? null : _executeInstallmentPlan,
                        icon: Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: shortScreen ? 16 : _metricSize(context, 19),
                        ),
                        label: Text(
                          t.add,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: shortScreen ? 12 : _metricText(context, 14),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.symmetric(
                            horizontal: shortScreen ? 4 : _metricSpacing(context, 8),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPurchaseSummary(BuildContext context, _PaymentSources sources) {
    final t = AppLocalizations.of(context)!;
    final amount = _parseAmount();
    final currencyCode = _currencyCode();
    final categoryName = _categoryDisplayName(t);
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(shortScreen ? 4 : (compact ? 10 : (_metricSpacing(context, 14)))),
      decoration: BoxDecoration(
        color: _surfaceNavy,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_surfaceNavyLight, _screenNavy, _surfaceNavy],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _neonPurple.withOpacity(.82), width: 1.2),
        boxShadow: [
          BoxShadow(color: _neonPurple.withOpacity(.20), blurRadius: 16, spreadRadius: 0.5),
          BoxShadow(color: _neonPurpleBright.withOpacity(.10), blurRadius: 4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                color: const Color(0xFFD36BFF),
                size: shortScreen ? 15 : (compact ? 22 : (_metricSize(context, 25))),
              ),
              SizedBox(width: shortScreen ? 5 : (_metricSpacing(context, 10))),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.amount,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: shortScreen ? 8.5 : (_metricText(context, 11)),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        '$currencyCode ${amount.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: shortScreen ? 18 : (compact ? 22 : (_metricText(context, 24))),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: t.note,
                onPressed: _editNote,
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                constraints: BoxConstraints(
                  minWidth: shortScreen ? 36 : (_metricSize(context, 48)),
                  minHeight: shortScreen ? 36 : (_metricHeight(context, 48)),
                ),
                icon: Icon(
                  Icons.note_alt_outlined,
                  color: Colors.white70,
                  size: shortScreen ? 16 : (_metricSize(context, 20)),
                ),
              ),
            ],
          ),
          SizedBox(height: shortScreen ? 2 : (compact ? 8 : (_metricSpacing(context, 14)))),
          Row(
            children: [
              Expanded(
                child: _ReadOnlyContextItem(
                  leading: _selectedCategoryIcon(),
                  label: t.category,
                  value: categoryName,
                ),
              ),
              const _ActionBarDivider(),
              Expanded(
                child: _ReadOnlyContextItem(
                  key: _memberAnchorKey,
                  leading: _selectedMemberIcon(),
                  label: t.members,
                  value: _selectedMemberDisplayName(),
                  onTap: controller.availableMembers.length > 1 ? _pickMember : null,
                ),
              ),
              const _ActionBarDivider(),
              Expanded(
                child: _ReadOnlyContextItem(
                  icon: Icons.calendar_today_outlined,
                  label: t.date,
                  value: controller.transactionDateLabel,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  CategoryConfig? _selectedCategoryConfig() {
    final selectedId = controller.selectedCategoryId;
    if (selectedId.isEmpty) return null;
    for (final category in getCategories(CategoryType.expense)) {
      if (category.id == selectedId) return category;
      if (category.subCategories?.any((item) => item.id == selectedId) == true) {
        return category;
      }
    }
    return null;
  }

  Widget _selectedCategoryIcon() {
    final category = _selectedCategoryConfig();
    final selectedCategoryId = controller.selectedCategoryId.trim();
    final shortScreen = _isShortResponsiveScreen(context);
    final compact = MediaQuery.sizeOf(context).width < 430;
    final size = shortScreen ? 12.0 : (compact ? 14.0 : (_metricSize(context, 17.0)));
    if (selectedCategoryId.isEmpty) {
      return Icon(Icons.category_outlined, color: _neonTeal, size: size);
    }

    // Match the same category-id -> SVG convention used by transaction cards,
    // including sub-category ids (e.g. tomato, potato, vegetables).
    final selectedIconPath = getCategoryIcon(selectedCategoryId);
    return SvgPicture.asset(
      selectedIconPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      // Preserve the SVG's original category palette; do not apply a global tint.
      errorBuilder: (_, _, _) {
        final fallbackPath = category?.icon;
        if (fallbackPath == null || fallbackPath.isEmpty || fallbackPath == selectedIconPath) {
          return Icon(Icons.category_outlined, color: _neonTeal, size: size);
        }
        return SvgPicture.asset(
          fallbackPath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          // Keep the fallback category asset's own colors as well.
          errorBuilder: (_, _, _) => Icon(Icons.category_outlined, color: _neonTeal, size: size),
        );
      },
    );
  }

  MemberModel? _selectedMember() {
    for (final member in controller.availableMembers) {
      if (member.id == controller.selectedMemberId) return member;
    }
    return null;
  }

  Widget _selectedMemberIcon() {
    final shortScreen = _isShortResponsiveScreen(context);
    final compact = MediaQuery.sizeOf(context).width < 430;
    final size = shortScreen ? 12.0 : (compact ? 14.0 : (_metricSize(context, 17.0)));
    final member = _selectedMember();
    if (member == null) {
      return Icon(Icons.person_outline_rounded, color: _neonTeal, size: size);
    }
    final radius = size / 2;
    Widget avatarContent;
    if (member.photoUrl != null && File(member.photoUrl!).existsSync()) {
      avatarContent = Image.file(File(member.photoUrl!), fit: BoxFit.cover);
    } else if (member.avatarAsset != null) {
      avatarContent = SvgPicture.asset(member.avatarAsset!, fit: BoxFit.cover);
    } else {
      avatarContent = Center(
        child: Text(
          member.name.isEmpty ? '?' : member.name[0].toUpperCase(),
          style: TextStyle(
            color: Colors.white,
            fontSize: radius,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }
    return CircleAvatar(
      radius: radius,
      backgroundColor: _surfaceNavyLight,
      child: ClipOval(
        child: SizedBox(
          width: size,
          height: size,
          child: avatarContent,
        ),
      ),
    );
  }

  String _selectedMemberDisplayName() {
    for (final member in controller.availableMembers) {
      if (member.id == controller.selectedMemberId) {
        return member.name;
      }
    }
    return 'Me';
  }

  String _categoryDisplayName(AppLocalizations t) {
    final id = controller.selectedCategoryId;
    if (id.isEmpty) return 'Not selected';
    for (final category in getCategories(CategoryType.expense)) {
      if (category.id == id) return category.resolveTitle(t);
      final sub = category.subCategories;
      if (sub != null) {
        for (final item in sub) {
          if (item.id == id) return item.title(t);
        }
      }
    }
    return id;
  }

  String _selectedDownPaymentSourceTitle(_PaymentSources sources, String? id) {
    if (id == null || id.isEmpty) return 'Select source';
    for (final account in [
      ...sources.liquidity,
      ...sources.savings,
      ...sources.prepaid,
    ]) {
      if (account.id == id) return account.name;
    }
    for (final card in sources.downPaymentCreditCards) {
      if (card.account.id == id) return card.account.name;
    }
    return 'Select source';
  }

  static const List<int> _quickInstallmentPeriods = [3, 6, 9, 12, 18, 24];
  static const List<int> _commonInstallmentPeriods = [
    3,
    6,
    9,
    12,
    18,
    24,
    36,
    48,
    60,
  ];
  static const int _maxCustomInstallmentMonths = 60;

  Future<void> _showInstallmentPlanPicker() async {
    final chosenMonths = await showDialog<int>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final screen = MediaQuery.sizeOf(dialogContext);
        return Dialog(
          backgroundColor: _screenNavy,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: _neonPurple.withOpacity(.72)),
          ),
          child: SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 430,
                maxHeight: screen.height * .72,
              ),
              child: _InstallmentPlanPickerSheet(
                initialMonths: _installmentMonths,
                periods: _commonInstallmentPeriods,
                maxMonths: _maxCustomInstallmentMonths,
              ),
            ),
          ),
        );
      },
    );
    if (chosenMonths != null && mounted) {
      setState(() => _installmentMonths = chosenMonths);
    }
  }

  Future<void> _showDownPaymentSourcePicker(
    _PaymentSources sources,
    List<Account> accounts,
    List<_CreditCardSource> cards, {
    required Set<String> eligibleAccountIds,
    required Set<String> eligibleCardIds,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _screenNavy,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        final screenHeight = MediaQuery.sizeOf(sheetContext).height;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: screenHeight * .78),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              children: [
                const _CompactSheetHandle(),
                const Padding(
                  padding: EdgeInsets.only(left: 4, top: 4, bottom: 8),
                  child: Text(
                    'Pay Down Payment From',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                ...accounts.map((account) {
                  final canSelect = eligibleAccountIds.contains(account.id);
                  final available = sources.balances[account.id] ?? 0;
                  final status =
                      'Available ${available.toStringAsFixed(2)} ${account.currency}';
                  return _CompactSourceCard(
                    icon: _iconForAccount(account),
                    leadingWidget: _accountSourceLeading(account, _iconForAccount(account)),
                    color: _accentForAccount(account),
                    title: account.name,
                    subtitle: status,
                    selected: _downPaymentAccountId == account.id,
                    enabled: canSelect,
                    onTap: canSelect
                        ? () {
                            setState(() => _downPaymentAccountId = account.id);
                            Navigator.pop(sheetContext);
                          }
                        : null,
                  );
                }),
                ...cards.map((card) {
                  final canSelect = eligibleCardIds.contains(card.account.id);
                  final status =
                      'Available ${card.available.toStringAsFixed(2)} '
                      '${card.account.currency}';
                  return _CompactSourceCard(
                    icon: Icons.credit_card_outlined,
                    leadingWidget: _creditCardSourceLeading(card),
                    color: _neonPurple,
                    title: card.account.name,
                    subtitle: status,
                    selected: _downPaymentAccountId == card.account.id,
                    enabled: canSelect,
                    onTap: canSelect
                        ? () {
                            setState(() => _downPaymentAccountId = card.account.id);
                            Navigator.pop(sheetContext);
                          }
                        : null,
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _accountSourceLeading(Account account, IconData fallbackIcon) {
    final asset = account.icon?.trim();
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    final size = shortScreen ? 25.0 : (compact ? 28.0 : (_metricSize(context, 32.0)));
    if (asset == null || asset.isEmpty) {
      return Icon(fallbackIcon, color: _accentForAccount(account), size: shortScreen ? 13 : (compact ? 15 : (_metricSize(context, 17))));
    }
    return SvgPicture.asset(
      asset,
      width: size - 8,
      height: size - 8,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(
        fallbackIcon,
        color: _accentForAccount(account),
        size: shortScreen ? 13 : (compact ? 15 : (_metricSize(context, 17))),
      ),
    );
  }

  Widget _creditCardSourceLeading(_CreditCardSource source) {
    final linkedBankId = source.profile.linkedBankAccountId;
    Account? linkedBankAccount;
    if (linkedBankId != null && linkedBankId.isNotEmpty) {
      linkedBankAccount = Hive.box<Account>('accounts').get(linkedBankId);
    }
    final customIcon = source.account.icon?.trim().isNotEmpty == true
        ? source.account.icon!.trim()
        : linkedBankAccount?.icon?.trim();

    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    final size = shortScreen ? 25.0 : (compact ? 28.0 : (_metricSize(context, 32.0)));

    Widget cardArtwork() => SizedBox(
          width: size,
          height: size,
          child: Center(
            child: SizedBox(
              width: size - 3,
              height: (size - 3) * 0.64,
              child: CreditCardVisual(
                visual: source.profile.cardVisual,
                width: size - 3,
                height: (size - 3) * 0.64,
                fit: BoxFit.cover,
              ),
            ),
          ),
        );

    if (customIcon == null || customIcon.isEmpty) return cardArtwork();

    return SvgPicture.asset(
      customIcon,
      width: size - 7,
      height: size - 7,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => cardArtwork(),
    );
  }

  IconData _iconForAccount(Account account) {
    if (account.group == AccountGroup.savings) return Icons.savings_outlined;
    switch (account.type) {
      case 'cash':
        return Icons.payments_outlined;
      case 'bank':
        return Icons.account_balance_outlined;
      case 'debitCard':
        return Icons.credit_card_outlined;
      case 'wallet':
        return Icons.account_balance_wallet_outlined;
      case 'prepaid':
        return Icons.wallet_outlined;
      default:
        return Icons.account_balance_wallet_outlined;
    }
  }

  Color _accentForAccount(Account account) {
    if (account.group == AccountGroup.savings) return AppColors.accountSaving;
    switch (account.type) {
      case 'cash':
        return AppColors.accountCash;
      case 'wallet':
      case 'prepaid':
        return AppColors.accountWallet;
      case 'bank':
      case 'debitCard':
        return AppColors.accountBank;
      default:
        return _neonTeal;
    }
  }
}

class _CompactSheetHandle extends StatelessWidget {
  const _CompactSheetHandle();
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 38,
      height: 4,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius: BorderRadius.circular(99),
      ),
    ),
  );
}

class _ActionBarDivider extends StatelessWidget {
  const _ActionBarDivider();

  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 30,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    color: Colors.white.withOpacity(.65),
  );
}

class _ReadOnlyContextItem extends StatelessWidget {
  const _ReadOnlyContextItem({
    super.key,
    this.icon,
    this.leading,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData? icon;
  final Widget? leading;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    final iconSize = shortScreen ? 12.0 : (compact ? 14.0 : (_metricSize(context, 17.0)));
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white54,
              fontSize: shortScreen ? 7.5 : (compact ? 8 : (_metricText(context, 9))),
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: shortScreen ? 1 : 2),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: iconSize,
                height: iconSize,
                child: leading ??
                    Icon(icon ?? Icons.info_outline, color: _neonTeal, size: iconSize),
              ),
              SizedBox(width: shortScreen ? 3 : 5),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: shortScreen ? 8.5 : (compact ? 9 : (_metricText(context, 10.5))),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: content,
    );
  }
}

class _CompactSectionTitle extends StatelessWidget {
  const _CompactSectionTitle({
    required this.icon,
    required this.title,
    required this.color,
  });
  final IconData icon;
  final String title;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final shortScreen = _isShortResponsiveScreen(context);
    return Row(
      children: [
        Icon(icon, color: color, size: shortScreen ? 16 : (_metricSize(context, 18))),
        SizedBox(width: shortScreen ? 5 : (_metricSpacing(context, 7))),
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: _metricText(context, 13),
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _CompactSourceCard extends StatelessWidget {
  const _CompactSourceCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.enabled = true,
    this.leadingWidget,
  });
  final IconData icon;
  final Widget? leadingWidget;
  final Color color;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    return Padding(
      padding: EdgeInsets.only(bottom: shortScreen ? 1 : (compact ? 3 : 5)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(compact ? 10 : 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: shortScreen ? 42 : (compact ? 46 : (_metricHeight(context, 54))),
          padding: EdgeInsets.symmetric(horizontal: shortScreen ? 7 : (compact ? 8 : (_metricSpacing(context, 10)))),
          decoration: BoxDecoration(
            color: selected
                ? _neonPurpleBright
                : _surfaceNavy.withOpacity(enabled ? 1 : .55),
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_neonPurpleBright, _neonPurpleDeep],
                  )
                : const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_surfaceNavyLight, _screenNavy],
                  ),
            borderRadius: BorderRadius.circular(compact ? 10 : 12),
            border: Border.all(
              color: selected ? const Color(0xFFEBC6FF) : Colors.white12,
              width: selected ? 1.4 : 1,
            ),
            boxShadow: selected
                ? [BoxShadow(color: _neonPurple.withOpacity(.38), blurRadius: 13, spreadRadius: 0.5)]
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: shortScreen ? 25 : (compact ? 28 : (_metricSize(context, 32))),
                height: shortScreen ? 25 : (compact ? 28 : (_metricHeight(context, 32))),
                decoration: BoxDecoration(
                  color: selected ? Colors.white.withOpacity(.16) : color.withOpacity(.15),
                  shape: leadingWidget == null ? BoxShape.circle : BoxShape.rectangle,
                  borderRadius: leadingWidget == null ? null : BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: leadingWidget ?? Icon(icon, color: color, size: shortScreen ? 13 : (compact ? 15 : (_metricSize(context, 17)))),
              ),
              SizedBox(width: shortScreen ? 5 : (compact ? 7 : 9)),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: enabled ? Colors.white : Colors.white54,
                        fontSize: shortScreen ? 12 : (compact ? 12 : (_metricText(context, 12.5))),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: enabled ? Colors.white54 : Colors.white30,
                        fontSize: shortScreen ? 8.8 : (compact ? 8.8 : (_metricText(context, 9.5))),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : (enabled
                        ? Icons.chevron_right_rounded
                        : Icons.block_rounded),
                color: selected ? Colors.white : (enabled ? Colors.white30 : Colors.white24),
                size: compact ? 17 : (_metricSize(context, 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactDateButton extends StatelessWidget {
  const _CompactDateButton({required this.date, required this.onTap});
  final DateTime date;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: shortScreen ? 27 : (compact ? 29 : (_metricHeight(context, 32))),
        padding: EdgeInsets.symmetric(horizontal: shortScreen ? 5 : (compact ? 7 : (_metricSpacing(context, 9)))),
        decoration: BoxDecoration(
          color: _surfaceNavy,
          gradient: const LinearGradient(
            colors: [_surfaceNavyLight, _screenNavy],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _neonPurple.withOpacity(.26)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_outlined,
              color: _neonTeal,
              size: shortScreen ? 11 : (compact ? 13 : (_metricSize(context, 15))),
            ),
            const SizedBox(width: 4),
            Text(
              '${date.day}/${date.month}/${date.year}',
              style: TextStyle(
                color: Colors.white70,
                fontSize: shortScreen ? 9.5 : (compact ? 9.5 : (_metricText(context, 10.5))),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactSourcePicker extends StatelessWidget {
  const _CompactSourcePicker({
    required this.title,
    required this.selectedTitle,
    required this.onTap,
  });
  final String title;
  final String selectedTitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: shortScreen ? 48 : (compact ? 52 : (_metricHeight(context, 62))),
        padding: EdgeInsets.symmetric(horizontal: shortScreen ? 6 : (compact ? 7 : (_metricSpacing(context, 10)))),
        decoration: BoxDecoration(
          color: _surfaceNavy,
          gradient: const LinearGradient(
            colors: [_surfaceNavyLight, _screenNavy],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _neonPurple.withOpacity(.28)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.payments_outlined,
              color: _neonTeal,
              size: shortScreen ? 12 : (compact ? 14 : (_metricSize(context, 17))),
            ),
            SizedBox(width: shortScreen ? 4 : (compact ? 5 : 7)),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: compact ? 8.5 : (_metricText(context, 9.5)),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    selectedTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 10 : (_metricText(context, 11)),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.expand_more,
              color: Colors.white38,
              size: compact ? 16 : (_metricSize(context, 18)),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentSources {
  const _PaymentSources({
    required this.liquidity,
    required this.savings,
    required this.prepaid,
    required this.creditCards,
    required this.downPaymentCreditCards,
    required this.financingProviders,
    required this.balances,
  });

  final List<Account> liquidity;
  final List<Account> savings;
  final List<Account> prepaid;
  final List<_CreditCardSource> creditCards;
  final List<_CreditCardSource> downPaymentCreditCards;
  final List<Account> financingProviders;
  final Map<String, double> balances;
}

class _CreditCardSource {
  const _CreditCardSource({
    required this.account,
    required this.profile,
    required this.outstanding,
    required this.available,
  });

  final Account account;
  final CreditCardProfile profile;
  final double outstanding;
  final double available;
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({
    required this.selected,
    required this.showInstallment,
    required this.onChanged,
  });

  final ExpensePaymentMode selected;
  final bool showInstallment;
  final ValueChanged<ExpensePaymentMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final modes = [
      ExpensePaymentMode.fullPayment,
      if (showInstallment) ExpensePaymentMode.installment,
      if (showInstallment) ExpensePaymentMode.downPaymentInstallment,
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surfaceNavy,
        gradient: const LinearGradient(
          colors: [_surfaceNavyLight, _screenNavy],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _neonPurple.withOpacity(.24)),
      ),
      child: Row(
        children: modes.map((mode) {
          final isSelected = selected == mode;
          final label = switch (mode) {
            ExpensePaymentMode.fullPayment => AppLocalizations.of(context)!.fullPayment,
            ExpensePaymentMode.installment => AppLocalizations.of(context)!.installment,
            ExpensePaymentMode.downPaymentInstallment =>
              'Down Payment + Installment',
          };

          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(mode),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? _neonPurpleBright : Colors.transparent,
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [_neonPurpleBright, _neonPurpleDeep],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isSelected
                      ? [BoxShadow(color: _neonPurple.withOpacity(.36), blurRadius: 12)]
                      : null,
                ),
                child: Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white60,
                    fontSize: 11,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: compact ? 18 : 21),
        SizedBox(width: compact ? 7 : 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 13 : 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: compact ? 10 : 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.account,
    required this.amountLabel,
    required this.secondaryLabel,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final Account account;
  final String amountLabel;
  final String secondaryLabel;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _ChoiceCard(
      icon: _iconFor(account.type),
      color: accent,
      title: account.name,
      subtitle: '${_labelFor(account.type)} • $secondaryLabel',
      trailing: amountLabel,
      selected: selected,
      onTap: onTap,
    );
  }

  static IconData _iconFor(String type) {
    switch (type) {
      case 'cash':
        return Icons.payments_outlined;
      case 'bank':
        return Icons.account_balance_outlined;
      case 'debitCard':
        return Icons.credit_card_outlined;
      case 'wallet':
        return Icons.account_balance_wallet_outlined;
      default:
        return Icons.account_balance_wallet_outlined;
    }
  }

  static String _labelFor(String type) {
    switch (type) {
      case 'cash':
        return 'Cash';
      case 'bank':
        return 'Bank';
      case 'debitCard':
        return 'Debit Card';
      case 'wallet':
        return 'Wallet';
      default:
        return 'Account';
    }
  }
}

class _CreditCardSourceCard extends StatelessWidget {
  const _CreditCardSourceCard({
    required this.source,
    required this.selected,
    required this.onTap,
  });

  final _CreditCardSource source;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFD36BFF);
    return _ChoiceCard(
      icon: Icons.credit_card_outlined,
      color: accent,
      title: source.account.name,
      subtitle:
          'Credit Card • Available ${source.available.toStringAsFixed(0)} ${source.account.currency}',
      trailing: 'Limit ${source.profile.creditLimit.toString()}',
      selected: selected,
      onTap: onTap,
      bottom: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 5,
                value: source.profile.creditLimit.isZero
                    ? 0
                    : (source.outstanding /
                              source.profile.creditLimit.toDouble())
                          .clamp(0.0, 1.0),
                backgroundColor: Colors.white10,
                valueColor: const AlwaysStoppedAnimation(accent),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            source.profile.creditLimit.isZero
                ? '0% used'
                : '${(source.outstanding / source.profile.creditLimit.toDouble() * 100).clamp(0, 100).toStringAsFixed(0)}% used',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.trailing,
    this.bottom,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final String? trailing;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 4 : 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(compact ? 12 : 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.all(compact ? 6 : 8),
          decoration: BoxDecoration(
            color: selected ? _neonPurpleBright : _surfaceNavy,
            gradient: selected
                ? const LinearGradient(
                    colors: [_neonPurpleBright, _neonPurpleDeep],
                  )
                : const LinearGradient(
                    colors: [_surfaceNavyLight, _screenNavy],
                  ),
            borderRadius: BorderRadius.circular(compact ? 12 : 18),
            border: Border.all(
              color: selected ? const Color(0xFFEBC6FF) : Colors.white.withOpacity(.08),
              width: selected ? 1.5 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: _neonPurple.withOpacity(.34),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: compact ? 30 : 36,
                    height: compact ? 30 : 36,
                    decoration: BoxDecoration(
                      color: color.withOpacity(.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: compact ? 16 : 19),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: compact ? 2 : 3),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: compact ? 8.8 : 9.5,
                            height: 1.05,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      trailing!,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.chevron_right_rounded,
                    color: selected ? color : Colors.white38,
                    size: 21,
                  ),
                ],
              ),
              if (bottom != null && !compact) ...[
                const SizedBox(height: 8),
                bottom!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReadOnlyMetric extends StatelessWidget {
  const _ReadOnlyMetric({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: shortScreen ? 7 : (compact ? 8 : (_metricSpacing(context, 12))),
        vertical: shortScreen ? 4 : (compact ? 7 : (_metricSpacing(context, 10))),
      ),
      decoration: BoxDecoration(
        color: _surfaceNavy,
        gradient: const LinearGradient(
          colors: [_surfaceNavyLight, _screenNavy],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _neonPurple.withOpacity(.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white54,
              fontSize: shortScreen ? 9 : (compact ? 9.5 : (_metricText(context, 11))),
            ),
          ),
          SizedBox(height: shortScreen ? 1 : (compact ? 2 : (_metricSpacing(context, 4)))),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: Colors.white,
                fontSize: shortScreen ? 12 : (compact ? 13 : (_metricText(context, 16))),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountField extends StatefulWidget {
  const _AmountField({
    required this.label,
    required this.value,
    required this.currency,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final double value;
  final String currency;
  final ValueChanged<double> onChanged;
  final String? errorText;

  @override
  State<_AmountField> createState() => _AmountFieldState();
}

class _AmountFieldState extends State<_AmountField> {
  late final TextEditingController _controller;

  String _formatInitialAmount(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }
    return value
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.value > 0 ? _formatInitialAmount(widget.value) : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: shortScreen ? 6 : (compact ? 8 : (_metricSpacing(context, 12))),
        vertical: shortScreen ? 4 : (compact ? 5 : (_metricSpacing(context, 8))),
      ),
      decoration: BoxDecoration(
        color: _surfaceNavy,
        gradient: const LinearGradient(
          colors: [_surfaceNavyLight, _screenNavy],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _neonPurple.withOpacity(.30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              TextInputFormatter.withFunction((oldValue, newValue) {
                final valid = RegExp(r'^\d*\.?\d{0,2}$').hasMatch(newValue.text);
                return valid ? newValue : oldValue;
              }),
            ],
            onChanged: (value) => widget.onChanged(double.tryParse(value) ?? 0),
            style: TextStyle(
              color: Colors.white,
              fontSize: shortScreen ? 15 : (compact ? 16 : (_metricText(context, 18))),
              fontWeight: FontWeight.w800,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              labelText: widget.label,
              labelStyle: TextStyle(
                color: Colors.white54,
                fontSize: shortScreen ? 9 : (compact ? 9.5 : (_metricText(context, 12))),
              ),
              suffixText: widget.currency,
              suffixStyle: TextStyle(
                color: Colors.white70,
                fontSize: shortScreen ? 10.5 : (compact ? 11 : (_metricText(context, 14))),
                fontWeight: FontWeight.w700,
              ),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          if (widget.errorText != null) ...[
            const SizedBox(height: 3),
            Text(
              widget.errorText!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: const Color(0xFFFF8585),
                fontSize: shortScreen ? 8 : (_metricText(context, 9)),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ResponsivePaymentSheetHeader extends StatelessWidget {
  const _ResponsivePaymentSheetHeader({
    required this.title,
    required this.subtitle,
    required this.compactSubtitle,
    required this.icon,
    required this.onClose,
  });
  final String title;
  final String subtitle;
  final String compactSubtitle;
  final IconData icon;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    final shortScreen = _isShortResponsiveScreen(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.white70, size: shortScreen ? 18 : (compact ? 20 : (_metricSize(context, 24)))),
        SizedBox(width: compact ? 7 : 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: shortScreen ? 14.5 : (compact ? 16 : (_metricText(context, 19))),
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                compact ? compactSubtitle : subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: shortScreen ? 9 : (compact ? 10.5 : (_metricText(context, 12))),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: shortScreen ? 27 : (compact ? 30 : (_metricSize(context, 36))),
          height: shortScreen ? 27 : (compact ? 30 : (_metricHeight(context, 36))),
          child: IconButton(
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            tooltip: 'Close',
            onPressed: onClose,
            icon: Icon(
              Icons.close_rounded,
              color: Colors.white60,
              size: shortScreen ? 17 : (compact ? 19 : (_metricSize(context, 22))),
            ),
          ),
        ),
      ],
    );
  }
}

class _TransactionNoteDialog extends StatefulWidget {
  const _TransactionNoteDialog({required this.initialNote});
  final String initialNote;

  @override
  State<_TransactionNoteDialog> createState() => _TransactionNoteDialogState();
}

class _TransactionNoteDialogState extends State<_TransactionNoteDialog> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surfaceNavy,
      title: Text(
        AppLocalizations.of(context)!.transactionNote,
        style: const TextStyle(color: Colors.white),
      ),
      content: TextField(
        controller: _noteController,
        autofocus: true,
        maxLines: 3,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: AppLocalizations.of(context)!.addNoteHint,
          hintStyle: const TextStyle(color: Colors.white38),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_noteController.text.trim()),
          child: Text(AppLocalizations.of(context)!.save),
        ),
      ],
    );
  }
}

class _InstallmentPlanPickerSheet extends StatefulWidget {
  const _InstallmentPlanPickerSheet({
    required this.initialMonths,
    required this.periods,
    required this.maxMonths,
  });

  final int initialMonths;
  final List<int> periods;
  final int maxMonths;

  @override
  State<_InstallmentPlanPickerSheet> createState() =>
      _InstallmentPlanPickerSheetState();
}

class _InstallmentPlanPickerSheetState
    extends State<_InstallmentPlanPickerSheet> {
  late final TextEditingController _monthsController;
  late int _draftMonths;
  String? _validationMessage;

  @override
  void initState() {
    super.initState();
    _draftMonths = widget.initialMonths;
    _monthsController = TextEditingController(
      text: widget.periods.contains(widget.initialMonths)
          ? ''
          : widget.initialMonths.toString(),
    );
  }

  @override
  void dispose() {
    _monthsController.dispose();
    super.dispose();
  }

  void _apply() {
    final raw = _monthsController.text.trim();
    final parsed = raw.isEmpty ? _draftMonths : int.tryParse(raw);
    if (parsed == null || parsed < 1 || parsed > widget.maxMonths) {
      setState(() {
        _validationMessage =
            'Enter a whole number from 1 to ${widget.maxMonths}.';
      });
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 430;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 16,
        compact ? 8 : 10,
        compact ? 12 : 16,
        compact ? 12 : 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CompactSheetHandle(),
          Row(
            children: [
              Icon(
                Icons.timelapse_outlined,
                color: _neonTeal,
                size: compact ? 19 : 21,
              ),
              SizedBox(width: compact ? 7 : 9),
              Expanded(
                child: Text(
                  'Select Installment Plan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 15 : 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: Colors.white60),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
              ),
            ],
          ),
          SizedBox(height: compact ? 2 : 4),
          Text(
            compact
                ? 'Choose or enter months.'
                : 'Choose a preset or enter a custom number of months.',
            style: TextStyle(
              color: Colors.white60,
              fontSize: compact ? 10.5 : 12,
            ),
          ),
          SizedBox(height: compact ? 9 : 14),
          Wrap(
            spacing: compact ? 5 : 8,
            runSpacing: compact ? 5 : 8,
            children: widget.periods.map((months) {
              final selected =
                  _monthsController.text.trim().isEmpty &&
                  _draftMonths == months;
              return ChoiceChip(
                label: Text('$months mo'),
                selected: selected,
                onSelected: (_) {
                  setState(() {
                    _draftMonths = months;
                    _validationMessage = null;
                    _monthsController.clear();
                  });
                },
                selectedColor: _neonPurpleDeep,
                backgroundColor: _surfaceNavy,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.white70,
                  fontSize: compact ? 10.5 : 12,
                  fontWeight: FontWeight.w800,
                ),
                side: BorderSide(
                  color: selected ? _neonPurple : Colors.white12,
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              );
            }).toList(),
          ),
          SizedBox(height: compact ? 10 : 16),
          Text(
            'Custom Number of Months',
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 12 : 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: compact ? 5 : 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _monthsController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(2),
                  ],
                  onChanged: (_) => setState(() => _validationMessage = null),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 13 : 15,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Enter months (1–${widget.maxMonths})',
                    hintStyle: TextStyle(
                      color: Colors.white38,
                      fontSize: compact ? 10.5 : 13,
                    ),
                    suffixText: 'months',
                    filled: true,
                    fillColor: _surfaceNavy,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: compact ? 9 : 12,
                      vertical: compact ? 10 : 13,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(color: Colors.white12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: const BorderSide(color: _neonPurple),
                    ),
                  ),
                ),
              ),
              SizedBox(width: compact ? 6 : 8),
              SizedBox(
                height: compact ? 42 : 46,
                child: FilledButton(
                  onPressed: _apply,
                  style: FilledButton.styleFrom(
                    backgroundColor: _neonPurpleBright,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 12 : 18,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    'Apply',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
          if (_validationMessage != null) ...[
            const SizedBox(height: 5),
            Text(
              _validationMessage!,
              style: const TextStyle(color: Color(0xFFFF8A80), fontSize: 11),
            ),
          ],
          SizedBox(height: compact ? 7 : 12),
          Container(
            padding: EdgeInsets.all(compact ? 7 : 10),
            decoration: BoxDecoration(
              color: AppColors.cardSecondary,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  color: Colors.white54,
                  size: compact ? 15 : 17,
                ),
                SizedBox(width: compact ? 6 : 8),
                Expanded(
                  child: Text(
                    'Confirm that the selected duration is supported by your bank or financing agreement.',
                    style: TextStyle(
                      color: Colors.white60,
                      fontSize: compact ? 9.5 : 11,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
