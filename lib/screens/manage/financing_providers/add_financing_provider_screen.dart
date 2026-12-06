import 'package:flutter/material.dart';

import '../../../shared/widgets/wafferly_form_section.dart';
import '../../../shared/widgets/wafferly_text_field.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/input/wafferly_input_decoration.dart';
import '../../../theme/responsive_metrics.dart';

/// UI-only form for creating a financing provider.
///
/// This screen intentionally has no domain model, repository, persistence,
/// bank-account relationship, or financing calculations. Its controls only
/// demonstrate the intended UX and local presentation state.
class AddFinancingProviderScreen extends StatefulWidget {
  const AddFinancingProviderScreen({super.key});

  @override
  State<AddFinancingProviderScreen> createState() =>
      _AddFinancingProviderScreenState();
}

class _AddFinancingProviderScreenState
    extends State<AddFinancingProviderScreen> {
  static const _accentOptions = <Color>[
    Color(0xFF8B5CF6),
    Color(0xFF2585FF),
    Color(0xFF16B8A6),
    Color(0xFFFF8A4C),
    Color(0xFFE84B8A),
    Color(0xFFD5A43B),
  ];

  final _nameController = TextEditingController();
  final _limitController = TextEditingController();
  final _notesController = TextEditingController();

  String _providerType = 'bnpl';
  String _currency = 'EGP';
  Color _accent = _accentOptions.first;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_refreshPreview);
  }

  @override
  void dispose() {
    _nameController.removeListener(_refreshPreview);
    _nameController.dispose();
    _limitController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _refreshPreview() {
    if (mounted) setState(() {});
  }

  bool _isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode.toLowerCase() == 'ar';

  String _text(BuildContext context, String ar, String en) =>
      _isArabic(context) ? ar : en;

  String get _providerTypeLabel {
    switch (_providerType) {
      case 'credit':
        return 'بطاقة ائتمان';
      case 'consumer':
        return 'تمويل استهلاكي';
      case 'other':
        return 'أخرى';
      default:
        return 'اشترِ الآن وادفع لاحقًا';
    }
  }

  String _previewName(BuildContext context) {
    final value = _nameController.text.trim();
    if (value.isNotEmpty) return value;
    return _text(context, 'اسم جهة التمويل', 'Financing provider');
  }

  String _initials(String value) {
    final words = value.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    if (words.isEmpty) return 'W';
    final parts = words.take(2).toList(growable: false);
    if (parts.length == 1) {
      final first = parts.first;
      return first.length >= 2 ? first.substring(0, 2).toUpperCase() : first.toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Widget _buildProviderPreview(ResponsiveMetrics m, BuildContext context) {
    final name = _previewName(context);
    final initials = _initials(_nameController.text.trim());
    final typeLabel = _isArabic(context)
        ? _providerTypeLabel
        : switch (_providerType) {
            'credit' => 'Credit card',
            'consumer' => 'Consumer finance',
            'other' => 'Other',
            _ => 'Buy now, pay later',
          };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(m.space.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            _accent.withValues(alpha: .28),
            const Color(0xFF071B2A),
            const Color(0xFF101D31),
          ],
        ),
        borderRadius: BorderRadius.circular(m.radius.lg),
        border: Border.all(color: _accent.withValues(alpha: .65)),
        boxShadow: [
          BoxShadow(
            color: _accent.withValues(alpha: .12),
            blurRadius: m.size(18),
            offset: Offset(0, m.h(7)),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: m.size(54),
            height: m.size(54),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: .20),
              borderRadius: BorderRadius.circular(m.radius.md),
              border: Border.all(color: _accent.withValues(alpha: .75)),
            ),
            child: Text(
              initials,
              maxLines: 1,
              style: TextStyle(
                color: Colors.white,
                fontSize: m.text(17),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SizedBox(width: m.space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: m.typography.title,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: m.space.xs),
                Text(
                  typeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFFB8D2ED),
                    fontSize: m.typography.caption,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: m.space.xs),
                Text(
                  _currency,
                  style: TextStyle(
                    color: _accent.withValues(alpha: .95),
                    fontSize: m.typography.caption,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: m.space.sm),
          Icon(
            Icons.account_balance_wallet_rounded,
            color: _accent,
            size: m.icon.xl,
          ),
        ],
      ),
    );
  }

  Widget _buildProviderTypeField(ResponsiveMetrics m, BuildContext context) {
    final arabic = _isArabic(context);
    return DropdownButtonFormField<String>(
      initialValue: _providerType,
      isExpanded: true,
      decoration: WafferlyInputDecoration.build(
        context,
        label: _text(context, 'نوع جهة التمويل', 'Provider type'),
      ),
      dropdownColor: AppColors.card,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: m.typography.body,
      ),
      items: [
        DropdownMenuItem(
          value: 'bnpl',
          child: Text(arabic ? 'اشترِ الآن وادفع لاحقًا' : 'Buy now, pay later'),
        ),
        DropdownMenuItem(
          value: 'credit',
          child: Text(arabic ? 'بطاقة ائتمان' : 'Credit card'),
        ),
        DropdownMenuItem(
          value: 'consumer',
          child: Text(arabic ? 'تمويل استهلاكي' : 'Consumer finance'),
        ),
        DropdownMenuItem(
          value: 'other',
          child: Text(arabic ? 'أخرى' : 'Other'),
        ),
      ],
      onChanged: (value) {
        if (value == null) return;
        setState(() => _providerType = value);
      },
    );
  }

  Widget _buildCurrencyField(ResponsiveMetrics m, BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: _currency,
      isExpanded: true,
      decoration: WafferlyInputDecoration.build(
        context,
        label: _text(context, 'العملة', 'Currency'),
      ),
      dropdownColor: AppColors.card,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: m.typography.body,
      ),
      items: const [
        DropdownMenuItem(value: 'EGP', child: Text('EGP — جنيه مصري')),
        DropdownMenuItem(value: 'USD', child: Text('USD — US Dollar')),
        DropdownMenuItem(value: 'SAR', child: Text('SAR — ريال سعودي')),
        DropdownMenuItem(value: 'AED', child: Text('AED — درهم إماراتي')),
      ],
      onChanged: (value) {
        if (value == null) return;
        setState(() => _currency = value);
      },
    );
  }

  Widget _buildResponsivePair({
    required ResponsiveMetrics m,
    required BoxConstraints constraints,
    required Widget first,
    required Widget second,
  }) {
    if (constraints.maxWidth < m.size(520)) {
      return Column(
        children: [
          first,
          SizedBox(height: m.space.md),
          second,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        SizedBox(width: m.space.md),
        Expanded(child: second),
      ],
    );
  }

  Widget _buildAccentPicker(ResponsiveMetrics m, BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(m.space.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(m.radius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _text(context, 'لون وهوية الجهة', 'Provider identity color'),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: m.typography.body,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: m.space.xs),
          Text(
            _text(
              context,
              'اختر لونًا لتمييز جهة التمويل في قائمة الجهات.',
              'Choose a color to distinguish this provider in the list.',
            ),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: m.typography.caption,
              height: 1.35,
            ),
          ),
          SizedBox(height: m.space.md),
          Wrap(
            spacing: m.space.md,
            runSpacing: m.space.sm,
            children: [
              for (final color in _accentOptions)
                Semantics(
                  button: true,
                  selected: color == _accent,
                  child: InkWell(
                    onTap: () => setState(() => _accent = color),
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      width: m.size(35),
                      height: m.size(35),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: color == _accent ? Colors.white : Colors.transparent,
                          width: m.size(2),
                        ),
                        boxShadow: color == _accent
                            ? [
                                BoxShadow(
                                  color: color.withValues(alpha: .45),
                                  blurRadius: m.size(10),
                                ),
                              ]
                            : null,
                      ),
                      child: color == _accent
                          ? Icon(Icons.check_rounded, color: Colors.white, size: m.icon.small)
                          : null,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoBankNotice(ResponsiveMetrics m, BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(m.space.md),
      decoration: BoxDecoration(
        color: const Color(0xFF102B3C),
        borderRadius: BorderRadius.circular(m.radius.md),
        border: Border.all(color: AppColors.accent.withValues(alpha: .28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.link_off_rounded, color: AppColors.accent, size: m.icon.medium),
          SizedBox(width: m.space.sm),
          Expanded(
            child: Text(
              _text(
                context,
                'جهة التمويل مستقلة؛ لا يلزم ربطها بحساب أو بنك داخل Wafferly.',
                'The provider is independent; no bank account needs to be linked in Wafferly.',
              ),
              style: TextStyle(
                color: const Color(0xFFD6E7F3),
                fontSize: m.typography.caption,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = ResponsiveMetrics.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _text(context, 'إضافة جهة تمويل', 'Add financing provider'),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: m.typography.title,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: LayoutBuilder(
        builder: (context, pageConstraints) {
          final contentMaxWidth = m.isDesktop ? 900.0 : 720.0;
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    m.spacing(pageConstraints.maxWidth < 420 ? 12 : 16),
                    m.space.xs,
                    m.spacing(pageConstraints.maxWidth < 420 ? 12 : 16),
                    m.space.lg,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: contentMaxWidth),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProviderPreview(m, context),
                          SizedBox(height: m.space.md),
                          _buildNoBankNotice(m, context),
                          SizedBox(height: m.space.lg),
                          WafferlyFormSection(
                            title: _text(context, 'المعلومات الأساسية', 'Basic information'),
                            children: [
                              WafferlyTextField(
                                controller: _nameController,
                                label: _text(context, 'اسم جهة التمويل', 'Provider name'),
                                hint: _text(context, 'مثال: ValU أو Contact', 'e.g. ValU or Contact'),
                                spacingAfter: m.space.md,
                              ),
                              LayoutBuilder(
                                builder: (context, constraints) => _buildResponsivePair(
                                  m: m,
                                  constraints: constraints,
                                  first: _buildProviderTypeField(m, context),
                                  second: _buildCurrencyField(m, context),
                                ),
                              ),
                            ],
                          ),
                          WafferlyFormSection(
                            title: _text(context, 'تفاصيل التمويل', 'Financing details'),
                            children: [
                              LayoutBuilder(
                                builder: (context, constraints) => _buildResponsivePair(
                                  m: m,
                                  constraints: constraints,
                                  first: WafferlyTextField(
                                    controller: _limitController,
                                    label: _text(context, 'حد التمويل (اختياري)', 'Financing limit (optional)'),
                                    hint: '30,000',
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  ),
                                  second: InputDecorator(
                                    decoration: WafferlyInputDecoration.build(
                                      context,
                                      label: _text(context, 'العملة الافتراضية', 'Default currency'),
                                    ),
                                    child: Text(
                                      _currency,
                                      style: TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: m.typography.body,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: m.space.md),
                              _buildAccentPicker(m, context),
                            ],
                          ),
                          WafferlyFormSection(
                            title: _text(context, 'ملاحظات', 'Notes'),
                            children: [
                              WafferlyTextField(
                                controller: _notesController,
                                label: _text(context, 'ملاحظات (اختياري)', 'Notes (optional)'),
                                hint: _text(context, 'أي تفاصيل تريد تذكرها', 'Any details you want to remember'),
                                maxLines: 3,
                                minLines: 2,
                              ),
                            ],
                          ),
                          SizedBox(height: m.space.sm),
                          Center(
                            child: Text(
                              _text(context, 'معاينة واجهة فقط — لا يتم حفظ البيانات بعد', 'UI preview only — data is not saved yet'),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: m.typography.caption,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.fromLTRB(
                  m.spacing(12),
                  m.spacing(6),
                  m.spacing(12),
                  m.spacing(6),
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .28),
                  border: Border(
                    top: BorderSide(color: Colors.white.withValues(alpha: .08)),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  minimum: EdgeInsets.only(bottom: m.spacing(2)),
                  child: Container(
                    width: double.infinity,
                    height: m.isCompactHeight ? m.h(44) : m.h(52),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(m.radius.lg),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_rounded, size: m.icon.small, color: Colors.white),
                        SizedBox(width: m.space.sm),
                        Text(
                          _text(context, 'حفظ جهة التمويل', 'Save financing provider'),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: m.typography.title,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
