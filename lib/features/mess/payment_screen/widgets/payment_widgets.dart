import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../data/repositories/deposit_repository.dart';
import '../controller/payment_screen_controller.dart';

/// Expandable member collection row with inline paid-vs-cost coverage bar and
/// 1-tap quick deposit trigger for managers. Designed to sit flush inside a
/// [KhataLedgerSheet] (or standalone when `framed: true`).
class KhataMemberDepositCard extends StatefulWidget {
  final Member member;
  final double grossCost;
  final double paid;
  final double balance;
  final List<Payment> payments;
  final void Function(Payment)? onEdit;
  final void Function(String)? onDelete;
  final VoidCallback? onQuickDeposit;
  final bool framed;
  final String currencySymbol;

  const KhataMemberDepositCard({
    super.key,
    required this.member,
    required this.grossCost,
    required this.paid,
    required this.balance,
    required this.payments,
    this.onEdit,
    this.onDelete,
    this.onQuickDeposit,
    this.framed = false,
    this.currencySymbol = '৳',
  });

  @override
  State<KhataMemberDepositCard> createState() => _KhataMemberDepositCardState();
}

class _KhataMemberDepositCardState extends State<KhataMemberDepositCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final bool hasDue = widget.balance > 0.01;
    final bool isAdvance = widget.balance < -0.01;
    final double coverage = widget.grossCost > 0
        ? (widget.paid / widget.grossCost).clamp(0.0, 1.0)
        : (widget.paid > 0 ? 1.0 : 0.0);
    final formattedPaid = KhataFormatters.formatFixed(widget.paid, locale);
    final formattedCost = KhataFormatters.formatFixed(widget.grossCost, locale);
    final formattedCount = KhataFormatters.formatInt(
      widget.payments.length,
      locale,
    );

    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          splashColor: khata.advance.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: KhataSpace.lg,
              vertical: KhataSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    KhataAvatar(
                      name: widget.member.name,
                      radius: 19,
                      tone: hasDue
                          ? KhataBadgeTone.due
                          : isAdvance
                          ? KhataBadgeTone.advance
                          : KhataBadgeTone.neutral,
                    ),
                    const SizedBox(width: KhataSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.member.name,
                            style: textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.payments.length == 1
                                ? l10n.paidOfEntriesSingle(
                                    widget.currencySymbol,
                                    formattedPaid,
                                    formattedCost,
                                    formattedCount,
                                  )
                                : l10n.paidOfEntriesPlural(
                                    widget.currencySymbol,
                                    formattedPaid,
                                    formattedCost,
                                    formattedCount,
                                  ),
                            style: textTheme.bodySmall?.copyWith(
                              color: khata.mutedForeground,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    KhataStatusChip(
                      balance: widget.balance,
                      currencySymbol: widget.currencySymbol,
                    ),
                    const SizedBox(width: 4),
                    ExcludeSemantics(
                      child: Icon(
                        _expanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: khata.mutedForeground,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KhataSpace.sm),
                Row(
                  children: [
                    Expanded(
                      child: KhataProportionBar(
                        fraction: coverage,
                        fillColor: hasDue ? khata.due : khata.advance,
                        trackColor: khata.muted,
                        height: 5,
                      ),
                    ),
                    if (widget.onQuickDeposit != null && hasDue) ...[
                      const SizedBox(width: KhataSpace.md),
                      Material(
                        color: khata.advanceBg,
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: khata.advance.withValues(alpha: 0.3),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: widget.onQuickDeposit,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            child: Text(
                              l10n.quickCollect,
                              style: textTheme.labelSmall?.copyWith(
                                color: khata.advance,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Container(
            color: khata.muted.withValues(alpha: khata.isDark ? 0.5 : 0.65),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Divider(color: khata.border, height: 1),
                if (widget.payments.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: KhataSpace.lg,
                      vertical: KhataSpace.md,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.noDepositsForMonth,
                            style: textTheme.bodySmall?.copyWith(
                              color: khata.mutedForeground,
                            ),
                          ),
                        ),
                        if (widget.onQuickDeposit != null)
                          TextButton(
                            onPressed: widget.onQuickDeposit,
                            child: Text(l10n.add),
                          ),
                      ],
                    ),
                  )
                else
                  for (int i = 0; i < widget.payments.length; i++) ...[
                    _DepositLineItem(
                      currencySymbol: widget.currencySymbol,
                      payment: widget.payments[i],
                      onEdit: widget.onEdit,
                      onDelete: widget.onDelete,
                    ),
                    if (i < widget.payments.length - 1)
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
      ],
    );

    if (widget.framed) {
      return KhataCard(padding: EdgeInsets.zero, child: content);
    }
    return content;
  }
}

class _DepositLineItem extends StatelessWidget {
  final String currencySymbol;
  final Payment payment;
  final void Function(Payment)? onEdit;
  final void Function(String)? onDelete;

  const _DepositLineItem({
    required this.currencySymbol,
    required this.payment,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final dateText = KhataFormatters.formatDateShort(payment.date, locale);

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
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: khata.advanceBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ExcludeSemantics(
              child: Icon(
                Icons.south_west_rounded,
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
                  '+${KhataFormatters.formatCurrency(payment.amount, currencySymbol, locale, fractionDigits: 2)}',
                  style: context.khataAmountStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: khata.advance,
                  ),
                ),
                Text(
                  payment.note.isNotEmpty
                      ? '$dateText · ${payment.note}'
                      : dateText,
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
              tooltip: l10n.editPaymentTooltip,
              iconSize: 20,
              onPressed: () => onEdit!(payment),
            ),
          if (onDelete != null)
            KhataIconButton(
              icon: Icons.delete_outline,
              tooltip: l10n.deletePaymentTooltip,
              iconSize: 20,
              color: khata.destructiveInk,
              onPressed: () async {
                final confirmed = await showKhataConfirmDialog(
                  context: context,
                  title: l10n.deletePaymentTitle,
                  message: l10n.deletePaymentMessage(
                    currencySymbol,
                    KhataFormatters.formatFixed(
                      payment.amount,
                      locale,
                      fractionDigits: 2,
                    ),
                  ),
                  confirmLabel: l10n.delete,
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

/// Shared themed Record / Edit Deposit bottom sheet with 1-tap member chips,
/// quick additive amount presets, and instant due auto-fill.
Future<void> showKhataPaymentDialog(
  BuildContext context,
  PaymentScreenController controller,
  List<Member> members, {
  Payment? existing,
  String? initialMemberId,
  bool prefillDue = false,
}) async {
  if (members.isEmpty) {
    AppEasyLoading.showError(context.l10n.validationAddMembersFirst);
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PaymentFormSheet(
      controller: controller,
      members: members,
      existing: existing,
      initialMemberId: initialMemberId,
      prefillDue: prefillDue,
    ),
  );
}

class _PaymentFormSheet extends StatefulWidget {
  final PaymentScreenController controller;
  final List<Member> members;
  final Payment? existing;
  final String? initialMemberId;
  final bool prefillDue;

  const _PaymentFormSheet({
    required this.controller,
    required this.members,
    this.existing,
    this.initialMemberId,
    this.prefillDue = false,
  });

  @override
  State<_PaymentFormSheet> createState() => _PaymentFormSheetState();
}

class _PaymentFormSheetState extends State<_PaymentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedMemberId;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null &&
        widget.members.any((m) => m.id == existing.memberId)) {
      _selectedMemberId = existing.memberId;
    } else if (widget.initialMemberId != null &&
        widget.members.any((m) => m.id == widget.initialMemberId)) {
      _selectedMemberId = widget.initialMemberId!;
    } else {
      _selectedMemberId = widget.members.first.id;
    }

    String initialAmount = '';
    if (existing != null) {
      initialAmount = existing.amount.toString();
    } else if (widget.prefillDue) {
      final due = widget.controller.balance(_selectedMemberId);
      if (due > 0.01) {
        initialAmount = due.toStringAsFixed(2);
      }
    }

    _amountController = TextEditingController(text: initialAmount);
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _addPreset(double delta) {
    final current = double.tryParse(_amountController.text.trim()) ?? 0;
    final next = current + delta;
    _amountController.text = next == next.truncateToDouble()
        ? next.toInt().toString()
        : next.toStringAsFixed(2);
  }

  DateTime _resolveNewDepositDate() {
    final now = DateTime.now();
    final currentMonthKey = DateFormat('yyyy-MM').format(now);
    final selectedMonth = widget.controller.selectedMonth;
    if (selectedMonth == currentMonthKey || selectedMonth.length != 7) {
      return now;
    }
    final parts = selectedMonth.split('-');
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) {
      return now;
    }
    final lastDay = DateTime(year, month + 1, 0, 12);
    return now.isAfter(lastDay) ? lastDay : DateTime(year, month, 1, 12);
  }

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final existing = widget.existing;
    final symbol = widget.controller.currencySymbol;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 4,
          bottom: MediaQuery.viewInsetsOf(context).bottom + KhataSpace.lg,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KhataSheetHeader(
                  title: existing == null
                      ? l10n.recordDeposit
                      : l10n.editDepositTitle,
                  subtitle: l10n.depositSheetSubtitle,
                ),
                const SizedBox(height: KhataSpace.lg),

                // Member picker (1-tap chips for <= 8 members)
                Text(
                  l10n.memberLabelUpper,
                  style: textTheme.labelSmall?.copyWith(
                    color: khata.mutedForeground,
                    letterSpacing: context.isBangla ? 0 : 0.8,
                  ),
                ),
                const SizedBox(height: KhataSpace.sm),
                if (widget.members.length <= 8)
                  Wrap(
                    spacing: KhataSpace.sm,
                    runSpacing: KhataSpace.sm,
                    children: [
                      for (final member in widget.members)
                        KhataFilterPill(
                          label: member.name,
                          selected: _selectedMemberId == member.id,
                          activeColor: khata.advance,
                          activeBg: khata.advanceBg,
                          onTap: () =>
                              setState(() => _selectedMemberId = member.id),
                        ),
                    ],
                  )
                else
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
                    decoration: InputDecoration(labelText: l10n.memberLabel),
                  ),

                const SizedBox(height: KhataSpace.lg),

                // Hero Amount Input
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: context.khataAmountStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: khata.advance,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.amountWithCurrency(symbol),
                    prefixText: '$symbol ',
                    prefixStyle: context.khataAmountStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: khata.advance,
                    ),
                  ),
                  validator: (val) {
                    final parsed = double.tryParse(val?.trim() ?? '');
                    if (parsed == null ||
                        !parsed.isFinite ||
                        parsed <= 0 ||
                        parsed > DepositRepository.maxAllowedAmount) {
                      return l10n.validationValidAmount;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: KhataSpace.sm),

                // Quick Fill Due + Additive Amount Presets
                Wrap(
                  spacing: KhataSpace.sm,
                  runSpacing: KhataSpace.sm,
                  children: [
                    if (existing == null)
                      Obx(() {
                        final double due = widget.controller.balance(
                          _selectedMemberId,
                        );
                        if (due <= 0.01) return const SizedBox.shrink();
                        return KhataFilterPill(
                          label: l10n.fillDueLabel(
                            symbol,
                            KhataFormatters.formatFixed(
                              due,
                              locale,
                              fractionDigits: 2,
                            ),
                          ),
                          selected: true,
                          activeColor: khata.due,
                          activeBg: khata.dueBg,
                          onTap: () {
                            _amountController.text = due.toStringAsFixed(2);
                          },
                        );
                      }),
                    for (final preset in const [500.0, 1000.0, 2000.0])
                      KhataFilterPill(
                        label:
                            '+${KhataFormatters.formatCurrency(preset.toInt(), symbol, locale)}',
                        selected: false,
                        onTap: () => _addPreset(preset),
                      ),
                  ],
                ),

                const SizedBox(height: KhataSpace.md),

                TextFormField(
                  controller: _noteController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.noteOptionalLabel,
                    hintText: l10n.depositNoteHint,
                  ),
                ),

                const SizedBox(height: KhataSpace.xl),

                Obx(() {
                  final saving = widget.controller.isSaving.value;
                  return Row(
                    children: [
                      Expanded(
                        child: KhataButton.secondary(
                          label: l10n.cancel,
                          onPressed: saving
                              ? null
                              : () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: KhataSpace.md),
                      Expanded(
                        flex: 2,
                        child: KhataButton.primary(
                          label: existing == null
                              ? l10n.saveDeposit
                              : l10n.updateDeposit,
                          icon: Icons.check_rounded,
                          fullWidth: false,
                          isLoading: saving,
                          onPressed: saving
                              ? null
                              : () async {
                                  if (!(_formKey.currentState?.validate() ??
                                      false)) {
                                    return;
                                  }
                                  if (_selectedMemberId.isEmpty) {
                                    AppEasyLoading.showError(
                                      l10n.validationSelectMember,
                                    );
                                    return;
                                  }
                                  final double amount = double.parse(
                                    _amountController.text.trim(),
                                  );
                                  final payment = Payment(
                                    id:
                                        existing?.id ??
                                        (widget
                                                .controller
                                                .isUsingFirestoreDeposits
                                            ? ''
                                            : DateTime.now()
                                                  .microsecondsSinceEpoch
                                                  .toString()),
                                    memberId: _selectedMemberId,
                                    month:
                                        existing?.month ??
                                        widget.controller.selectedMonth,
                                    amount: amount,
                                    note: _noteController.text.trim(),
                                    depositDate:
                                        existing?.depositDate ??
                                        _resolveNewDepositDate(),
                                    createdAt: existing?.createdAt,
                                  );
                                  final saved = existing == null
                                      ? await widget.controller.addPayment(
                                          payment,
                                        )
                                      : await widget.controller.updatePayment(
                                          payment,
                                        );
                                  if (saved && context.mounted) {
                                    Navigator.pop(context);
                                  }
                                },
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
