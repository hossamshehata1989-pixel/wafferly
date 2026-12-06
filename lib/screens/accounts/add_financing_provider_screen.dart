import 'package:flutter/material.dart';

import '../../services/account_service.dart';
import '../../shared/widgets/wafferly_button.dart';
import '../../shared/widgets/wafferly_text_field.dart';
import '../../theme/app_colors.dart';
import '../../theme/input/wafferly_input_decoration.dart';
import '../../theme/responsive_metrics.dart';

/// Creates a financing-provider account shell.
///
/// A provider is stored as the existing canonical `installment` liability
/// account so the Accounts, Debts, and payment-source screens share one source
/// of truth. This screen does not create a financing contract, opening
/// balance, transaction, installment schedule, or bank-account relationship.
class AddFinancingProviderScreen extends StatefulWidget {
  const AddFinancingProviderScreen({super.key});

  @override
  State<AddFinancingProviderScreen> createState() =>
      _AddFinancingProviderScreenState();
}

class _AddFinancingProviderScreenState
    extends State<AddFinancingProviderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();

  String _currency = 'EGP';
  bool _saving = false;

  bool _isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode.toLowerCase() == 'ar';

  String _text(BuildContext context, String ar, String en) =>
      _isArabic(context) ? ar : en;

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;

    setState(() => _saving = true);
    try {
      // Persist only the provider account shell. AccountService resolves the
      // canonical installment type to AccountGroup.liabilities.
      await AccountService().createAccount(
        name: _nameController.text.trim(),
        type: 'installment',
        currency: _currency,
        icon: 'installment',
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _text(
              context,
              'تعذر إضافة جهة التمويل. حاول مرة أخرى.',
              'Could not add the financing provider. Please try again.',
            ),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = ResponsiveMetrics.of(context);
    final isArabic = _isArabic(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: AppColors.textPrimary),
        title: Text(
          _text(context, 'إضافة جهة تمويل', 'Add Financing Provider'),
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: m.typography.title,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontal = m.spacing(constraints.maxWidth < 420 ? 14 : 20);
            final maxWidth = m.isDesktop ? 760.0 : 620.0;

            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            horizontal,
                            m.space.sm,
                            horizontal,
                            m.space.lg,
                          ),
                          children: [
                            _ProviderTypeBanner(
                              metrics: m,
                              title: _text(
                                context,
                                'جهة تمويل / تقسيط',
                                'Installment / BNPL provider',
                              ),
                              subtitle: _text(
                                context,
                                'تُضاف كجهة تمويل مستقلة، بدون ربطها بحساب بنكي.',
                                'Create an independent provider without linking a bank account.',
                              ),
                            ),
                            SizedBox(height: m.space.lg),
                            _FormPanel(
                              metrics: m,
                              title: _text(context, 'بيانات الجهة', 'Provider details'),
                              child: Column(
                                children: [
                                  WafferlyTextField(
                                    controller: _nameController,
                                    label: _text(context, 'اسم جهة التمويل', 'Provider name'),
                                    hint: _text(context, 'مثال: ValU أو Contact', 'e.g. ValU or Contact'),
                                    textInputAction: TextInputAction.next,
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return _text(
                                          context,
                                          'أدخل اسم جهة التمويل',
                                          'Enter a provider name',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: m.space.md),
                                  DropdownButtonFormField<String>(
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
                                      if (value != null) setState(() => _currency = value);
                                    },
                                  ),
                                  SizedBox(height: m.space.md),
                                  WafferlyTextField(
                                    controller: _notesController,
                                    label: _text(context, 'ملاحظات (اختياري)', 'Notes (optional)'),
                                    hint: _text(
                                      context,
                                      'أي تفاصيل إضافية عن الجهة',
                                      'Additional provider details',
                                    ),
                                    maxLines: 3,
                                    minLines: 2,
                                    textInputAction: TextInputAction.newline,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: m.space.md),
                            _InfoNote(
                              metrics: m,
                              text: _text(
                                context,
                                'إنشاء الجهة لا ينشئ عملية شراء أو مديونية أو أقساط. يمكنك اختيار الجهة لاحقًا عند تسجيل عملية تمويل.',
                                'Creating a provider does not create a purchase, debt balance, or installments. Select it later when recording a financing operation.',
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontal,
                          m.space.sm,
                          horizontal,
                          m.space.md,
                        ),
                        child: WafferlyButton(
                          title: _text(context, 'إنشاء جهة التمويل', 'Create Provider'),
                          icon: Icons.add_rounded,
                          loading: _saving,
                          onPressed: _save,
                          backgroundColor: const Color(0xFF8B5CF6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProviderTypeBanner extends StatelessWidget {
  const _ProviderTypeBanner({
    required this.metrics,
    required this.title,
    required this.subtitle,
  });

  final ResponsiveMetrics metrics;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(metrics.space.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF241B48), Color(0xFF152238)],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(metrics.radius.xl),
        border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: .55)),
      ),
      child: Row(
        children: [
          Container(
            width: metrics.size(52),
            height: metrics.size(52),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withValues(alpha: .18),
              borderRadius: BorderRadius.circular(metrics.radius.lg),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: const Color(0xFFC4A5FF),
              size: metrics.icon.large,
            ),
          ),
          SizedBox(width: metrics.space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: metrics.typography.title,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: metrics.space.xs),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: metrics.typography.caption,
                    height: 1.4,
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

class _FormPanel extends StatelessWidget {
  const _FormPanel({
    required this.metrics,
    required this.title,
    required this.child,
  });

  final ResponsiveMetrics metrics;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(metrics.space.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(metrics.radius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: metrics.typography.title,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: metrics.space.md),
          child,
        ],
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.metrics, required this.text});

  final ResponsiveMetrics metrics;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(metrics.space.md),
      decoration: BoxDecoration(
        color: const Color(0xFF8B5CF6).withValues(alpha: .09),
        borderRadius: BorderRadius.circular(metrics.radius.lg),
        border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: .25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: const Color(0xFFB58BFF), size: metrics.icon.medium),
          SizedBox(width: metrics.space.sm),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: AppColors.textSecondary, fontSize: metrics.typography.body, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
