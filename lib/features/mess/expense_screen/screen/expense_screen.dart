import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../../payment_screen/controller/payment_screen_controller.dart';
import '../../payment_screen/widgets/payment_widgets.dart';
import '../controller/expense_screen_controller.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ExpenseScreenController.instance;
    final paymentController = PaymentScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(controller.monthLabel)),
      ),
      body: KhataConstrainedBody(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                KhataSpace.sm,
                gutter,
                KhataSpace.sm,
              ),
              child: Obx(
                () => SegmentedButton<int>(
                  segments: const [
                    ButtonSegment<int>(
                      value: 0,
                      label: Text('Spending'),
                      icon: Icon(Icons.receipt_long_outlined),
                    ),
                    ButtonSegment<int>(
                      value: 1,
                      label: Text('Deposits'),
                      icon: Icon(Icons.payments_outlined),
                    ),
                  ],
                  selected: {controller.activeSegment.value},
                  onSelectionChanged: (selected) {
                    if (selected.isNotEmpty) {
                      controller.setSegment(selected.first);
                    }
                  },
                ),
              ),
            ),
            Expanded(
              child: Obx(
                () => controller.activeSegment.value == 0
                    ? _SpendingSegment(controller: controller, gutter: gutter)
                    : _DepositsSegment(
                        controller: paymentController,
                        gutter: gutter,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpendingSegment extends StatelessWidget {
  final ExpenseScreenController controller;
  final double gutter;

  const _SpendingSegment({required this.controller, required this.gutter});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final canManage = controller.canManageExpenses;
      final isLoading = controller.isLoadingExpenses;
      final syncError = controller.expensesError;
      final List<Expense> list = controller.sortedMonthExpenses;
      final double total = controller.totalExpenses;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KhataSyncBanner(
                  isLoading: isLoading,
                  errorMessage: syncError,
                  onRetry: controller.retrySync,
                  margin: const EdgeInsets.only(bottom: KhataSpace.md),
                ),
                KhataSummaryStrip(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Total Expenses',
                  value: '৳${total.toStringAsFixed(2)}',
                ),
              ],
            ),
          ),
          const SizedBox(height: KhataSpace.sm),
          Expanded(
            child: list.isEmpty
                ? const KhataEmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No expenses this month',
                    message:
                        'Bazaar bills and kitchen expenses recorded for this month will appear here.',
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      KhataSpace.xs,
                      gutter,
                      KhataSpace.xl,
                    ),
                    itemCount: list.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: KhataSpace.sm),
                    itemBuilder: (_, int index) {
                      final expense = list[index];
                      return _ExpenseLedgerRow(
                        key: ValueKey(expense.id),
                        expense: expense,
                        memberName: expense.memberId.isNotEmpty
                            ? controller.getMemberName(expense.memberId)
                            : '',
                        canManage: canManage,
                        onEdit: () => controller.showExpenseDialog(
                          context,
                          existing: expense,
                        ),
                        onDelete: () async {
                          final confirmed = await showKhataConfirmDialog(
                            context: context,
                            title: 'Delete expense?',
                            message:
                                'Remove "${expense.category}" (৳${expense.amount.toStringAsFixed(2)}) from this month?',
                            confirmLabel: 'Delete',
                            isDestructive: true,
                          );
                          if (confirmed) {
                            await controller.deleteExpense(expense.id);
                          }
                        },
                      );
                    },
                  ),
          ),
          if (canManage)
            KhataDockedActionBar(
              child: KhataButton.primary(
                label: 'Add',
                icon: Icons.add_rounded,
                onPressed: () => controller.showExpenseDialog(context),
              ),
            ),
        ],
      );
    });
  }
}

class _ExpenseLedgerRow extends StatelessWidget {
  final Expense expense;
  final String memberName;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ExpenseLedgerRow({
    super.key,
    required this.expense,
    required this.memberName,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final subtitle = memberName.isNotEmpty
        ? '${expense.date} · $memberName'
        : expense.date;

    return KhataEntryRow(
      icon: Icons.receipt_long_outlined,
      title: expense.category,
      subtitle: subtitle,
      amount: '৳${expense.amount.toStringAsFixed(2)}',
      trailingActions: canManage
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KhataIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit expense',
                  iconSize: 20,
                  onPressed: onEdit,
                ),
                KhataIconButton(
                  icon: Icons.delete_outline,
                  tooltip: 'Delete expense',
                  iconSize: 20,
                  color: khata.destructiveInk,
                  onPressed: onDelete,
                ),
              ],
            )
          : null,
    );
  }
}

class _DepositsSegment extends StatelessWidget {
  final PaymentScreenController controller;
  final double gutter;

  const _DepositsSegment({required this.controller, required this.gutter});

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;

    return Obx(() {
      final canManage = controller.canManageDeposits;
      final isLoading = controller.isLoadingDeposits;
      final syncError = controller.depositsError;
      final memberList = controller.members;
      final double totalPaid = controller.totalPaid;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KhataSyncBanner(
                  isLoading: isLoading,
                  errorMessage: syncError,
                  onRetry: controller.retrySync,
                  margin: const EdgeInsets.only(bottom: KhataSpace.md),
                ),
                KhataSummaryStrip(
                  icon: Icons.payments_outlined,
                  label: 'Total Deposits',
                  value: '৳${totalPaid.toStringAsFixed(2)}',
                  valueColor: khata.advance,
                ),
              ],
            ),
          ),
          const SizedBox(height: KhataSpace.sm),
          Expanded(
            child: memberList.isEmpty
                ? const KhataEmptyState(
                    icon: Icons.payments_outlined,
                    title: 'No members yet',
                    message: 'Add members from Menu before recording deposits.',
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
                        onDelete: canManage ? controller.deletePayment : null,
                      );
                    },
                  ),
          ),
          if (canManage && memberList.isNotEmpty)
            KhataDockedActionBar(
              child: KhataButton.primary(
                label: 'Add Deposit',
                icon: Icons.add_rounded,
                onPressed: () =>
                    showKhataPaymentDialog(context, controller, memberList),
              ),
            ),
        ],
      );
    });
  }
}
