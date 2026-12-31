import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../controller/payment_screen_controller.dart';
import '../widgets/payment_widgets.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PaymentScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(l10n.paymentsMonthTitle(controller.monthLabel))),
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          final canManage = controller.canManageDeposits;
          final currency = controller.currencySymbol;
          final isLoading = controller.isLoadingDeposits;
          final syncError = controller.depositsError;
          final memberList = controller.members;
          final double totalPaid = controller.totalPaid;
          final double totalExpenses = controller.totalExpenses;
          final double netDue = controller.netDue();
          final double coverage = totalExpenses > 0
              ? (totalPaid / totalExpenses).clamp(0.0, 1.0)
              : (totalPaid > 0 ? 1.0 : 0.0);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  KhataSpace.sm,
                  gutter,
                  KhataSpace.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KhataSyncBanner(
                      isLoading: isLoading,
                      errorMessage: syncError,
                      onRetry: controller.retrySync,
                      margin: const EdgeInsets.only(bottom: KhataSpace.md),
                    ),
                    _CollectionHeaderPanel(
                      currencySymbol: currency,
                      totalExpenses: totalExpenses,
                      totalPaid: totalPaid,
                      netDue: netDue,
                      coverage: coverage,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: memberList.isEmpty
                    ? KhataEmptyState(
                        icon: Icons.payments_outlined,
                        title: l10n.noMembersYet,
                        message: l10n.noMembersPaymentsMessage,
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          0,
                          gutter,
                          KhataSpace.xl,
                        ),
                        children: [
                          KhataLedgerSheet(
                            dividerIndent: 0,
                            dividerEndIndent: 0,
                            children: [
                              for (final member in memberList)
                                KhataMemberDepositCard(
                                  key: ValueKey(member.id),
                                  currencySymbol: currency,
                                  member: member,
                                  grossCost: controller.grossCost(member.id),
                                  paid: controller.paid(member.id),
                                  balance: controller.balance(member.id),
                                  payments: controller.paymentsFor(member.id),
                                  onQuickDeposit: canManage
                                      ? () => showKhataPaymentDialog(
                                          context,
                                          controller,
                                          memberList,
                                          initialMemberId: member.id,
                                          prefillDue: true,
                                        )
                                      : null,
                                  onEdit: canManage
                                      ? (payment) => showKhataPaymentDialog(
                                          context,
                                          controller,
                                          memberList,
                                          existing: payment,
                                        )
                                      : null,
                                  onDelete: canManage
                                      ? controller.deletePayment
                                      : null,
                                ),
                            ],
                          ),
                        ],
                      ),
              ),
              if (canManage && memberList.isNotEmpty)
                KhataDockedActionBar(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.collected,
                              style: context.khataText.labelSmall?.copyWith(
                                color: khata.mutedForeground,
                                letterSpacing: 0,
                              ),
                            ),
                            Text(
                              KhataFormatters.formatCurrency(
                                totalPaid,
                                currency,
                                locale,
                                fractionDigits: 2,
                              ),
                              style: context.khataAmountStyle(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w800,
                                color: khata.advance,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: KhataSpace.md),
                      KhataButton.primary(
                        label: l10n.addPayment,
                        icon: Icons.add_rounded,
                        fullWidth: false,
                        onPressed: () => showKhataPaymentDialog(
                          context,
                          controller,
                          memberList,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _CollectionHeaderPanel extends StatelessWidget {
  final String currencySymbol;
  final double totalExpenses;
  final double totalPaid;
  final double netDue;
  final double coverage;

  const _CollectionHeaderPanel({
    required this.currencySymbol,
    required this.totalExpenses,
    required this.totalPaid,
    required this.netDue,
    required this.coverage,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final bool isDue = netDue > 0.01;

    return KhataCard(
      color: khata.card,
      elevated: false,
      padding: const EdgeInsets.all(KhataSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _CompactMetric(
                  label: l10n.expensesLabel,
                  value: KhataFormatters.formatCurrency(
                    totalExpenses,
                    currencySymbol,
                    locale,
                  ),
                  color: khata.expense,
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: khata.border,
                margin: const EdgeInsets.symmetric(horizontal: KhataSpace.sm),
              ),
              Expanded(
                child: _CompactMetric(
                  label: l10n.paidLabel,
                  value: KhataFormatters.formatCurrency(
                    totalPaid,
                    currencySymbol,
                    locale,
                  ),
                  color: khata.advance,
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: khata.border,
                margin: const EdgeInsets.symmetric(horizontal: KhataSpace.sm),
              ),
              Expanded(
                child: _CompactMetric(
                  label: isDue ? l10n.netDueLabel : l10n.surplus,
                  value: KhataFormatters.formatCurrency(
                    netDue.abs(),
                    currencySymbol,
                    locale,
                  ),
                  color: isDue ? khata.due : khata.advance,
                ),
              ),
            ],
          ),
          const SizedBox(height: KhataSpace.md),
          KhataProportionBar(
            fraction: coverage,
            fillColor: isDue ? khata.due : khata.advance,
            trackColor: khata.muted,
            height: 6,
          ),
        ],
      ),
    );
  }
}

class _CompactMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _CompactMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.khataText.labelSmall?.copyWith(
            color: khata.mutedForeground,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.khataAmountStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
