import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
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
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.contributionHistoryTitle),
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
              tooltip: l10n.filterContributionsTooltip,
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
          final formattedCount = KhataFormatters.formatInt(list.length, locale);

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
                                  l10n.totalContribution,
                                  style: context.khataText.labelMedium
                                      ?.copyWith(color: khata.advance),
                                ),
                                Text(
                                  list.length == 1
                                      ? l10n.recordedDepositsSingle(
                                          formattedCount,
                                        )
                                      : l10n.recordedDepositsPlural(
                                          formattedCount,
                                        ),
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
                            KhataFormatters.formatCurrency(
                              total,
                              currency,
                              locale,
                              fractionDigits: 2,
                            ),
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
                            label: l10n.allHistory,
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
                              label: Text(
                                KhataFormatters.formatMonthNumberName(
                                  selectedMonth,
                                  locale,
                                ),
                              ),
                              onDeleted: () =>
                                  controller.selectedMonth.value = null,
                            ),
                          if (selectedYear != null)
                            InputChip(
                              label: Text(
                                KhataFormatters.localizeDigits(
                                  selectedYear,
                                  locale,
                                ),
                              ),
                              onDeleted: () =>
                                  controller.selectedYear.value = null,
                            ),
                          if (dateRange != null)
                            InputChip(
                              label: Text(
                                '${KhataFormatters.formatDayMonth(dateRange.start, locale)} – ${KhataFormatters.formatDateShort(dateRange.end, locale)}',
                              ),
                              onDeleted: () =>
                                  controller.dateRange.value = null,
                            ),
                          TextButton(
                            onPressed: controller.clearFilters,
                            child: Text(l10n.clearFilters),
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
                            ? l10n.noMatchingContributionsTitle
                            : l10n.noContributionsYetTitle,
                        message: hasActiveFilters
                            ? l10n.noMatchingContributionsMessage
                            : l10n.noContributionsYetMessage,
                        action: hasActiveFilters
                            ? KhataButton.secondary(
                                label: l10n.clearFilters,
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
                                        ? '${KhataFormatters.formatDateTime(payment.date, locale)}\n${payment.note}'
                                        : KhataFormatters.formatDateTime(
                                            payment.date,
                                            locale,
                                          ),
                                    amount:
                                        '+${KhataFormatters.formatCurrency(payment.amount, currency, locale, fractionDigits: 2)}',
                                    amountColor: khata.advance,
                                  ),
                              ],
                            ),
                            if (isAllHistory && hasMore) ...[
                              const SizedBox(height: KhataSpace.md),
                              KhataButton.secondary(
                                label: l10n.loadOlderContributions,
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
    final l10n = context.l10n;
    final locale = context.khataLocale;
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
              KhataSheetHeader(
                title: l10n.filterContributionsTitle,
                subtitle: l10n.filterContributionsSubtitle,
              ),
              const SizedBox(height: KhataSpace.lg),
              Obx(
                () => DropdownButtonFormField<String?>(
                  initialValue: controller.selectedMemberId.value,
                  decoration: InputDecoration(labelText: l10n.memberLabel),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.allMembers),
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
                        decoration: InputDecoration(labelText: l10n.monthLabel),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l10n.allMonths),
                          ),
                          ...controller.availableMonths.map(
                            (m) => DropdownMenuItem<String?>(
                              value: m,
                              child: Text(
                                KhataFormatters.formatMonthNumberName(
                                  m,
                                  locale,
                                ),
                              ),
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
                        decoration: InputDecoration(labelText: l10n.yearLabel),
                        items: [
                          DropdownMenuItem<String?>(
                            value: null,
                            child: Text(l10n.allYears),
                          ),
                          ...controller.availableYears.map(
                            (y) => DropdownMenuItem<String?>(
                              value: y,
                              child: Text(
                                KhataFormatters.localizeDigits(y, locale),
                              ),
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
                    ? l10n.selectDateRange
                    : '${KhataFormatters.formatDayMonth(range.start, locale)} – ${KhataFormatters.formatDateShort(range.end, locale)}';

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
                      label: l10n.reset,
                      onPressed: () {
                        controller.clearFilters();
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                  const SizedBox(width: KhataSpace.md),
                  Expanded(
                    child: KhataButton.primary(
                      label: l10n.applyFilters,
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
