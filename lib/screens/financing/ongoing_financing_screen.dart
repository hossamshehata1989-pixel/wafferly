import 'dart:ui' as ui;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../config/category_config.dart';
import '../../features/members/models/member_model.dart';
import '../../l10n/app_localizations.dart';
import '../../models/account.dart';
import '../../models/enums/account_enums.dart';
import '../../services/account_service.dart';
import '../../theme/responsive_metrics.dart';
import '../../widgets/expense_entry/member/member_picker_sheet.dart';

/// Existing-financing UI preview.
/// This screen only reads current members/accounts. It does not write Hive data,
/// transactions, balances, financing contracts, or call the debt engine.
class OngoingFinancingScreen extends StatefulWidget {
  final String? financingProviderName;

  const OngoingFinancingScreen({
    super.key,
    this.financingProviderName,
  });

  @override
  State<OngoingFinancingScreen> createState() => _OngoingFinancingScreenState();
}

class _OngoingFinancingScreenState extends State<OngoingFinancingScreen> {
  final _formKey = GlobalKey<FormState>();

  final _merchant = TextEditingController();
  final _provider = TextEditingController();
  final _purchaseTotal = TextEditingController();
  final _downPayment = TextEditingController(text: '0');
  final _fees = TextEditingController(text: '0');
  final _duration = TextEditingController(text: '6');
  final _interest = TextEditingController(text: '0');
  final _fixedInstallment = TextEditingController();

  final List<_ProductDraft> _products = [];
  final List<_PaidDraft> _paidAfterWafferly = [];

  List<MemberModel> _members = [];
  List<Account> _accounts = [];

  String? _memberId;
  String? _paymentAccountId;

  DateTime _purchaseDate = DateTime.now();
  DateTime _installmentStartDate = DateTime.now();
  DateTime? _lastHistoricalPaidDueDate;
  DateTime _historyPaidDate = DateTime.now();

  bool _useProviderAsPaymentMethod = true;
  bool _isInstallment = true;
  bool _autoCalculate = true;
  bool _afterWafferlyHistory = false;

  String _autoPaymentFrequency = 'monthly';
  String _manualPaymentFrequency = 'monthly';

  String get _activePaymentFrequency =>
      _autoCalculate ? _autoPaymentFrequency : _manualPaymentFrequency;

  @override
  void initState() {
    super.initState();
    _provider.text = widget.financingProviderName ?? '';
    _loadReadOnlyData();
  }

  void _loadReadOnlyData() {
    try {
      if (Hive.isBoxOpen('members')) {
        _members = Hive.box<MemberModel>('members').values
            .where((member) => !member.isArchived)
            .toList();
      }

      if (Hive.isBoxOpen('accounts')) {
        _accounts = AccountService().getAllActiveAccounts();
      }

      if (_members.isNotEmpty) {
        _memberId = _members
            .firstWhere(
              (member) => member.isOwner,
              orElse: () => _members.first,
            )
            .id;
      }
    } catch (_) {
      // Optional data sources may not be initialized yet.
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _merchant,
      _provider,
      _purchaseTotal,
      _downPayment,
      _fees,
      _duration,
      _interest,
      _fixedInstallment,
    ]) {
      controller.dispose();
    }

    for (final product in _products) {
      product.dispose();
    }

    for (final payment in _paidAfterWafferly) {
      payment.dispose();
    }

    super.dispose();
  }

  bool get _ar => Localizations.localeOf(context).languageCode == 'ar';

  String _money(double value) =>
      NumberFormat('#,##0.##', _ar ? 'ar' : 'en').format(value);

  double _number(TextEditingController controller) {
    return double.tryParse(controller.text.replaceAll(',', '').trim()) ?? 0;
  }

  double get _productsTotal {
    if (_products.isEmpty) return _number(_purchaseTotal);
    return _products.fold(0, (sum, product) => sum + product.amount);
  }

  double get _downPaymentValue =>
      _number(_downPayment).clamp(0, double.infinity).toDouble();

  double get _feesValue =>
      _number(_fees).clamp(0, double.infinity).toDouble();

  double get _principal {
    return (_productsTotal - _downPaymentValue)
        .clamp(0, double.infinity)
        .toDouble();
  }

  int get _months =>
      (int.tryParse(_duration.text) ?? 0).clamp(0, 600).toInt();

  int get _periodsPerYear {
    switch (_activePaymentFrequency) {
      case 'weekly':
        return 52;
      case 'biweekly':
        return 26;
      case 'quarterly':
        return 4;
      case 'yearly':
        return 1;
      case 'monthly':
      default:
        return 12;
    }
  }

  int get _paymentPeriods {
    if (_months <= 0) return 0;

    switch (_activePaymentFrequency) {
      case 'weekly':
      case 'biweekly':
        return (_months * _periodsPerYear / 12).ceil();
      case 'quarterly':
        return (_months / 3).ceil();
      case 'yearly':
        return (_months / 12).ceil();
      case 'monthly':
      default:
        return _months;
    }
  }

  double get _periodicInterestRate {
    final monthlyRate = _interest.text.trim().isEmpty
        ? 0.0
        : _number(_interest) / 100;

    if (monthlyRate <= 0) return 0;

    final annualEffectiveRate = math.pow(1 + monthlyRate, 12).toDouble();
    return math
        .pow(annualEffectiveRate, 1 / _periodsPerYear)
        .toDouble() -
        1;
  }

  double get _installmentAmount {
    if (!_isInstallment || _paymentPeriods <= 0) return 0;

    if (!_autoCalculate) {
      return _number(_fixedInstallment);
    }

    final rate = _periodicInterestRate;
    if (rate <= 0) return _principal / _paymentPeriods;

    final factor = math.pow(1 + rate, _paymentPeriods).toDouble();
    return (_principal * rate * factor / (factor - 1)).toDouble();
  }

  double get _installmentsTotal => _installmentAmount * _paymentPeriods;

  /// Interest is only calculated in automatic mode.
  /// Manual installments are treated as an agreed payment amount, not as interest.
  double get _totalInterest {
    if (!_isInstallment || !_autoCalculate) return 0;

    return (_installmentsTotal - _principal)
        .clamp(0, double.infinity)
        .toDouble();
  }

  /// Total cash commitment includes down payment, installment payments and fees.
  double get _totalCommitment {
    if (!_isInstallment) return _productsTotal;
    return _downPaymentValue + _installmentsTotal + _feesValue;
  }

  double get _paidAfterWafferlyTotal =>
      _paidAfterWafferly.fold(0, (sum, payment) => sum + payment.amount);

  String _frequencyLabel(String key) {
    switch (key) {
      case 'weekly':
        return _ar ? 'أسبوعي' : 'Weekly';
      case 'biweekly':
        return _ar ? 'كل أسبوعين' : 'Every 2 weeks';
      case 'quarterly':
        return _ar ? 'ربع سنوي' : 'Quarterly';
      case 'yearly':
        return _ar ? 'سنوي' : 'Yearly';
      case 'monthly':
      default:
        return _ar ? 'شهري' : 'Monthly';
    }
  }

  List<Account> get _paymentAccounts => _accounts.where((account) {
        return account.group == AccountGroup.liquidity ||
            account.group == AccountGroup.savings ||
            (account.group == AccountGroup.liabilities &&
                account.type == 'creditCard');
      }).toList();

  List<Account> get _providers => _accounts.where((account) {
        return account.group == AccountGroup.liabilities &&
            account.type == 'installment';
      }).toList();

  String get _paymentMethodLabel {
    if (_useProviderAsPaymentMethod) {
      return _provider.text.trim().isEmpty
          ? (_ar ? 'جهة التمويل' : 'Financing provider')
          : _provider.text.trim();
    }

    return _accounts
            .where((account) => account.id == _paymentAccountId)
            .firstOrNull
            ?.name ??
        (_ar ? 'اختيار وسيلة الدفع' : 'Choose payment method');
  }

  Future<void> _chooseMember() async {
    if (_members.isEmpty) {
      _message(
        _ar
            ? 'لا توجد بيانات أعضاء متاحة حاليًا'
            : 'No member data is available',
      );
      return;
    }

    await showMemberPickerSheet(
      context: context,
      members: _members,
      selectedMemberId: _memberId,
      onSelected: (id) => setState(() => _memberId = id),
    );
  }

  Future<DateTime?> _pickDate({
    required DateTime initialDate,
    DateTime? firstDate,
  }) async {
    final now = DateTime.now();
    final safeInitial = initialDate.isAfter(now) ? now : initialDate;
    final safeFirst = firstDate ?? DateTime(1900);

    return showDatePicker(
      context: context,
      initialDate: safeInitial.isBefore(safeFirst) ? safeFirst : safeInitial,
      firstDate: safeFirst,
      lastDate: now,
    );
  }

  Future<void> _choosePurchaseDate() async {
    final selected = await _pickDate(initialDate: _purchaseDate);
    if (selected != null && mounted) {
      setState(() => _purchaseDate = selected);
    }
  }

  Future<void> _chooseInstallmentStartDate() async {
    final selected = await _pickDate(initialDate: _installmentStartDate);
    if (selected != null && mounted) {
      setState(() {
        _installmentStartDate = selected;
        if (_lastHistoricalPaidDueDate != null &&
            _lastHistoricalPaidDueDate!.isBefore(selected)) {
          _lastHistoricalPaidDueDate = null;
        }
      });
    }
  }

  Future<void> _chooseLastHistoricalDueDate() async {
    final selected = await _pickDate(
      initialDate: _lastHistoricalPaidDueDate ?? _installmentStartDate,
      firstDate: _installmentStartDate,
    );
    if (selected != null && mounted) {
      setState(() => _lastHistoricalPaidDueDate = selected);
    }
  }

  Future<void> _chooseHistoryPaidDate() async {
    final selected = await _pickDate(initialDate: _historyPaidDate);
    if (selected != null && mounted) {
      setState(() => _historyPaidDate = selected);
    }
  }

  Future<void> _chooseProvider() async {
    final options = _providers;

    if (options.isEmpty) {
      _editText(_provider, _ar ? 'جهة التمويل' : 'Financing provider');
      return;
    }

    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                _ar ? 'جهة التمويل' : 'Financing provider',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            for (final account in options)
              ListTile(
                title: Text(account.name),
                subtitle: Text(account.currency),
                onTap: () => Navigator.pop(ctx, account.name),
              ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: Text(_ar ? 'إدخال يدوي' : 'Enter manually'),
              onTap: () => Navigator.pop(ctx, '__manual__'),
            ),
          ],
        ),
      ),
    );

    if (selected == '__manual__') {
      _editText(_provider, _ar ? 'جهة التمويل' : 'Financing provider');
    } else if (selected != null && mounted) {
      setState(() => _provider.text = selected);
    }
  }

  Future<void> _choosePaymentMethod() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                _ar ? 'وسيلة الدفع' : 'Payment method',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_outlined),
              title: Text(_ar ? 'جهة التمويل' : 'Financing provider'),
              subtitle: Text(
                _provider.text.trim().isEmpty
                    ? (_ar ? 'استخدام جهة التمويل' : 'Use financing provider')
                    : _provider.text.trim(),
              ),
              onTap: () => Navigator.pop(ctx, '__provider__'),
            ),
            for (final account in _paymentAccounts)
              ListTile(
                leading: Icon(
                  account.type == 'creditCard'
                      ? Icons.credit_card
                      : Icons.account_balance_wallet_outlined,
                ),
                title: Text(account.name),
                subtitle: Text('${account.currency} • ${account.type}'),
                onTap: () => Navigator.pop(ctx, account.id),
              ),
          ],
        ),
      ),
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (selected == '__provider__') {
        _useProviderAsPaymentMethod = true;
        _paymentAccountId = null;
      } else {
        _useProviderAsPaymentMethod = false;
        _paymentAccountId = selected;
      }
    });
  }

  Future<void> _addProduct() async {
    final product = _ProductDraft();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (ctx) => _ProductDialog(
        draft: product,
        isArabic: _ar,
      ),
    );

    if (accepted == true && mounted) {
      setState(() => _products.add(product));
    } else {
      product.dispose();
    }
  }

  Future<void> _editProduct(_ProductDraft product) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => _ProductDialog(
        draft: product,
        isArabic: _ar,
      ),
    );

    if (mounted) setState(() {});
  }

  Future<void> _addAfterWafferlyPayment() async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    DateTime paidDate = DateTime.now();
    String? accountId;

    final result = await showModalBottomSheet<_PaidDraft>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  18,
                  18,
                  18 + MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _ar
                          ? 'إضافة قسط مدفوع بعد استخدام Wafferly'
                          : 'Add payment made after using Wafferly',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9.,]'),
                        ),
                      ],
                      decoration: InputDecoration(
                        labelText: _ar ? 'قيمة القسط' : 'Installment amount',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final selected = await showDatePicker(
                          context: ctx,
                          initialDate: paidDate,
                          firstDate: _installmentStartDate,
                          lastDate: DateTime.now(),
                        );
                        if (selected != null) {
                          setSheetState(() => paidDate = selected);
                        }
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        '${_ar ? 'تاريخ السداد الفعلي' : 'Actual payment date'}: '
                        '${DateFormat.yMMMd(_ar ? 'ar' : 'en').format(paidDate)}',
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: accountId,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: _ar ? 'الحساب المستخدم' : 'Payment account',
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final account in _paymentAccounts)
                          DropdownMenuItem(
                            value: account.id,
                            child: Text(
                              account.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        setSheetState(() => accountId = value);
                      },
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: noteController,
                      decoration: InputDecoration(
                        labelText: _ar ? 'ملاحظة (اختياري)' : 'Note (optional)',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 48,
                      child: FilledButton(
                        onPressed: () {
                          final amount = double.tryParse(
                                amountController.text
                                    .replaceAll(',', '')
                                    .trim(),
                              ) ??
                              0;

                          if (amount <= 0 || accountId == null) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(
                                content: Text(
                                  _ar
                                      ? 'أدخل قيمة القسط واختر الحساب المستخدم'
                                      : 'Enter an amount and select the account',
                                ),
                              ),
                            );
                            return;
                          }

                          Navigator.pop(
                            ctx,
                            _PaidDraft(
                              amount,
                              paidDate,
                              accountId,
                              noteController.text.trim(),
                            ),
                          );
                        },
                        child: Text(_ar ? 'إضافة القسط' : 'Add installment'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    amountController.dispose();
    noteController.dispose();

    if (result != null && mounted) {
      setState(() => _paidAfterWafferly.add(result));
    }
  }

  void _editText(TextEditingController controller, String title) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_ar ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {});
            },
            child: Text(_ar ? 'تأكيد' : 'Done'),
          ),
        ],
      ),
    );
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }

  void _validatePreview() {
    if (_provider.text.trim().isEmpty) {
      _message(_ar ? 'حدد جهة التمويل' : 'Choose the financing provider');
      return;
    }

    if (_productsTotal <= 0) {
      _message(
        _ar
            ? 'أدخل إجمالي الشراء أو أضف منتجًا بقيمة صحيحة'
            : 'Enter a purchase total or add a valid product',
      );
      return;
    }

    if (!_useProviderAsPaymentMethod && _paymentAccountId == null) {
      _message(_ar ? 'اختر وسيلة الدفع' : 'Choose a payment method');
      return;
    }

    if (!_isInstallment) {
      _message(
        _ar
            ? 'تم تحديث معاينة الدفع الكامل محليًا فقط'
            : 'Full-payment preview updated locally only',
      );
      return;
    }

    if (_months <= 0 || _paymentPeriods <= 0) {
      _message(_ar ? 'حدد مدة سداد صحيحة' : 'Enter a valid financing duration');
      return;
    }

    if (_downPaymentValue > _productsTotal) {
      _message(
        _ar
            ? 'الدفعة المقدمة لا يمكن أن تتجاوز إجمالي الشراء'
            : 'Down payment cannot exceed the purchase total',
      );
      return;
    }

    if (_autoCalculate && (_number(_interest) < 0 || _number(_interest) > 100)) {
      _message(_ar ? 'معدل الفائدة غير صحيح' : 'Interest rate is invalid');
      return;
    }

    if (!_autoCalculate && _number(_fixedInstallment) <= 0) {
      _message(
        _ar
            ? 'أدخل قيمة القسط اليدوي'
            : 'Enter the manual installment amount',
      );
      return;
    }

    if (!_afterWafferlyHistory &&
        _lastHistoricalPaidDueDate != null &&
        _lastHistoricalPaidDueDate!.isBefore(_installmentStartDate)) {
      _message(
        _ar
            ? 'آخر موعد سداد لا يمكن أن يسبق بداية الأقساط'
            : 'Last paid due date cannot be before the installment start date',
      );
      return;
    }

    _message(
      _ar
          ? 'تم تحديث المعاينة محليًا فقط — لم يتم حفظ التمويل أو إنشاء حركات مالية'
          : 'Local preview updated only — no financing or financial transactions were saved',
    );
  }

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    final member = _members.where((item) => item.id == _memberId).firstOrNull;
    final dateFormat = DateFormat.yMMMd(_ar ? 'ar' : 'en');

    return Theme(
      data: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7414D2),
        ),
      ),
      child: Directionality(
        textDirection: _ar ? ui.TextDirection.rtl : ui.TextDirection.ltr,
        child: Scaffold(
          backgroundColor: const Color(0xFFFCFAFF),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          _v(6),
                          16,
                          _v(4),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.maybePop(context),
                              icon: const Icon(Icons.arrow_back),
                            ),
                            const Text(
                              'Wafferly',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _ar ? 'تمويل قائم' : 'Ongoing financing',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.more_vert),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            14,
                            _v(4),
                            14,
                            _v(10),
                          ),
                          children: [
                            _panel(
                              metrics,
                              _ar ? 'تفاصيل الشراء' : 'Purchase details',
                              Icons.shopping_bag_outlined,
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _tapField(
                                          Icons.person_outline,
                                          member?.name ??
                                              (_ar
                                                  ? 'اختيار العضو'
                                                  : 'Choose member'),
                                          _chooseMember,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _tapField(
                                          Icons.calendar_month_outlined,
                                          dateFormat.format(_purchaseDate),
                                          _choosePurchaseDate,
                                        ),
                                      ),
                                    ],
                                  ),
                                  _vGap(5),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _tapField(
                                          Icons.account_balance_outlined,
                                          _provider.text.trim().isEmpty
                                              ? (_ar
                                                  ? 'جهة التمويل'
                                                  : 'Financing provider')
                                              : _provider.text.trim(),
                                          _chooseProvider,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: _textField(
                                          _merchant,
                                          _ar
                                              ? 'التاجر (اختياري)'
                                              : 'Merchant (optional)',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            _vGap(4),
                            _panel(
                              metrics,
                              '${_ar ? 'تفاصيل المنتجات' : 'Products'} (${_products.length})',
                              Icons.inventory_2_outlined,
                              _productsSection(),
                              trailing: Text(
                                '${_ar ? 'الإجمالي' : 'Total'}: '
                                '${_money(_productsTotal)} ${_ar ? 'ج.م' : 'EGP'}',
                                maxLines: 1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF7414D2),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            _vGap(4),
                            _panel(
                              metrics,
                              _ar ? 'تفاصيل التمويل' : 'Financing details',
                              Icons.layers_outlined,
                              _financingDetailsSection(),
                            ),
                            if (_isInstallment) ...[
                              _vGap(4),
                              _panel(
                                metrics,
                                _ar
                                    ? 'طريقة تحديد مبلغ القسط'
                                    : 'Installment amount method',
                                Icons.calculate_outlined,
                                _calculationMethodSection(),
                              ),
                              _vGap(4),
                              _panel(
                                metrics,
                                _ar ? 'الأقساط المدفوعة' : 'Paid installments',
                                Icons.receipt_long_outlined,
                                _paymentHistorySection(dateFormat),
                              ),
                            ],
                            _vGap(4),
                            _totalsSection(),
                            _vGap(6),
                            SizedBox(
                              height: metrics.button.height,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFB03BFA),
                                      Color(0xFF6100E8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    metrics.radius.lg,
                                  ),
                                ),
                                child: TextButton.icon(
                                  onPressed: _validatePreview,
                                  icon: const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    _ar ? 'تحديث العملية' : 'Update operation',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            _vGap(5),
                            Text(
                              _ar
                                  ? 'هذه الشاشة للمعاينة المحلية فقط. لا يتم حفظ التمويل أو إنشاء معاملات أو تغيير أرصدة.'
                                  : 'Local preview only. No financing is saved, no transactions are created, and no balances are changed.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _productsSection() {
    if (_products.isEmpty) {
      return SizedBox(
        height: 78,
        child: Row(
          children: [
            Expanded(
              child: _textField(
                _purchaseTotal,
                _ar ? 'إجمالي الشراء' : 'Purchase total',
                number: true,
              ),
            ),
            const SizedBox(width: 8),
            _productAddTile(),
          ],
        ),
      );
    }

    return SizedBox(
      height: 82,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final product in _products)
              Container(
                width: 94,
                height: 78,
                margin: const EdgeInsetsDirectional.only(end: 6),
                child: InkWell(
                  onTap: () => _editProduct(product),
                  onLongPress: () => setState(() {
                    _products.remove(product);
                    product.dispose();
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 3,
                    ),
                    decoration: _decoration(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: _productIcon(product),
                        ),
                        Text(
                          product.name.text.isEmpty
                              ? (_ar ? 'منتج' : 'Product')
                              : product.name.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${_money(product.amount)} ${_ar ? 'ج.م' : 'EGP'}',
                          maxLines: 1,
                          style: const TextStyle(fontSize: 11),
                        ),
                        Text(
                          product.categoryLabel(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            _productAddTile(),
          ],
        ),
      ),
    );
  }

  Widget _productAddTile() {
    return SizedBox(
      width: 86,
      height: 78,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF9B43F5)),
        ),
        child: InkWell(
          onTap: _addProduct,
          borderRadius: BorderRadius.circular(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.add,
                color: Color(0xFF7414D2),
                size: 25,
              ),
              Text(
                _ar ? 'إضافة منتج' : 'Add product',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _financingDetailsSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _modeButton(
                _ar ? 'تقسيط وتمويل' : 'Installment & financing',
                _isInstallment,
                () => setState(() => _isInstallment = true),
                Icons.calendar_month_outlined,
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: _modeButton(
                _ar ? 'دفع كامل' : 'Full payment',
                !_isInstallment,
                () => setState(() => _isInstallment = false),
                Icons.account_balance_wallet_outlined,
              ),
            ),
          ],
        ),
        _vGap(7),
        if (_isInstallment)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _labeledAmountField(
                  _ar ? 'الدفعة المقدمة' : 'Down payment',
                  _downPayment,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _labeledAmountField(
                  _ar ? 'المصاريف الإدارية' : 'Administrative fees',
                  _fees,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _labeledTapField(
                  _ar ? 'وسيلة الدفع' : 'Payment method',
                  _paymentMethodLabel,
                  _choosePaymentMethod,
                  Icons.credit_card_outlined,
                ),
              ),
            ],
          )
        else
          _labeledTapField(
            _ar ? 'وسيلة الدفع' : 'Payment method',
            _paymentMethodLabel,
            _choosePaymentMethod,
            Icons.credit_card_outlined,
            fullWidth: true,
          ),
      ],
    );
  }

  Widget _calculationMethodSection() {
    final autoFlex = _autoCalculate ? 6 : 4;
    final manualFlex = _autoCalculate ? 4 : 6;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: autoFlex,
          child: _autoCalculationCard(active: _autoCalculate),
        ),
        SizedBox(
          width: 24,
          child: Padding(
            padding: const EdgeInsets.only(top: 52),
            child: Center(
              child: Text(
                _ar ? 'أو' : 'OR',
                style: const TextStyle(
                  color: Color(0xFF7414D2),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: manualFlex,
          child: _manualCalculationCard(active: !_autoCalculate),
        ),
      ],
    );
  }

  Widget _autoCalculationCard({required bool active}) {
    return _choiceCard(
      active: active,
      onTap: () => setState(() => _autoCalculate = true),
      title: _ar ? 'حساب مبلغ القسط' : 'Calculate installment',
      icon: Icons.calculate_outlined,
      child: active
          ? Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _smallLabeledField(
                        _ar ? 'عدد الأشهر' : 'Months',
                        _duration,
                        number: true,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: _smallLabeledField(
                        _ar ? 'الفائدة الشهرية %' : 'Monthly interest %',
                        _interest,
                        number: true,
                      ),
                    ),
                  ],
                ),
                _vGap(4),
                _frequencyPicker(
                  label: _ar ? 'دورية السداد' : 'Payment frequency',
                  value: _autoPaymentFrequency,
                  onChanged: (value) =>
                      setState(() => _autoPaymentFrequency = value),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_ar ? 'المدة' : 'Duration'}: ${_duration.text} '
                  '${_ar ? 'أشهر' : 'months'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10),
                ),
                Text(
                  '${_ar ? 'الفائدة' : 'Interest'}: ${_interest.text}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10),
                ),
                Text(
                  _frequencyLabel(_autoPaymentFrequency),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _manualCalculationCard({required bool active}) {
    return _choiceCard(
      active: active,
      onTap: () => setState(() => _autoCalculate = false),
      title: _ar ? 'إدخال مبلغ القسط يدويًا' : 'Enter installment manually',
      icon: Icons.edit_outlined,
      child: active
          ? Column(
              children: [
                _smallLabeledField(
                  _ar ? 'مبلغ القسط' : 'Installment amount',
                  _fixedInstallment,
                  number: true,
                ),
                _vGap(4),
                _frequencyPicker(
                  label: _ar ? 'دورية السداد' : 'Payment frequency',
                  value: _manualPaymentFrequency,
                  onChanged: (value) =>
                      setState(() => _manualPaymentFrequency = value),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _fixedInstallment.text.trim().isEmpty
                      ? (_ar ? 'أدخل مبلغ القسط' : 'Enter installment amount')
                      : '${_ar ? 'القسط' : 'Installment'}: ${_fixedInstallment.text}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10),
                ),
                Text(
                  _frequencyLabel(_manualPaymentFrequency),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _paymentHistorySection(DateFormat dateFormat) {
    final beforeSelected = !_afterWafferlyHistory;
    final beforeFlex = beforeSelected ? 6 : 4;
    final afterFlex = beforeSelected ? 4 : 6;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: beforeFlex,
          child: _choiceCard(
            active: beforeSelected,
            onTap: () => setState(() => _afterWafferlyHistory = false),
            title: _ar ? 'قبل استخدام Wafferly' : 'Before Wafferly',
            icon: Icons.history_outlined,
            child: beforeSelected
                ? Column(
                    children: [
                      _labeledTapField(
                        _ar ? 'تاريخ بداية الأقساط' : 'Installment start date',
                        dateFormat.format(_installmentStartDate),
                        _chooseInstallmentStartDate,
                        Icons.calendar_month_outlined,
                        fullWidth: true,
                      ),
                      _vGap(5),
                      _labeledTapField(
                        _ar
                            ? 'آخر موعد استحقاق لقسط تم سداده'
                            : 'Last due date paid',
                        _lastHistoricalPaidDueDate == null
                            ? (_ar ? 'اختر التاريخ' : 'Select date')
                            : dateFormat.format(
                                _lastHistoricalPaidDueDate!,
                              ),
                        _chooseLastHistoricalDueDate,
                        Icons.event_available_outlined,
                        fullWidth: true,
                      ),
                    ],
                  )
                : Text(
                    _ar
                        ? 'تاريخ بداية الأقساط وآخر موعد استحقاق تم سداده'
                        : 'Start date and last paid due date',
                    style: const TextStyle(fontSize: 10),
                  ),
          ),
        ),
        SizedBox(
          width: 24,
          child: Padding(
            padding: const EdgeInsets.only(top: 42),
            child: Center(
              child: Text(
                _ar ? 'أو' : 'OR',
                style: const TextStyle(
                  color: Color(0xFF7414D2),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: afterFlex,
          child: _choiceCard(
            active: _afterWafferlyHistory,
            onTap: () => setState(() => _afterWafferlyHistory = true),
            title: _ar ? 'بعد استخدام Wafferly' : 'After Wafferly',
            icon: Icons.account_balance_wallet_outlined,
            child: _afterWafferlyHistory
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _labeledTapField(
                        _ar ? 'تاريخ بداية الأقساط' : 'Installment start date',
                        dateFormat.format(_installmentStartDate),
                        _chooseInstallmentStartDate,
                        Icons.calendar_month_outlined,
                        fullWidth: true,
                      ),
                      _vGap(5),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${_ar ? 'الأقساط المسجلة' : 'Recorded payments'} '
                              '(${_paidAfterWafferly.length})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            constraints: const BoxConstraints(
                              minWidth: 30,
                              minHeight: 30,
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: _addAfterWafferlyPayment,
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: Color(0xFF7414D2),
                            ),
                          ),
                        ],
                      ),
                      if (_paidAfterWafferly.isEmpty)
                        Text(
                          _ar
                              ? 'أضف الأقساط التي تم دفعها بعد استخدام Wafferly مع تاريخها والحساب المستخدم.'
                              : 'Add each payment made after using Wafferly with its date and account.',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.black54,
                          ),
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 170),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: _paidAfterWafferly.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 6),
                            itemBuilder: (ctx, index) {
                              final payment = _paidAfterWafferly[index];
                              final accountName = _accounts
                                      .where((item) =>
                                          item.id == payment.accountId)
                                      .firstOrNull
                                      ?.name ??
                                  (_ar ? 'غير محدد' : 'Not specified');

                              return Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${_money(payment.amount)} ${_ar ? 'ج.م' : 'EGP'} • ${dateFormat.format(payment.date)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          accountName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    constraints: const BoxConstraints(
                                      minWidth: 28,
                                      minHeight: 28,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onPressed: () => setState(
                                      () => _paidAfterWafferly
                                          .removeAt(index)
                                          .dispose(),
                                    ),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 17,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      if (_paidAfterWafferly.isNotEmpty) ...[
                        _vGap(4),
                        Text(
                          '${_ar ? 'إجمالي المدفوع بعد استخدام Wafferly' : 'Paid after Wafferly'}: '
                          '${_money(_paidAfterWafferlyTotal)} ${_ar ? 'ج.م' : 'EGP'}',
                          style: const TextStyle(
                            color: Color(0xFF7414D2),
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                          ),
                        ),
                      ],
                      _vGap(4),
                      OutlinedButton.icon(
                        onPressed: _addAfterWafferlyPayment,
                        icon: const Icon(Icons.add, size: 17),
                        label: Text(
                          _ar ? 'إضافة قسط مدفوع' : 'Add paid installment',
                        ),
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                        ),
                      ),
                    ],
                  )
                : Text(
                    _ar
                        ? 'تاريخ بداية الأقساط وقائمة الدفعات الفعلية وحساب كل قسط'
                        : 'Start date and actual payments with their accounts',
                    style: const TextStyle(fontSize: 10),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _totalsSection() {
    if (!_isInstallment) {
      return _panel(
        ResponsiveMetrics.of(context),
        _ar ? 'ملخص الدفع الكامل' : 'Full payment summary',
        Icons.receipt_long_outlined,
        Row(
          children: [
            Expanded(
              child: _summaryMetric(
                _ar ? 'إجمالي قيمة العملية' : 'Operation total',
                '${_money(_productsTotal)} ${_ar ? 'ج.م' : 'EGP'}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _summaryMetric(
                _ar ? 'إجمالي المدفوع سابقًا' : 'Previously paid',
                '${_money(0)} ${_ar ? 'ج.م' : 'EGP'}',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _summaryMetric(
                _ar ? 'المتبقي للسداد' : 'Remaining',
                '${_money(_productsTotal)} ${_ar ? 'ج.م' : 'EGP'}',
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2E9FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCD0F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _summaryMetric(
              _ar ? 'مبلغ القسط' : 'Installment amount',
              '${_money(_installmentAmount)} ${_ar ? 'ج.م' : 'EGP'}',
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _summaryMetric(
              _ar ? 'إجمالي الفوائد' : 'Total interest',
              '${_money(_totalInterest)} ${_ar ? 'ج.م' : 'EGP'}',
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _summaryMetric(
              _ar ? 'إجمالي الالتزام' : 'Total commitment',
              '${_money(_totalCommitment)} ${_ar ? 'ج.م' : 'EGP'}',
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryDivider() => Container(
        width: 1,
        height: 48,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        color: const Color(0xFFCCB5EE),
      );

  Widget _summaryMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF7414D2),
              fontWeight: FontWeight.w900,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }

  Widget _choiceCard({
    required bool active,
    required VoidCallback onTap,
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final borderColor =
        active ? const Color(0xFF8D23E8) : const Color(0xFFDCD0F0);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFF7F0FF) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: active ? 1.6 : 1,
        ),
        boxShadow: active
            ? const [
                BoxShadow(
                  color: Color(0x1A7414D2),
                  blurRadius: 5,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: InkWell(
        onTap: active ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: EdgeInsets.all(active ? 8 : 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: active
                        ? const Color(0xFF7414D2)
                        : Colors.black54,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: active ? 11 : 10,
                        color: active
                            ? const Color(0xFF24113D)
                            : Colors.black87,
                      ),
                    ),
                  ),
                  Icon(
                    active ? Icons.check_circle : Icons.circle_outlined,
                    size: 17,
                    color: active
                        ? const Color(0xFF7414D2)
                        : Colors.black38,
                  ),
                ],
              ),
              _vGap(6),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _frequencyPicker({
    required String label,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    final options = [
      'weekly',
      'biweekly',
      'monthly',
      'quarterly',
      'yearly',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Container(
          height: 37,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: _fieldDecoration(),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.expand_more, size: 17),
              items: [
                for (final option in options)
                  DropdownMenuItem(
                    value: option,
                    child: Text(
                      _frequencyLabel(option),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
              ],
              onChanged: (selected) {
                if (selected != null) {
                  onChanged(selected);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _smallLabeledField(
    String label,
    TextEditingController controller, {
    bool number = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        _compactTextField(controller, number: number, height: 37),
      ],
    );
  }

  Widget _labeledAmountField(
    String label,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        _compactTextField(controller, number: true, height: 38),
      ],
    );
  }

  Widget _labeledTapField(
    String label,
    String value,
    VoidCallback onTap,
    IconData icon, {
    bool fullWidth = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: fullWidth ? 40 : 38,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: _fieldDecoration(),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: const Color(0xFF7414D2),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Icon(Icons.expand_more, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _compactTextField(
    TextEditingController controller, {
    bool number = false,
    double height = 42,
  }) {
    return SizedBox(
      height: height,
      child: TextFormField(
        controller: controller,
        textAlign: TextAlign.center,
        keyboardType: number
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        inputFormatters: number
            ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))]
            : null,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 7,
          ),
          filled: true,
          fillColor: const Color(0xFFFAF7FF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(
              color: Color(0xFFDCD0F0),
            ),
          ),
        ),
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool number = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: _v(2)),
      child: SizedBox(
        height: 42,
        child: TextFormField(
          controller: controller,
          keyboardType: number
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          inputFormatters: number
              ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))]
              : null,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            filled: true,
            fillColor: const Color(0xFFFAF7FF),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFDCD0F0),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _modeButton(
    String label,
    bool selected,
    VoidCallback onTap,
    IconData icon,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF7414D2) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? const Color(0xFF7414D2)
                : const Color(0xFFDCD0F0),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected
                  ? Colors.white
                  : const Color(0xFF7414D2),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? Colors.white
                      : const Color(0xFF24113D),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tapField(
    IconData icon,
    String value,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: _fieldDecoration(),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF7414D2)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(Icons.expand_more, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _panel(
    ResponsiveMetrics metrics,
    String title,
    IconData icon,
    Widget child, {
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: _v(5),
      ),
      decoration: _decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF7414D2)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing,
              ],
            ],
          ),
          _vGap(4),
          child,
        ],
      ),
    );
  }

  Widget _productIcon(_ProductDraft product) {
    final category = expenseCategories
        .where((item) => item.id == product.categoryId)
        .firstOrNull;

    if (category == null) {
      return const Icon(
        Icons.inventory_2_outlined,
        color: Color(0xFF7414D2),
      );
    }

    return SvgPicture.asset(
      category.icon,
      width: 26,
      height: 26,
      fit: BoxFit.contain,
      placeholderBuilder: (_) => const Icon(
        Icons.inventory_2_outlined,
        color: Color(0xFF7414D2),
      ),
    );
  }

  double _v(double value) {
    final height = MediaQuery.sizeOf(context).height;
    return value * (height / 900).clamp(0.78, 1.0).toDouble();
  }

  Widget _vGap(double value) => SizedBox(height: _v(value));

  BoxDecoration _fieldDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCD0F0)),
      );

  BoxDecoration _decoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCD0F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D25104A),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      );
}

class _ProductDraft {
  final name = TextEditingController();
  final amountController = TextEditingController();

  String? categoryId;
  String? subCategoryId;

  double get amount =>
      double.tryParse(amountController.text.replaceAll(',', '')) ?? 0;

  String categoryLabel(BuildContext context) {
    final category = expenseCategories
        .where((item) => item.id == categoryId)
        .firstOrNull;

    if (category == null) {
      return Localizations.localeOf(context).languageCode == 'ar'
          ? 'بدون تصنيف'
          : 'Uncategorized';
    }

    final translations = AppLocalizations.of(context)!;
    final mainTitle = category.resolveTitle(translations);
    final subCategory = category.subCategories
        ?.where((item) => item.id == subCategoryId)
        .firstOrNull;

    return subCategory == null
        ? mainTitle
        : '$mainTitle • ${subCategory.title(translations)}';
  }

  void dispose() {
    name.dispose();
    amountController.dispose();
  }
}

class _PaidDraft {
  final double amount;
  final DateTime date;
  final String? accountId;
  final String note;

  _PaidDraft(this.amount, this.date, this.accountId, this.note);

  void dispose() {}
}

class _ProductDialog extends StatefulWidget {
  const _ProductDialog({
    required this.draft,
    required this.isArabic,
  });

  final _ProductDraft draft;
  final bool isArabic;

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final isArabic = widget.isArabic;
    final translations = AppLocalizations.of(context)!;
    final selectedCategory = expenseCategories
        .where((item) => item.id == draft.categoryId)
        .firstOrNull;

    return AlertDialog(
      title: Text(isArabic ? 'بيانات المنتج' : 'Product details'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: draft.name,
              decoration: InputDecoration(
                labelText: isArabic ? 'اسم المنتج' : 'Product name',
              ),
            ),
            TextField(
              controller: draft.amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: InputDecoration(
                labelText: isArabic ? 'السعر' : 'Price',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: draft.categoryId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: isArabic ? 'التصنيف الرئيسي' : 'Main category',
              ),
              items: [
                for (final category in expenseCategories)
                  DropdownMenuItem(
                    value: category.id,
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          category.icon,
                          width: 22,
                          height: 22,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(category.resolveTitle(translations)),
                        ),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) {
                setState(() {
                  draft.categoryId = value;
                  draft.subCategoryId = null;
                });
              },
            ),
            if (selectedCategory?.subCategories?.isNotEmpty == true)
              DropdownButtonFormField<String>(
                value: draft.subCategoryId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: isArabic
                      ? 'التصنيف الفرعي'
                      : 'Subcategory',
                ),
                items: [
                  for (final subcategory in selectedCategory!.subCategories!)
                    DropdownMenuItem(
                      value: subcategory.id,
                      child: Text(subcategory.title(translations)),
                    ),
                ],
                onChanged: (value) {
                  setState(() => draft.subCategoryId = value);
                },
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(isArabic ? 'إلغاء' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (draft.name.text.trim().isEmpty ||
                draft.amount <= 0 ||
                draft.categoryId == null) {
              return;
            }
            Navigator.pop(context, true);
          },
          child: Text(isArabic ? 'حفظ محلي' : 'Apply locally'),
        ),
      ],
    );
  }
}

extension _FirstOrNullExtension<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
