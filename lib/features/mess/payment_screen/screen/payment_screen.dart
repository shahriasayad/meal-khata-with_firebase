// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/mess_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../controller/payment_screen_controller.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PaymentScreenController.instance;

    return Obx(() {
      final canManage = controller.canManageDeposits;
      final isLoading = controller.isLoadingDeposits;
      final syncError = controller.depositsError;
      final memberList = controller.members;
      final double totalPaid = controller.totalPaid;
      final double totalExpenses = controller.totalExpenses;
      final double netDue = controller.netDue();

      return Scaffold(
        appBar: AppBar(title: Text('Payments — ${controller.monthLabel}')),
        floatingActionButton: (!canManage || memberList.isEmpty)
            ? null
            : FloatingActionButton.extended(
                heroTag: 'pay_fab',
                onPressed: () =>
                    _showPaymentDialog(context, controller, memberList),
                icon: const Icon(Icons.add),
                label: const Text('Add Payment'),
              ),
        body: Column(
          children: [
            if (isLoading) const LinearProgressIndicator(minHeight: 2),
            if (syncError != null)
              Container(
                width: double.infinity,
                color: Colors.red.withValues(alpha: 0.10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 18,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        syncError,
                        style: const TextStyle(fontSize: 12, color: Colors.red),
                      ),
                    ),
                    TextButton(
                      onPressed: controller.retrySync,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            Container(
              color: AppColors.primary.withOpacity(0.08),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  PayStat(
                    label: 'Total Expenses',
                    value: '৳${totalExpenses.toStringAsFixed(2)}',
                    color: Colors.red,
                  ),
                  const SizedBox(width: 12),
                  PayStat(
                    label: 'Total Paid',
                    value: '৳${totalPaid.toStringAsFixed(2)}',
                    color: Colors.teal,
                  ),
                  const SizedBox(width: 12),
                  PayStat(
                    label: netDue > 0 ? 'Due' : 'Advance',
                    value: '৳${netDue.abs().toStringAsFixed(2)}',
                    color: netDue > 0.01 ? Colors.orange : Colors.green,
                  ),
                ],
              ),
            ),
            Expanded(
              child: memberList.isEmpty
                  ? const AppEmptyHint(
                      message: 'Add members in Settings first.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                      itemCount: memberList.length,
                      itemBuilder: (_, int index) {
                        final member = memberList[index];
                        final gross = controller.grossCost(member.id);
                        final paid = controller.paid(member.id);
                        final balance = controller.balance(member.id);
                        final memberPayments = controller.paymentsFor(
                          member.id,
                        );

                        return MemberPaymentTile(
                          member: member,
                          grossCost: gross,
                          paid: paid,
                          balance: balance,
                          payments: memberPayments,
                          onEdit: canManage
                              ? (payment) => _showPaymentDialog(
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
          ],
        ),
      );
    });
  }

  Future<void> _showPaymentDialog(
    BuildContext context,
    PaymentScreenController controller,
    List<Member> members, {
    Payment? existing,
  }) async {
    String selectedMemberId =
        existing != null && members.any((m) => m.id == existing.memberId)
        ? existing.memberId
        : members.first.id;
    final TextEditingController amountController = TextEditingController(
      text: existing != null ? existing.amount.toString() : '',
    );
    final TextEditingController noteController = TextEditingController(
      text: existing?.note ?? '',
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Record Payment' : 'Edit Payment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedMemberId,
                  items: members
                      .map(
                        (member) => DropdownMenuItem<String>(
                          value: member.id,
                          child: Text(member.name),
                        ),
                      )
                      .toList(),
                  onChanged: (String? value) =>
                      setState(() => selectedMemberId = value ?? ''),
                  decoration: const InputDecoration(labelText: 'Member'),
                ),
                const SizedBox(height: 12),
                if (existing == null)
                  Obx(() {
                    final double balance = controller.balance(selectedMemberId);
                    if (balance <= 0) return const SizedBox.shrink();
                    return Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          amountController.text = balance.toStringAsFixed(2);
                        },
                        icon: const Icon(Icons.auto_fix_high, size: 16),
                        label: Text('Fill due: ৳${balance.toStringAsFixed(2)}'),
                      ),
                    );
                  }),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount (৳)',
                    prefixText: '৳ ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Note (optional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final double? amount = double.tryParse(
                  amountController.text.trim(),
                );
                if (selectedMemberId.isEmpty) {
                  AppEasyLoading.showError('Select a member.');
                  return;
                }
                if (amount == null || amount <= 0) {
                  AppEasyLoading.showError('Enter a valid amount.');
                  return;
                }
                final payment = Payment(
                  id:
                      existing?.id ??
                      DateTime.now().millisecondsSinceEpoch.toString(),
                  memberId: selectedMemberId,
                  month: existing?.month ?? controller.selectedMonth,
                  amount: amount,
                  note: noteController.text.trim(),
                  depositDate: existing?.depositDate ?? DateTime.now(),
                  createdAt: existing?.createdAt,
                );
                final saved = existing == null
                    ? await controller.addPayment(payment)
                    : await controller.updatePayment(payment);
                if (saved && ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    amountController.dispose();
    noteController.dispose();
  }
}
