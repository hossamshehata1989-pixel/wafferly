import 'package:flutter/material.dart';

import '../../core/money/money.dart';
import '../../models/account.dart';
import '../../services/liability_read_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/responsive_metrics.dart';
import '../financing/ongoing_financing_screen.dart';

/// Provider-level landing page. The provider Account remains the shared
/// identity; operation contracts are intentionally not read or written here.
class FinancingProviderDetailsScreen extends StatelessWidget {
  const FinancingProviderDetailsScreen({super.key, required this.accountId});

  final String accountId;

  bool _isArabic(BuildContext context) =>
      Localizations.localeOf(context).languageCode.toLowerCase() == 'ar';

  String _text(BuildContext context, String ar, String en) =>
      _isArabic(context) ? ar : en;

  @override
  Widget build(BuildContext context) {
    final service = LiabilityReadService();
    final metrics = ResponsiveMetrics.of(context);

    return AnimatedBuilder(
      animation: service.listenable,
      builder: (context, _) {
        final account = service.getAccount(accountId);
        if (account == null || account.isArchived) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
            body: Center(
              child: Text(
                _text(context, 'جهة التمويل غير موجودة', 'Financing provider not found'),
                style: const TextStyle(color: AppColors.textPrimary),
              ),
            ),
          );
        }

        final outstanding = service.outstandingFor(accountId);
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: const BackButton(color: AppColors.textPrimary),
            title: Text(
              account.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: metrics.typography.title,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontal = metrics.spacing(constraints.maxWidth < 420 ? 14 : 20);
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: metrics.isDesktop ? 760 : 620),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView(
                            padding: EdgeInsets.fromLTRB(horizontal, metrics.space.sm, horizontal, metrics.space.lg),
                            children: [
                              _ProviderIdentityCard(
                                metrics: metrics,
                                account: account,
                                outstanding: outstanding,
                                isArabic: _isArabic(context),
                              ),
                              SizedBox(height: metrics.space.md),
                              _OperationsEmptyState(
                                metrics: metrics,
                                title: _text(context, 'عمليات جهة التمويل', 'Provider operations'),
                                description: _text(
                                  context,
                                  'ستظهر هنا عمليات التقسيط والشراء الآجل المسجلة تحت هذه الجهة.',
                                  'Installment and deferred-purchase operations recorded under this provider will appear here.',
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(horizontal, metrics.space.sm, horizontal, metrics.space.md),
                          child: SizedBox(
                            width: double.infinity,
                            height: metrics.button.height,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push<void>(
                                  MaterialPageRoute<void>(
                                    builder: (_) => OngoingFinancingScreen(
                                      financingProviderName: account.name,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.add_rounded),
                              label: Text(_text(context, 'إضافة عملية', 'Add operation')),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF7C3AED),
                                foregroundColor: Colors.white,
                                textStyle: TextStyle(fontSize: metrics.typography.title, fontWeight: FontWeight.w800),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(metrics.radius.lg)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _ProviderIdentityCard extends StatelessWidget {
  const _ProviderIdentityCard({
    required this.metrics,
    required this.account,
    required this.outstanding,
    required this.isArabic,
  });

  final ResponsiveMetrics metrics;
  final Account account;
  final Money outstanding;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final amount = outstanding.toDouble();
    return Container(
      padding: EdgeInsets.all(metrics.space.md),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF241B48), Color(0xFF142338)],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(metrics.radius.xl),
        border: Border.all(color: const Color(0xFF8B5CF6).withValues(alpha: .5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: metrics.size(52),
                height: metrics.size(52),
                decoration: BoxDecoration(color: const Color(0xFF8B5CF6).withValues(alpha: .18), borderRadius: BorderRadius.circular(metrics.radius.md)),
                child: Icon(Icons.account_balance_wallet_rounded, color: const Color(0xFFC4A5FF), size: metrics.icon.large),
              ),
              SizedBox(width: metrics.space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(account.name, style: TextStyle(color: Colors.white, fontSize: metrics.typography.title, fontWeight: FontWeight.w900)),
                    SizedBox(height: metrics.space.xs),
                    Text(isArabic ? 'جهة تمويل تقسيط / BNPL' : 'Installment / BNPL provider', style: TextStyle(color: Colors.white60, fontSize: metrics.typography.caption)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: metrics.space.md),
          Divider(color: Colors.white.withValues(alpha: .12), height: 1),
          SizedBox(height: metrics.space.md),
          Row(
            children: [
              Expanded(child: _DetailValue(metrics: metrics, label: isArabic ? 'العملة' : 'Currency', value: account.currency)),
              Container(width: 1, height: metrics.h(38), color: Colors.white.withValues(alpha: .16)),
              Expanded(child: _DetailValue(metrics: metrics, label: isArabic ? 'الرصيد المستحق' : 'Outstanding', value: '${amount.toStringAsFixed(2)} ${account.currency}')),
            ],
          ),
          if ((account.notes ?? '').trim().isNotEmpty) ...[
            SizedBox(height: metrics.space.md),
            Text(account.notes!, style: TextStyle(color: Colors.white70, fontSize: metrics.typography.body, height: 1.4)),
          ],
        ],
      ),
    );
  }
}

class _DetailValue extends StatelessWidget {
  const _DetailValue({required this.metrics, required this.label, required this.value});

  final ResponsiveMetrics metrics;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: metrics.space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.white54, fontSize: metrics.typography.caption)),
          SizedBox(height: metrics.space.xs),
          Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: const Color(0xFFC4A5FF), fontSize: metrics.typography.body, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _OperationsEmptyState extends StatelessWidget {
  const _OperationsEmptyState({required this.metrics, required this.title, required this.description});

  final ResponsiveMetrics metrics;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(metrics.space.lg),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(metrics.radius.xl), border: Border.all(color: AppColors.border)),
      child: Column(
        children: [
          Icon(Icons.receipt_long_outlined, color: const Color(0xFFB58BFF), size: metrics.icon.hero),
          SizedBox(height: metrics.space.md),
          Text(title, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textPrimary, fontSize: metrics.typography.title, fontWeight: FontWeight.w800)),
          SizedBox(height: metrics.space.sm),
          Text(description, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: metrics.typography.body, height: 1.45)),
        ],
      ),
    );
  }
}
