import 'package:flutter/material.dart';

import '../../core/money/money.dart';
import '../../models/account.dart';
import '../../services/liability_read_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/responsive_metrics.dart';
import '../accounts/add_financing_provider_screen.dart';
import 'financing_provider_details_screen.dart';

/// Shared provider directory used by both Money You Owe and Manage > Debts.
///
/// Providers are read from the existing canonical liability Account records
/// (`type == installment`). No display fixtures or parallel provider model is
/// used, so a provider created from one entry point appears in the other.
class FinancingProvidersScreen extends StatefulWidget {
  const FinancingProvidersScreen({super.key});

  @override
  State<FinancingProvidersScreen> createState() =>
      _FinancingProvidersScreenState();
}

class _FinancingProvidersScreenState extends State<FinancingProvidersScreen> {
  late final LiabilityReadService _service;

  @override
  void initState() {
    super.initState();
    _service = LiabilityReadService();
  }

  bool _isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode.toLowerCase() == 'ar';

  String _text(BuildContext context, String ar, String en) =>
      _isArabic(context) ? ar : en;

  Future<void> _addProvider() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => const AddFinancingProviderScreen(),
      ),
    );
  }

  void _openProvider(Account account) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => FinancingProviderDetailsScreen(accountId: account.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = ResponsiveMetrics.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(color: scheme.onSurface),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: m.size(42),
              height: m.size(42),
              decoration: BoxDecoration(
                color: const Color(0xFF8B5CF6).withValues(alpha: .15),
                borderRadius: BorderRadius.circular(m.radius.md),
                border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: .45)),
              ),
              child: Icon(Icons.account_balance_wallet_rounded, color: const Color(0xFFB58BFF), size: m.icon.medium),
            ),
            SizedBox(width: m.space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _text(context, 'جهات التمويل', 'Financing Providers'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: scheme.onSurface, fontSize: m.typography.title, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: m.space.xs),
                  Text(
                    _text(context, 'جهات التقسيط وBNPL التي أضفتها', 'Your saved installment and BNPL providers'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: scheme.onSurfaceVariant, fontSize: m.typography.caption),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _text(context, 'إضافة جهة', 'Add provider'),
            onPressed: _addProvider,
            icon: Icon(Icons.add_circle_outline_rounded, color: const Color(0xFFB58BFF), size: m.icon.large),
          ),
          SizedBox(width: m.space.xs),
        ],
      ),
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: _service.listenable,
          builder: (context, _) {
            final model = _service.getCategory(types: const {'installment', 'bnpl'});
            final providers = model.accounts;

            return LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = m.spacing(constraints.maxWidth < 420 ? 12 : 16);
                final columns = constraints.maxWidth >= 900 ? 2 : 1;
                final gap = m.space.sm;

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: m.isDesktop ? 1120 : double.infinity),
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(horizontal, m.h(8), horizontal, m.h(24)),
                      children: [
                        _ProvidersSummaryCard(
                          metrics: m,
                          count: providers.length,
                          title: _text(context, 'إجمالي جهات التمويل', 'Total providers'),
                          subtitle: _text(context, 'تظهر هنا الجهات التي تم إنشاؤها من حسابات الالتزامات.', 'Providers created in Money You Owe appear here.'),
                        ),
                        SizedBox(height: m.space.md),
                        if (providers.isEmpty)
                          _EmptyProvidersState(
                            metrics: m,
                            title: _text(context, 'لا توجد جهات تمويل بعد', 'No financing providers yet'),
                            subtitle: _text(context, 'أضف جهة مثل ValU أو Contact لتظهر هنا وتكون متاحة للاختيار عند تسجيل عملية التقسيط.', 'Add a provider such as ValU or Contact. It will appear here and become available when recording an installment operation.'),
                            buttonLabel: _text(context, 'إضافة جهة تمويل', 'Add financing provider'),
                            onAdd: _addProvider,
                          )
                        else
                          _ProviderGrid(
                            metrics: m,
                            providers: providers,
                            columns: columns,
                            gap: gap,
                            outstandingFor: _service.outstandingFor,
                            onTap: _openProvider,
                            isArabic: _isArabic(context),
                          ),
                        SizedBox(height: m.space.md),
                        OutlinedButton.icon(
                          onPressed: _addProvider,
                          icon: const Icon(Icons.add_rounded),
                          label: Text(_text(context, 'إضافة جهة تمويل أخرى', 'Add another provider')),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFB58BFF),
                            side: BorderSide(color: const Color(0xFF8B5CF6).withValues(alpha: .55)),
                            padding: EdgeInsets.symmetric(vertical: m.space.md),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(m.radius.lg)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ProvidersSummaryCard extends StatelessWidget {
  const _ProvidersSummaryCard({
    required this.metrics,
    required this.count,
    required this.title,
    required this.subtitle,
  });

  final ResponsiveMetrics metrics;
  final int count;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(metrics.space.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF211B45), Color(0xFF102236)],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(metrics.radius.xl),
        border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: .45)),
      ),
      child: Row(
        children: [
          Container(
            width: metrics.size(52),
            height: metrics.size(52),
            decoration: BoxDecoration(color: const Color(0xFF8B5CF6).withValues(alpha: .18), borderRadius: BorderRadius.circular(metrics.radius.lg)),
            child: Icon(Icons.account_balance_wallet_outlined, color: const Color(0xFFB58BFF), size: metrics.icon.large),
          ),
          SizedBox(width: metrics.space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.white, fontSize: metrics.typography.body, fontWeight: FontWeight.w800)),
                SizedBox(height: metrics.space.xs),
                Text(subtitle, style: TextStyle(color: Colors.white60, fontSize: metrics.typography.caption, height: 1.35)),
              ],
            ),
          ),
          SizedBox(width: metrics.space.sm),
          Text('$count', style: TextStyle(color: const Color(0xFFC4A5FF), fontSize: metrics.text(28), fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _ProviderGrid extends StatelessWidget {
  const _ProviderGrid({
    required this.metrics,
    required this.providers,
    required this.columns,
    required this.gap,
    required this.outstandingFor,
    required this.onTap,
    required this.isArabic,
  });

  final ResponsiveMetrics metrics;
  final List<Account> providers;
  final int columns;
  final double gap;
  final Money Function(String accountId) outstandingFor;
  final ValueChanged<Account> onTap;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - (gap * (columns - 1))) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: providers.map((provider) {
            return SizedBox(
              width: itemWidth,
              child: _ProviderCard(
                metrics: metrics,
                account: provider,
                outstanding: outstandingFor(provider.id),
                onTap: () => onTap(provider),
                isArabic: isArabic,
              ),
            );
          }).toList(growable: false),
        );
      },
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({
    required this.metrics,
    required this.account,
    required this.outstanding,
    required this.onTap,
    required this.isArabic,
  });

  final ResponsiveMetrics metrics;
  final Account account;
  final Money outstanding;
  final VoidCallback onTap;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final accent = const Color(0xFFB58BFF);
    final amount = outstanding.toDouble();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(metrics.radius.xl),
        child: Container(
          padding: EdgeInsets.all(metrics.space.md),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(metrics.radius.xl),
            border: Border.all(color: accent.withValues(alpha: .35)),
          ),
          child: Row(
            children: [
              Container(
                width: metrics.size(48),
                height: metrics.size(48),
                decoration: BoxDecoration(color: accent.withValues(alpha: .13), borderRadius: BorderRadius.circular(metrics.radius.md)),
                child: Icon(Icons.calendar_month_rounded, color: accent, size: metrics.icon.large),
              ),
              SizedBox(width: metrics.space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(account.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.textPrimary, fontSize: metrics.typography.title, fontWeight: FontWeight.w800)),
                    SizedBox(height: metrics.space.xs),
                    Text(isArabic ? 'تقسيط / اشترِ الآن وادفع لاحقًا' : 'Installments / BNPL', style: TextStyle(color: AppColors.textSecondary, fontSize: metrics.typography.caption)),
                    SizedBox(height: metrics.space.sm),
                    Text(
                      amount > 0
                          ? '${amount.toStringAsFixed(2)} ${account.currency}'
                          : (isArabic ? 'لا توجد مديونية مسجلة' : 'No outstanding balance recorded'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: amount > 0 ? AppColors.textPrimary : AppColors.textSecondary, fontSize: metrics.typography.body, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              SizedBox(width: metrics.space.xs),
              Icon(Icons.chevron_right_rounded, color: accent, size: metrics.icon.medium),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyProvidersState extends StatelessWidget {
  const _EmptyProvidersState({
    required this.metrics,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onAdd,
  });

  final ResponsiveMetrics metrics;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(metrics.space.lg),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(metrics.radius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.account_balance_wallet_outlined, color: const Color(0xFFB58BFF), size: metrics.icon.hero),
          SizedBox(height: metrics.space.md),
          Text(title, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textPrimary, fontSize: metrics.typography.title, fontWeight: FontWeight.w800)),
          SizedBox(height: metrics.space.sm),
          Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: metrics.typography.body, height: 1.4)),
          SizedBox(height: metrics.space.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: Text(buttonLabel),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                minimumSize: Size(0, metrics.button.height),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(metrics.radius.lg)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
