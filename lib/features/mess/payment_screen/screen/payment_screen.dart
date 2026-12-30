import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text('Payments — ${controller.monthLabel}')),
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          final canManage = controller.canManageDeposits;
          final isLoading = controller.isLoadingDeposits;
          final syncError = controller.depositsError;
          final memberList = controller.members;
          final double totalPaid = controller.totalPaid;
          final double totalExpenses = controller.totalExpenses;
          final double netDue = controller.netDue();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  KhataSpace.sm,
                  gutter,
                  KhataSpace.sm,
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
                    _PaymentSummaryRow(
                      totalExpenses: totalExpenses,
                      totalPaid: totalPaid,
                      netDue: netDue,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: memberList.isEmpty
                    ? const KhataEmptyState(
                        icon: Icons.payments_outlined,
                        title: 'No members yet',
                        message: 'Add members from Menu before recording payments.',
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          KhataSpace.xs,
                          gutter,
                          KhataSpace.xl,
                        ),
                        itemCount: memberList.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: KhataSpace.sm),
                        itemBuilder: (_, int index) {
                          final member = memberList[index];
                          return KhataMemberDepositCard(
                            key: ValueKey(member.id),
                            member: member,
                            grossCost: controller.grossCost(member.id),
                            paid: controller.paid(member.id),
                            balance: controller.balance(member.id),
                            payments: controller.paymentsFor(member.id),
                            onEdit: canManage
                                ? (payment) => showKhataPaymentDialog(
                                    context,
                                    controller,
                                    memberList,
                                    existing: payment,
                                  )
                                : null,
                            onDelete:
                                canManage ? controller.deletePayment : null,
                          );
                        },
                      ),
              ),
              if (canManage && memberList.isNotEmpty)
                KhataDockedActionBar(
                  child: KhataButton.primary(
                    label: 'Add Payment',
                    icon: Icons.add_rounded,
                    onPressed: () => showKhataPaymentDialog(
                      context,
                      controller,
                      memberList,
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _PaymentSummaryRow extends StatelessWidget {
  final double totalExpenses;
  final double totalPaid;
  final double netDue;

  const _PaymentSummaryRow({
    required this.totalExpenses,
    required this.totalPaid,
    required this.netDue,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final bool isDue = netDue > 0.01;

    return KhataCard(
      color: khata.muted,
      elevated: false,
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.lg,
        vertical: KhataSpace.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: _CompactMetric(
              label: 'Expenses',
              value: '৳${totalExpenses.toStringAsFixed(0)}',
              color: khata.foreground,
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
              label: 'Paid',
              value: '৳${totalPaid.toStringAsFixed(0)}',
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
              label: isDue ? 'Net Due' : 'Advance',
              value: '৳${netDue.abs().toStringAsFixed(0)}',
              color: isDue ? khata.due : khata.advance,
            ),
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
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
