import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../controller/payment_screen_controller.dart';

/// Expandable member deposit/payment card shared by [PaymentScreen] and the
/// Deposits segment of [ExpenseScreen].
class KhataMemberDepositCard extends StatelessWidget {
  final Member member;
  final double grossCost;
  final double paid;
  final double balance;
  final List<Payment> payments;
  final void Function(Payment)? onEdit;
  final void Function(String)? onDelete;

  const KhataMemberDepositCard({
    super.key,
    required this.member,
    required this.grossCost,
    required this.paid,
    required this.balance,
    required this.payments,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: KhataSpace.md,
            vertical: KhataSpace.xs,
          ),
          childrenPadding: EdgeInsets.zero,
          leading: KhataAvatar(name: member.name, radius: 19),
          title: Text(
            member.name,
            style: textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            'Cost ৳${grossCost.toStringAsFixed(2)} · Paid ৳${paid.toStringAsFixed(2)}',
            style: textTheme.bodySmall?.copyWith(color: khata.mutedForeground),
          ),
          trailing: KhataStatusChip(balance: balance),
          children: [
            Divider(color: khata.border, height: 1),
            if (payments.isEmpty)
              Padding(
                padding: const EdgeInsets.all(KhataSpace.lg),
                child: Text(
                  'No deposits recorded for this month.',
                  style: textTheme.bodySmall?.copyWith(
                    color: khata.mutedForeground,
                  ),
                ),
              )
            else
              for (int i = 0; i < payments.length; i++) ...[
                _DepositLineItem(
                  payment: payments[i],
                  onEdit: onEdit,
                  onDelete: onDelete,
                ),
                if (i < payments.length - 1)
                  Divider(
                    color: khata.border,
                    height: 1,
                    indent: KhataSpace.lg,
                    endIndent: KhataSpace.lg,
                  ),
              ],
          ],
        ),
      ),
    );
  }
}

class _DepositLineItem extends StatelessWidget {
  final Payment payment;
  final void Function(Payment)? onEdit;
  final void Function(String)? onDelete;

  const _DepositLineItem({
    required this.payment,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        KhataSpace.lg,
        KhataSpace.sm,
        KhataSpace.xs,
        KhataSpace.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: khata.advanceBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ExcludeSemantics(
              child: Icon(
                Icons.payments_outlined,
                size: 16,
                color: khata.advance,
              ),
            ),
          ),
          const SizedBox(width: KhataSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '৳${payment.amount.toStringAsFixed(2)}',
                  style: context.khataAmountStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: khata.advance,
                  ),
                ),
                if (payment.note.isNotEmpty)
                  Text(
                    payment.note,
                    style: textTheme.bodySmall?.copyWith(
                      color: khata.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          if (onEdit != null)
            KhataIconButton(
              icon: Icons.edit_outlined,
              tooltip: 'Edit payment',
              iconSize: 20,
              onPressed: () => onEdit!(payment),
            ),
          if (onDelete != null)
            KhataIconButton(
              icon: Icons.delete_outline,
              tooltip: 'Delete payment',
              iconSize: 20,
              color: khata.destructiveInk,
              onPressed: () async {
                final confirmed = await showKhataConfirmDialog(
                  context: context,
                  title: 'Delete payment?',
                  message:
                      'Remove this ৳${payment.amount.toStringAsFixed(2)} payment entry?',
                  confirmLabel: 'Delete',
                  isDestructive: true,
                );
                if (confirmed) {
                  onDelete!(payment.id);
                }
              },
            ),
        ],
      ),
    );
  }
}

/// Shared themed Record / Edit Payment modal dialog with inline validation and
/// quick due auto-fill.
Future<void> showKhataPaymentDialog(
  BuildContext context,
  PaymentScreenController controller,
  List<Member> members, {
  Payment? existing,
}) async {
  if (members.isEmpty) {
    AppEasyLoading.showError('Add members first.');
    return;
  }

  await showDialog<void>(
    context: context,
    builder: (_) => _PaymentFormDialog(
      controller: controller,
      members: members,
      existing: existing,
    ),
  );
}

class _PaymentFormDialog extends StatefulWidget {
  final PaymentScreenController controller;
  final List<Member> members;
  final Payment? existing;

  const _PaymentFormDialog({
    required this.controller,
    required this.members,
    this.existing,
  });

  @override
  State<_PaymentFormDialog> createState() => _PaymentFormDialogState();
}

class _PaymentFormDialogState extends State<_PaymentFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedMemberId;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _selectedMemberId =
        existing != null && widget.members.any((m) => m.id == existing.memberId)
        ? existing.memberId
        : widget.members.first.id;
    _amountController = TextEditingController(
      text: existing != null ? existing.amount.toString() : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final existing = widget.existing;
    return AlertDialog(
      title: Text(existing == null ? 'Record Payment' : 'Edit Payment'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedMemberId,
                items: widget.members
                    .map(
                      (member) => DropdownMenuItem<String>(
                        value: member.id,
                        child: Text(member.name),
                      ),
                    )
                    .toList(),
                onChanged: (String? value) =>
                    setState(() => _selectedMemberId = value ?? ''),
                decoration: const InputDecoration(labelText: 'Member'),
              ),
              const SizedBox(height: KhataSpace.md),
              if (existing == null)
                Obx(() {
                  final double balance = widget.controller.balance(
                    _selectedMemberId,
                  );
                  if (balance <= 0.01) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: KhataSpace.sm),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          _amountController.text = balance.toStringAsFixed(2);
                        },
                        icon: const Icon(Icons.auto_fix_high_outlined, size: 16),
                        label: Text(
                          'Fill due: ৳${balance.toStringAsFixed(2)}',
                        ),
                      ),
                    ),
                  );
                }),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (৳)',
                  prefixText: '৳ ',
                ),
                validator: (val) {
                  final parsed = double.tryParse(val?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: KhataSpace.md),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        KhataButton(
          label: 'Save',
          onPressed: () async {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            if (_selectedMemberId.isEmpty) {
              AppEasyLoading.showError('Select a member.');
              return;
            }
            final double amount = double.parse(_amountController.text.trim());
            final payment = Payment(
              id:
                  existing?.id ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              memberId: _selectedMemberId,
              month: existing?.month ?? widget.controller.selectedMonth,
              amount: amount,
              note: _noteController.text.trim(),
              depositDate: existing?.depositDate ?? DateTime.now(),
              createdAt: existing?.createdAt,
            );
            final saved = existing == null
                ? await widget.controller.addPayment(payment)
                : await widget.controller.updatePayment(payment);
            if (saved && context.mounted) {
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}
