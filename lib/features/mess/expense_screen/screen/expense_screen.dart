import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Unified Cashflow Header & Dual-Flow Interactive Switcher Deck
          Obx(() {
            final activeSegment = controller.activeSegment.value;
            final totalExpenses = controller.totalExpenses;
            final totalPaid = controller.totalPaid;
            final remaining = controller.remainingBalance;
            final expenseCount = controller.monthExpenses.length;

            return _CashflowHeaderDeck(
              monthLabel: controller.monthLabel,
              currencySymbol: controller.currencySymbol,
              activeSegment: activeSegment,
              totalExpenses: totalExpenses,
              totalPaid: totalPaid,
              remainingBalance: remaining,
              expenseCount: expenseCount,
              onPrevMonth: controller.prevMonth,
              onNextMonth: controller.nextMonth,
              onSelectSegment: controller.setSegment,
            );
          }),

          // 2. Active Flow Workspace (Spending Timeline OR Deposits Collection Ledger)
          Expanded(
            child: KhataConstrainedBody(
              child: Obx(
                () => controller.activeSegment.value == 0
                    ? _SpendingTimelineView(
                        controller: controller,
                        gutter: gutter,
                      )
                    : _DepositsCollectionView(
                        controller: paymentController,
                        gutter: gutter,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive Split-Flow Switcher Deck: two live KPI tabs (Spending Outflow in
/// Cobalt vs Deposits Inflow in Emerald) plus a live net cashflow strip.
class _CashflowHeaderDeck extends StatelessWidget {
  final String monthLabel;
  final String currencySymbol;
  final int activeSegment;
  final double totalExpenses;
  final double totalPaid;
  final double remainingBalance;
  final int expenseCount;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<int> onSelectSegment;

  const _CashflowHeaderDeck({
    required this.monthLabel,
    required this.currencySymbol,
    required this.activeSegment,
    required this.totalExpenses,
    required this.totalPaid,
    required this.remainingBalance,
    required this.expenseCount,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onSelectSegment,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    final double fundedPct = totalExpenses > 0
        ? (totalPaid / totalExpenses) * 100
        : (totalPaid > 0 ? 100 : 0);
    final bool isShortfall = remainingBalance < -0.01;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: khata.card,
        border: Border(bottom: BorderSide(color: khata.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: KhataConstrainedBody(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              KhataSpace.md,
              gutter,
              KhataSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Row: Title + Inline Month Switcher
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cashflow',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            isShortfall
                                ? 'Shortfall $currencySymbol${remainingBalance.abs().toStringAsFixed(0)}'
                                : 'Net surplus $currencySymbol${remainingBalance.toStringAsFixed(0)}',
                            style: textTheme.labelSmall?.copyWith(
                              color: isShortfall ? khata.due : khata.advance,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    KhataMonthSwitcher(
                      label: monthLabel,
                      compact: true,
                      onPrevious: onPrevMonth,
                      onNext: onNextMonth,
                    ),
                  ],
                ),

                const SizedBox(height: KhataSpace.md),

                // Side-by-side Dual-Flow Switcher Cards
                Row(
                  children: [
                    Expanded(
                      child: _FlowSwitcherTile(
                        label: 'Spending',
                        value: '$currencySymbol${totalExpenses.toStringAsFixed(0)}',
                        meta:
                            '$expenseCount ${expenseCount == 1 ? 'bill' : 'bills'}',
                        icon: Icons.north_east_rounded,
                        selected: activeSegment == 0,
                        accentColor: khata.expense,
                        accentBg: khata.expenseBg,
                        onTap: () => onSelectSegment(0),
                      ),
                    ),
                    const SizedBox(width: KhataSpace.md),
                    Expanded(
                      child: _FlowSwitcherTile(
                        label: 'Deposits',
                        value: '$currencySymbol${totalPaid.toStringAsFixed(0)}',
                        meta: '${fundedPct.toStringAsFixed(0)}% funded',
                        icon: Icons.south_west_rounded,
                        selected: activeSegment == 1,
                        accentColor: khata.advance,
                        accentBg: khata.advanceBg,
                        onTap: () => onSelectSegment(1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FlowSwitcherTile extends StatelessWidget {
  final String label;
  final String value;
  final String meta;
  final IconData icon;
  final bool selected;
  final Color accentColor;
  final Color accentBg;
  final VoidCallback onTap;

  const _FlowSwitcherTile({
    required this.label,
    required this.value,
    required this.meta,
    required this.icon,
    required this.selected,
    required this.accentColor,
    required this.accentBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      selected: selected,
      label: '$label $value, $meta',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : KhataMotion.fast,
            curve: KhataMotion.ease,
            padding: const EdgeInsets.all(KhataSpace.md),
            decoration: BoxDecoration(
              color: selected ? accentBg : khata.muted,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? accentColor : khata.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        icon,
                        size: 16,
                        color: selected ? accentColor : khata.mutedForeground,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          color: selected ? accentColor : khata.mutedForeground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.khataAmountStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: selected ? accentColor : khata.foreground,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: selected
                        ? accentColor.withValues(alpha: 0.85)
                        : khata.mutedForeground,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SpendingTimelineView extends StatelessWidget {
  final ExpenseScreenController controller;
  final double gutter;

  const _SpendingTimelineView({required this.controller, required this.gutter});

  String _formatDateHeading(String rawDate) {
    try {
      final parsed = DateFormat('yyyy-MM-dd').parse(rawDate);
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      if (parsed.year == now.year &&
          parsed.month == now.month &&
          parsed.day == now.day) {
        return 'Today · ${DateFormat('dd MMM').format(parsed)}';
      }
      if (parsed.year == yesterday.year &&
          parsed.month == yesterday.month &&
          parsed.day == yesterday.day) {
        return 'Yesterday · ${DateFormat('dd MMM').format(parsed)}';
      }
      return DateFormat('EEE, dd MMM yyyy').format(parsed);
    } catch (_) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;

    return Obx(() {
      final canManage = controller.canManageExpenses;
      final currency = controller.currencySymbol;
      final isLoading = controller.isLoadingExpenses;
      final syncError = controller.expensesError;
      final grouped = controller.expensesGroupedByDate;
      final categoryTotals = controller.categoryTotals;
      final activeCategory = controller.selectedCategoryFilter.value;
      final filteredTotal = controller.filteredExpensesTotal;

      final sortedCategories = categoryTotals.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              KhataSpace.md,
              gutter,
              KhataSpace.xs,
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
                if (sortedCategories.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        KhataFilterPill(
                          label: 'All Categories',
                          count: '${controller.monthExpenses.length}',
                          selected: activeCategory == null,
                          activeColor: khata.expense,
                          activeBg: khata.expenseBg,
                          onTap: () => controller.setCategoryFilter(null),
                        ),
                        const SizedBox(width: KhataSpace.sm),
                        for (final entry in sortedCategories) ...[
                          KhataFilterPill(
                            label: entry.key,
                            count: '$currency${entry.value.toStringAsFixed(0)}',
                            selected: activeCategory == entry.key,
                            activeColor: khata.expense,
                            activeBg: khata.expenseBg,
                            onTap: () => controller.setCategoryFilter(entry.key),
                          ),
                          const SizedBox(width: KhataSpace.sm),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: grouped.isEmpty
                ? (activeCategory != null
                      ? KhataEmptyState(
                          icon: Icons.filter_alt_off_outlined,
                          title: 'No "$activeCategory" expenses',
                          message:
                              'No expenses match the selected category filter.',
                          action: KhataButton.secondary(
                            label: 'Clear Filter',
                            onPressed: () => controller.setCategoryFilter(null),
                          ),
                        )
                      : const KhataEmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'No expenses this month',
                          message:
                              'Bazaar bills and kitchen expenses recorded for this month will appear here.',
                        ))
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      KhataSpace.sm,
                      gutter,
                      KhataSpace.xl,
                    ),
                    itemCount: grouped.length,
                    itemBuilder: (_, int groupIndex) {
                      final dateGroup = grouped[groupIndex];
                      final dayExpenses = dateGroup.value;
                      final double dayTotal = dayExpenses.fold(
                        0.0,
                        (sum, e) => sum + e.amount,
                      );

                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: groupIndex < grouped.length - 1
                              ? KhataSpace.lg
                              : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Date Timeline Header + Daily Subtotal
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 2,
                                right: 2,
                                bottom: KhataSpace.sm,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _formatDateHeading(
                                        dateGroup.key,
                                      ).toUpperCase(),
                                      style: context.khataText.labelSmall
                                          ?.copyWith(
                                            color: khata.mutedForeground,
                                            letterSpacing: 0.7,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  Text(
                                    '$currency${dayTotal.toStringAsFixed(0)}',
                                    style: context.khataAmountStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: khata.expense,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            KhataLedgerSheet(
                              dividerIndent: 66,
                              children: [
                                for (final expense in dayExpenses)
                                  _ExpenseTimelineRow(
                                    key: ValueKey(expense.id),
                                    currencySymbol: currency,
                                    expense: expense,
                                    memberName: expense.memberId.isNotEmpty
                                        ? controller.getMemberName(
                                            expense.memberId,
                                          )
                                        : '',
                                    canManage: canManage,
                                    onEdit: () => controller.showExpenseDialog(
                                      context,
                                      existing: expense,
                                    ),
                                    onDelete: () async {
                                      final confirmed =
                                          await showKhataConfirmDialog(
                                            context: context,
                                            title: 'Delete expense?',
                                            message:
                                                'Remove "${expense.category}" ($currency${expense.amount.toStringAsFixed(2)}) from this month?',
                                            confirmLabel: 'Delete',
                                            isDestructive: true,
                                          );
                                      if (confirmed) {
                                        await controller.deleteExpense(
                                          expense.id,
                                        );
                                      }
                                    },
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          if (canManage)
            KhataDockedActionBar(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          activeCategory ?? 'Month Total',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.khataText.labelSmall?.copyWith(
                            color: khata.mutedForeground,
                            letterSpacing: 0,
                          ),
                        ),
                        Text(
                          '$currency${filteredTotal.toStringAsFixed(2)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.khataAmountStyle(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            color: khata.expense,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: KhataSpace.md),
                  KhataButton.primary(
                    label: 'Add',
                    icon: Icons.add_rounded,
                    fullWidth: false,
                    onPressed: () => controller.showExpenseDialog(context),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}

class _ExpenseTimelineRow extends StatelessWidget {
  final String currencySymbol;
  final Expense expense;
  final String memberName;
  final bool canManage;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ExpenseTimelineRow({
    super.key,
    required this.currencySymbol,
    required this.expense,
    required this.memberName,
    required this.canManage,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final baseSubtitle = memberName.isNotEmpty
        ? 'Shopped by $memberName'
        : expense.date;
    final trimmedNote = expense.note.trim();
    final subtitle = trimmedNote.isNotEmpty
        ? '$baseSubtitle · $trimmedNote'
        : baseSubtitle;

    return KhataEntryRow(
      framed: false,
      icon: Icons.shopping_bag_outlined,
      iconColor: khata.expense,
      iconBg: khata.expenseBg,
      title: expense.category,
      subtitle: subtitle,
      amount: '$currencySymbol${expense.amount.toStringAsFixed(2)}',
      trailingActions: canManage
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                KhataIconButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Edit expense',
                  iconSize: 19,
                  onPressed: onEdit,
                ),
                KhataIconButton(
                  icon: Icons.delete_outline,
                  tooltip: 'Delete expense',
                  iconSize: 19,
                  color: khata.destructiveInk,
                  onPressed: onDelete,
                ),
              ],
            )
          : null,
    );
  }
}

class _DepositsCollectionView extends StatelessWidget {
  final PaymentScreenController controller;
  final double gutter;

  const _DepositsCollectionView({
    required this.controller,
    required this.gutter,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;

    return Obx(() {
      final canManage = controller.canManageDeposits;
      final currency = controller.currencySymbol;
      final isLoading = controller.isLoadingDeposits;
      final syncError = controller.depositsError;
      final allMembers = controller.members;
      final filtered = controller.filteredMembers;
      final filter = controller.memberFilter.value;
      final dueCount = controller.dueCount;
      final advanceCount = controller.advanceCount;
      final totalPaid = controller.totalPaid;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              KhataSpace.md,
              gutter,
              KhataSpace.xs,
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
                if (allMembers.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        KhataFilterPill(
                          label: 'All Members',
                          count: '${allMembers.length}',
                          selected: filter == DepositMemberFilter.all,
                          activeColor: khata.advance,
                          activeBg: khata.advanceBg,
                          onTap: () => controller.setMemberFilter(
                            DepositMemberFilter.all,
                          ),
                        ),
                        const SizedBox(width: KhataSpace.sm),
                        KhataFilterPill(
                          label: 'Due',
                          count: '$dueCount',
                          selected: filter == DepositMemberFilter.due,
                          activeColor: khata.due,
                          activeBg: khata.dueBg,
                          onTap: () => controller.setMemberFilter(
                            DepositMemberFilter.due,
                          ),
                        ),
                        const SizedBox(width: KhataSpace.sm),
                        KhataFilterPill(
                          label: 'Advance',
                          count: '$advanceCount',
                          selected: filter == DepositMemberFilter.advance,
                          activeColor: khata.advance,
                          activeBg: khata.advanceBg,
                          onTap: () => controller.setMemberFilter(
                            DepositMemberFilter.advance,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: allMembers.isEmpty
                ? const KhataEmptyState(
                    icon: Icons.payments_outlined,
                    title: 'No members yet',
                    message: 'Add members from Menu before recording deposits.',
                  )
                : filtered.isEmpty
                ? const KhataEmptyState(
                    icon: Icons.verified_outlined,
                    title: 'All clear here',
                    message: 'No members match this deposit status filter.',
                  )
                : ListView(
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      KhataSpace.sm,
                      gutter,
                      KhataSpace.xl,
                    ),
                    children: [
                      KhataLedgerSheet(
                        dividerIndent: 0,
                        dividerEndIndent: 0,
                        children: [
                          for (final member in filtered)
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
                                      allMembers,
                                      initialMemberId: member.id,
                                      prefillDue: true,
                                    )
                                  : null,
                              onEdit: canManage
                                  ? (payment) => showKhataPaymentDialog(
                                      context,
                                      controller,
                                      allMembers,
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
          if (canManage && allMembers.isNotEmpty)
            KhataDockedActionBar(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Collected',
                          style: context.khataText.labelSmall?.copyWith(
                            color: khata.mutedForeground,
                            letterSpacing: 0,
                          ),
                        ),
                        Text(
                          '$currency${totalPaid.toStringAsFixed(2)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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
                    label: 'Add Deposit',
                    icon: Icons.add_rounded,
                    fullWidth: false,
                    onPressed: () =>
                        showKhataPaymentDialog(context, controller, allMembers),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }
}
