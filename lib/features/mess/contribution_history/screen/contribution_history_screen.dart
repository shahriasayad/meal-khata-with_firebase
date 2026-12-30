import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../controller/contribution_history_controller.dart';

class ContributionHistoryScreen extends StatelessWidget {
  const ContributionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ContributionHistoryController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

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
              color: hasFilters
                  ? context.khata.primaryInk
                  : context.khata.foreground,
              onPressed: () => _showFilterBottomSheet(context, controller),
            );
          }),
        ],
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          final list = controller.filteredContributions;
          final total = controller.totalContribution;
          final isLoading = controller.isLoadingDeposits;
          final syncError = controller.depositsError;
          final khata = context.khata;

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
                    KhataSummaryStrip(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Total Contribution',
                      value: '৳${total.toStringAsFixed(2)}',
                      valueColor: khata.advance,
                    ),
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
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          KhataSpace.xs,
                          gutter,
                          KhataSpace.xxl,
                        ),
                        itemCount: list.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: KhataSpace.sm),
                        itemBuilder: (_, int index) {
                          final payment = list[index];
                          final memberName = controller.getMemberName(
                            payment.memberId,
                          );
                          final dateStr = DateFormat(
                            'dd MMM yyyy · hh:mm a',
                          ).format(payment.date);
                          final subtitle = payment.note.isNotEmpty
                              ? '$dateStr\n${payment.note}'
                              : dateStr;

                          return KhataEntryRow(
                            key: ValueKey(payment.id),
                            icon: Icons.payments_outlined,
                            iconColor: khata.advance,
                            iconBg: khata.advanceBg,
                            title: memberName,
                            subtitle: subtitle,
                            amount: '৳${payment.amount.toStringAsFixed(2)}',
                            amountColor: khata.advance,
                          );
                        },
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
                      onPressed: () => Navigator.pop(ctx),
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
