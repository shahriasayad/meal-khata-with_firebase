import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../controller/contribution_history_controller.dart';

/// Emerald-accented deposit audit log with inline filter chips and continuous
/// hairline ledger sheet.
class ContributionHistoryScreen extends StatelessWidget {
  const ContributionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ContributionHistoryController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);
    final khata = context.khata;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contribution History'),
        actions: [
          Obx(() {
            final hasFilters =
                controller.selectedMemberId.value != null ||
                controller.selectedMonth.value != null ||
                controller.selectedYear.value != null ||
                controller.dateRange.value != null;
            return KhataIconButton(
              icon: hasFilters
                  ? Icons.filter_alt_outlined
                  : Icons.filter_list_rounded,
              tooltip: 'Filter contributions',
              color: hasFilters ? khata.advance : khata.foreground,
              onPressed: () => _showFilterBottomSheet(context, controller),
            );
          }),
        ],
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          final list = controller.filteredContributions;
          final total = controller.totalContribution;
          final currency = controller.currencySymbol;
          final isLoading = controller.isLoadingDeposits;
          final syncError = controller.depositsError;
          final isUsingFirestore = controller.isUsingFirestore;
          final isAllHistory = controller.isShowingAllHistory.value;
          final hasMore = controller.hasMoreHistory.value;
          final isLoadingMore = controller.isLoadingMore.value;

          final selectedMember = controller.selectedMemberId.value;
          final selectedMonth = controller.selectedMonth.value;
          final selectedYear = controller.selectedYear.value;
          final dateRange = controller.dateRange.value;
          final bool hasActiveFilters =
              selectedMember != null ||
              selectedMonth != null ||
              selectedYear != null ||
              dateRange != null;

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
                    // Emerald Inflow Audit Banner
                    Container(
                      padding: const EdgeInsets.all(KhataSpace.lg),
                      decoration: BoxDecoration(
                        color: khata.advanceBg,
                        borderRadius: BorderRadius.circular(KhataRadius.card),
                        border: Border.all(
                          color: khata.advance.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: khata.card,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ExcludeSemantics(
                              child: Icon(
                                Icons.south_west_rounded,
                                size: 20,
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
                                  'Total Contribution',
                                  style: context.khataText.labelMedium
                                      ?.copyWith(color: khata.advance),
                                ),
                                Text(
                                  '${list.length} recorded ${list.length == 1 ? 'deposit' : 'deposits'}',
                                  style: context.khataText.labelSmall?.copyWith(
                                    color: khata.advance.withValues(
                                      alpha: 0.85,
                                    ),
                                    letterSpacing: 0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '$currency${total.toStringAsFixed(2)}',
                            style: context.khataAmountStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: khata.advance,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isUsingFirestore) ...[
                      const SizedBox(height: KhataSpace.sm),
                      Wrap(
                        spacing: KhataSpace.sm,
                        runSpacing: KhataSpace.xs,
                        children: [
                          KhataFilterPill(
                            label: controller.activeMonthLabel,
                            selected: !isAllHistory,
                            activeColor: khata.advance,
                            activeBg: khata.advanceBg,
                            onTap: controller.switchToActiveMonthOnly,
                          ),
                          KhataFilterPill(
                            label: 'All History',
                            selected: isAllHistory,
                            activeColor: khata.advance,
                            activeBg: khata.advanceBg,
                            onTap: () => controller.loadAllHistory(),
                          ),
                        ],
                      ),
                    ],
                    if (hasActiveFilters) ...[
                      const SizedBox(height: KhataSpace.sm),
                      Wrap(
                        spacing: KhataSpace.sm,
                        runSpacing: KhataSpace.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (selectedMember != null)
                            InputChip(
                              label: Text(
                                controller.getMemberName(selectedMember),
                              ),
                              onDeleted: () =>
                                  controller.selectedMemberId.value = null,
                            ),
                          if (selectedMonth != null)
                            InputChip(
                              label: Text(selectedMonth),
                              onDeleted: () =>
                                  controller.selectedMonth.value = null,
                            ),
                          if (selectedYear != null)
                            InputChip(
                              label: Text(selectedYear),
                              onDeleted: () =>
                                  controller.selectedYear.value = null,
                            ),
                          if (dateRange != null)
                            InputChip(
                              label: Text(
                                '${DateFormat('dd MMM').format(dateRange.start)} – ${DateFormat('dd MMM yyyy').format(dateRange.end)}',
                              ),
                              onDeleted: () =>
                                  controller.dateRange.value = null,
                            ),
                          TextButton(
                            onPressed: controller.clearFilters,
                            child: const Text('Clear Filters'),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? KhataEmptyState(
                        icon: Icons.history_outlined,
                        title: hasActiveFilters
                            ? 'No matching contributions'
                            : 'No contributions yet',
                        message: hasActiveFilters
                            ? 'Try clearing or adjusting your active filters.'
                            : 'Recorded member deposits will appear here.',
                        action: hasActiveFilters
                            ? KhataButton.secondary(
                                label: 'Clear Filters',
                                onPressed: controller.clearFilters,
                              )
                            : null,
                      )
                    : RefreshIndicator(
                        color: khata.advance,
                        onRefresh: () async {
                          if (isAllHistory) {
                            await controller.loadAllHistory(refresh: true);
                          } else {
                            controller.retrySync();
                          }
                        },
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            gutter,
                            0,
                            gutter,
                            KhataSpace.xxl,
                          ),
                          children: [
                            KhataLedgerSheet(
                              dividerIndent: 66,
                              children: [
                                for (final payment in list)
                                  KhataEntryRow(
                                    key: ValueKey(payment.id),
                                    framed: false,
                                    icon: Icons.south_west_rounded,
                                    iconColor: khata.advance,
                                    iconBg: khata.advanceBg,
                                    title: controller.getMemberName(
                                      payment.memberId,
                                    ),
                                    subtitle: payment.note.isNotEmpty
                                        ? '${DateFormat('dd MMM yyyy · hh:mm a').format(payment.date)}\n${payment.note}'
                                        : DateFormat(
                                            'dd MMM yyyy · hh:mm a',
                                          ).format(payment.date),
                                    amount:
                                        '+$currency${payment.amount.toStringAsFixed(2)}',
                                    amountColor: khata.advance,
                                  ),
                              ],
                            ),
                            if (isAllHistory && hasMore) ...[
                              const SizedBox(height: KhataSpace.md),
                              KhataButton.secondary(
                                label: 'Load Older Contributions',
                                icon: Icons.expand_more_rounded,
                                fullWidth: true,
                                isLoading: isLoadingMore,
                                onPressed: isLoadingMore
                                    ? null
                                    : controller.loadMoreHistory,
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _showFilterBottomSheet(
    BuildContext context,
    ContributionHistoryController controller,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + KhataSpace.lg,
            left: 20,
            right: 20,
            top: 4,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const KhataSheetHeader(
                title: 'Filter Contributions',
                subtitle: 'Narrow deposits by member, month, year, or range.',
              ),
              const SizedBox(height: KhataSpace.lg),
              Obx(
                () => DropdownButtonFormField<String?>(
                  initialValue: controller.selectedMemberId.value,
                  decoration: const InputDecoration(labelText: 'Member'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All Members'),
                    ),
                    ...controller.members.map(
                      (m) => DropdownMenuItem<String?>(
                        value: m.id,
                        child: Text(m.name),
                      ),
                    ),
                  ],
                  onChanged: (val) => controller.selectedMemberId.value = val,
                ),
              ),
              const SizedBox(height: KhataSpace.md),
              Row(
                children: [
                  Expanded(
                    child: Obx(
                      () => DropdownButtonFormField<String?>(
                        initialValue: controller.selectedMonth.value,
                        decoration: const InputDecoration(labelText: 'Month'),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Months'),
                          ),
                          ...controller.availableMonths.map(
                            (m) => DropdownMenuItem<String?>(
                              value: m,
                              child: Text(m),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            controller.selectedMonth.value = val,
                      ),
                    ),
                  ),
                  const SizedBox(width: KhataSpace.md),
                  Expanded(
                    child: Obx(
                      () => DropdownButtonFormField<String?>(
                        initialValue: controller.selectedYear.value,
                        decoration: const InputDecoration(labelText: 'Year'),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('All Years'),
                          ),
                          ...controller.availableYears.map(
                            (y) => DropdownMenuItem<String?>(
                              value: y,
                              child: Text(y),
                            ),
                          ),
                        ],
                        onChanged: (val) => controller.selectedYear.value = val,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: KhataSpace.md),
              Obx(() {
                final range = controller.dateRange.value;
                final text = range == null
                    ? 'Select Date Range'
                    : '${DateFormat('dd MMM').format(range.start)} – ${DateFormat('dd MMM yyyy').format(range.end)}';

                return KhataButton.secondary(
                  label: text,
                  icon: Icons.date_range_outlined,
                  fullWidth: true,
                  onPressed: () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                      initialDateRange: controller.dateRange.value,
                    );
                    if (picked != null) {
                      controller.dateRange.value = picked;
                      controller.selectedMonth.value = null;
                      controller.selectedYear.value = null;
                    }
                  },
                );
              }),
              const SizedBox(height: KhataSpace.xl),
              Row(
                children: [
                  Expanded(
                    child: KhataButton.secondary(
                      label: 'Reset',
                      onPressed: () {
                        controller.clearFilters();
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                  const SizedBox(width: KhataSpace.md),
                  Expanded(
                    child: KhataButton.primary(
                      label: 'Apply Filters',
                      fullWidth: false,
                      onPressed: () {
                        controller.ensureHistoryLoadedForFilters();
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
