import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../../home_screen/controller/home_screen_controller.dart';
import '../../payment_screen/controller/payment_screen_controller.dart';
import '../../payment_screen/screen/payment_screen.dart';
import '../../payment_screen/widgets/payment_widgets.dart';
import '../../summary_screen/screen/summary_screen.dart';
import '../controller/dashboard_screen_controller.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = DashboardScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: khata.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        key: controller.scaffoldKey,
        body: RefreshIndicator(
          color: khata.primaryInk,
          onRefresh: () async => controller.retrySync(),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // 1. Editorial Dark-Ink Masthead (full-bleed top band)
              SliverToBoxAdapter(
                child: Obx(
                  () => _EditorialDashboardMasthead(
                    groupName: controller.activeGroupName,
                    monthLabel: controller.monthLabel,
                    currencySymbol: controller.currencySymbol,
                    mealRate: controller.mealRate,
                    totalMeals: controller.totalMeals,
                    totalExpenses: controller.totalExpenses,
                    totalPaid: controller.totalPaid,
                    remainingBalance: controller.remainingBalance,
                    onPrevMonth: controller.prevMonth,
                    onNextMonth: controller.nextMonth,
                    onOpenSummary: () => Get.to(() => const SummaryScreen()),
                  ),
                ),
              ),

              // 2. Sync status, Asymmetric Bento Mosaic, & Member Settlement Ledger
              SliverToBoxAdapter(
                child: KhataConstrainedBody(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      KhataSpace.lg,
                      gutter,
                      KhataSpace.xxl,
                    ),
                    child: Obx(() {
                      final allMembers = controller.members;
                      final filteredMembers = controller.filteredMembers;
                      final currency = controller.currencySymbol;
                      final totalMeals = controller.totalMeals;
                      final totalExpenses = controller.totalExpenses;
                      final topCategories = controller.topExpenseCategories;
                      final todayMeals = controller.todayMealsTotal;
                      final activeFilter = controller.memberFilter.value;
                      final dueCount = controller.countByStatus(
                        KhataBalanceStatus.due,
                      );
                      final advanceCount = controller.countByStatus(
                        KhataBalanceStatus.advance,
                      );
                      final settledCount = controller.countByStatus(
                        KhataBalanceStatus.settled,
                      );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          KhataSyncBanner(
                            isLoading: controller.isSyncLoading,
                            errorMessage: controller.syncError,
                            onRetry: controller.retrySync,
                            margin: const EdgeInsets.only(
                              bottom: KhataSpace.lg,
                            ),
                          ),

                          // Asymmetric Bento Mosaic
                          _DashboardBentoMosaic(
                            currencySymbol: currency,
                            totalExpenses: totalExpenses,
                            topCategories: topCategories,
                            todayMeals: todayMeals,
                            dueCount: dueCount,
                            onOpenExpenses: () => HomeScreenController.instance
                                .openExpensesTab(segment: 0),
                            onOpenDeposits: () => HomeScreenController.instance
                                .openExpensesTab(segment: 1),
                            onOpenMeals: () =>
                                HomeScreenController.instance.openMealsTab(),
                            onOpenSummary: () =>
                                Get.to(() => const SummaryScreen()),
                          ),

                          const SizedBox(height: KhataSpace.xl),

                          // Member Breakdown Hairline Ledger
                          KhataSectionHeader(
                            eyebrow: l10n.monthlySettlementEyebrow,
                            title: l10n.memberBreakdownTitle,
                            subtitle: allMembers.length == 1
                                ? l10n.memberCountSingle(
                                    KhataFormatters.formatInt(1, locale),
                                  )
                                : l10n.membersCountFormatted(
                                    KhataFormatters.formatInt(
                                      allMembers.length,
                                      locale,
                                    ),
                                  ),
                          ),

                          if (allMembers.isEmpty) ...[
                            const SizedBox(height: KhataSpace.md),
                            KhataEmptyState(
                              icon: Icons.people_outline,
                              title: l10n.noMembersYet,
                              message: l10n.noMembersDashboardMessage,
                            ),
                          ] else ...[
                            const SizedBox(height: KhataSpace.md),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  KhataFilterPill(
                                    label: l10n.all,
                                    count: KhataFormatters.formatInt(
                                      allMembers.length,
                                      locale,
                                    ),
                                    selected:
                                        activeFilter ==
                                        DashboardMemberFilter.all,
                                    onTap: () => controller.setMemberFilter(
                                      DashboardMemberFilter.all,
                                    ),
                                  ),
                                  const SizedBox(width: KhataSpace.sm),
                                  KhataFilterPill(
                                    label: l10n.due,
                                    count: KhataFormatters.formatInt(
                                      dueCount,
                                      locale,
                                    ),
                                    selected:
                                        activeFilter ==
                                        DashboardMemberFilter.due,
                                    activeColor: khata.due,
                                    activeBg: khata.dueBg,
                                    onTap: () => controller.setMemberFilter(
                                      DashboardMemberFilter.due,
                                    ),
                                  ),
                                  const SizedBox(width: KhataSpace.sm),
                                  KhataFilterPill(
                                    label: l10n.advance,
                                    count: KhataFormatters.formatInt(
                                      advanceCount,
                                      locale,
                                    ),
                                    selected:
                                        activeFilter ==
                                        DashboardMemberFilter.advance,
                                    activeColor: khata.advance,
                                    activeBg: khata.advanceBg,
                                    onTap: () => controller.setMemberFilter(
                                      DashboardMemberFilter.advance,
                                    ),
                                  ),
                                  const SizedBox(width: KhataSpace.sm),
                                  KhataFilterPill(
                                    label: l10n.settled,
                                    count: KhataFormatters.formatInt(
                                      settledCount,
                                      locale,
                                    ),
                                    selected:
                                        activeFilter ==
                                        DashboardMemberFilter.settled,
                                    onTap: () => controller.setMemberFilter(
                                      DashboardMemberFilter.settled,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: KhataSpace.md),
                            if (filteredMembers.isEmpty)
                              KhataCard(
                                color: khata.muted,
                                elevated: false,
                                padding: const EdgeInsets.all(KhataSpace.lg),
                                child: Text(
                                  l10n.noMembersMatchFilter,
                                  textAlign: TextAlign.center,
                                  style: context.khataText.bodySmall,
                                ),
                              )
                            else
                              KhataLedgerSheet(
                                dividerIndent: 68,
                                children: [
                                  for (final member in filteredMembers)
                                    _DashboardMemberLedgerRow(
                                      key: ValueKey(member.id),
                                      currencySymbol: currency,
                                      member: member,
                                      meals: controller.memberMeals(member.id),
                                      totalMeals: totalMeals,
                                      grossCost: controller.memberGrossCost(
                                        member.id,
                                      ),
                                      paid: controller.memberPaid(member.id),
                                      balance: controller.memberBalance(
                                        member.id,
                                      ),
                                      canManageDeposits:
                                          controller.canManageDeposits,
                                      allMembers: allMembers,
                                    ),
                                ],
                              ),
                          ],
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorialDashboardMasthead extends StatelessWidget {
  final String? groupName;
  final String monthLabel;
  final String currencySymbol;
  final double mealRate;
  final double totalMeals;
  final double totalExpenses;
  final double totalPaid;
  final double remainingBalance;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onOpenSummary;

  const _EditorialDashboardMasthead({
    required this.groupName,
    required this.monthLabel,
    required this.currencySymbol,
    required this.mealRate,
    required this.totalMeals,
    required this.totalExpenses,
    required this.totalPaid,
    required this.remainingBalance,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onOpenSummary,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    final double coverageBase = totalExpenses > 0
        ? totalExpenses
        : (totalPaid > 0 ? totalPaid : 1.0);
    final double coverageRatio = (totalPaid / coverageBase).clamp(0.0, 1.0);
    final bool isShortfall = remainingBalance < -0.01;
    final bool isSurplus = remainingBalance > 0.01;

    return Container(
      decoration: BoxDecoration(
        color: khata.masthead,
        border: Border(bottom: BorderSide(color: khata.mastheadBorder)),
      ),
      child: SafeArea(
        bottom: false,
        child: KhataConstrainedBody(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              KhataSpace.md,
              gutter,
              KhataSpace.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top identity + month pill + report button
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: khata.mastheadSurface,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: khata.mastheadBorder),
                      ),
                      child: ExcludeSemantics(
                        child: Icon(
                          Icons.menu_book_rounded,
                          size: 17,
                          color: khata.mastheadForeground,
                        ),
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.appTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              color: khata.mastheadForeground,
                              fontWeight: FontWeight.w800,
                              letterSpacing: context.isBangla ? 0 : -0.3,
                            ),
                          ),
                          if (groupName != null && groupName!.isNotEmpty)
                            Text(
                              groupName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelSmall?.copyWith(
                                color: khata.mastheadMuted,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0,
                              ),
                            ),
                        ],
                      ),
                    ),
                    KhataIconButton(
                      icon: Icons.summarize_outlined,
                      tooltip: l10n.monthlySummaryTooltip,
                      color: khata.mastheadForeground,
                      onPressed: onOpenSummary,
                    ),
                  ],
                ),

                const SizedBox(height: KhataSpace.md),

                // Inline Month Control + Fund Health Pill
                Row(
                  children: [
                    Expanded(
                      child: KhataMonthSwitcher(
                        label: monthLabel,
                        onPrevious: onPrevMonth,
                        onNext: onNextMonth,
                        onMasthead: true,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: KhataSpace.xl),

                // Centerpiece Meal Rate + Fund Status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.currentMealRate,
                            style: textTheme.labelSmall?.copyWith(
                              color: khata.mastheadMuted,
                              letterSpacing: context.isBangla ? 0 : 1.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    KhataFormatters.formatCurrency(
                                      mealRate,
                                      currencySymbol,
                                      locale,
                                      fractionDigits: 2,
                                    ),
                                    style: context.khataAmountStyle(
                                      fontSize: 38,
                                      fontWeight: FontWeight.w800,
                                      color: khata.mastheadForeground,
                                      height: 1.05,
                                      letterSpacing: -1.1,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                l10n.perMeal,
                                style: textTheme.bodySmall?.copyWith(
                                  color: khata.mastheadMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: isShortfall
                            ? khata.dueBg
                            : isSurplus
                            ? khata.advanceBg
                            : khata.mastheadSurface,
                        borderRadius: BorderRadius.circular(KhataRadius.pill),
                        border: Border.all(
                          color: isShortfall
                              ? khata.due.withValues(alpha: 0.35)
                              : isSurplus
                              ? khata.advance.withValues(alpha: 0.35)
                              : khata.mastheadBorder,
                        ),
                      ),
                      child: Text(
                        isShortfall
                            ? l10n.shortfall
                            : isSurplus
                            ? l10n.surplus
                            : l10n.balanced,
                        style: textTheme.labelMedium?.copyWith(
                          color: isShortfall
                              ? khata.due
                              : isSurplus
                              ? khata.advance
                              : khata.mastheadMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: KhataSpace.lg),

                // Cashflow Coverage Bar (Collected Deposits vs Total Spending)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.collectedAmount(
                              currencySymbol,
                              KhataFormatters.formatFixed(totalPaid, locale),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.khataAmountStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: khata.advance,
                            ),
                          ),
                        ),
                        const SizedBox(width: KhataSpace.sm),
                        Flexible(
                          child: Text(
                            l10n.spentAmount(
                              currencySymbol,
                              KhataFormatters.formatFixed(
                                totalExpenses,
                                locale,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.khataAmountStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: khata.mastheadMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    KhataProportionBar(
                      fraction: coverageRatio,
                      fillColor: isShortfall ? khata.due : khata.advance,
                      trackColor: khata.mastheadSurface,
                      height: 7,
                    ),
                  ],
                ),

                const SizedBox(height: KhataSpace.lg),
                Divider(color: khata.mastheadBorder, height: 1),
                const SizedBox(height: KhataSpace.md),

                // 3-Column Inline Typographic KPI Row (zero cards)
                Row(
                  children: [
                    Expanded(
                      child: _MastheadMetricCell(
                        label: l10n.totalMeals,
                        value: KhataFormatters.formatFixed(
                          totalMeals,
                          locale,
                          fractionDigits: 1,
                        ),
                        valueColor: khata.meal,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: khata.mastheadBorder,
                      margin: const EdgeInsets.symmetric(
                        horizontal: KhataSpace.sm,
                      ),
                    ),
                    Expanded(
                      child: _MastheadMetricCell(
                        label: l10n.totalPaid,
                        value: KhataFormatters.formatCurrency(
                          totalPaid,
                          currencySymbol,
                          locale,
                        ),
                        valueColor: khata.mastheadForeground,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: khata.mastheadBorder,
                      margin: const EdgeInsets.symmetric(
                        horizontal: KhataSpace.sm,
                      ),
                    ),
                    Expanded(
                      child: _MastheadMetricCell(
                        label: l10n.messFund,
                        value:
                            '${remainingBalance < 0 ? '-' : ''}${KhataFormatters.formatCurrency(remainingBalance.abs(), currencySymbol, locale)}',
                        valueColor: isShortfall ? khata.due : khata.advance,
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

class _MastheadMetricCell extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _MastheadMetricCell({
    required this.label,
    required this.value,
    required this.valueColor,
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
            color: khata.mastheadMuted,
            letterSpacing: 0.1,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.khataAmountStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

/// Asymmetric Bento Mosaic: Left tall Expense Category Breakdown (Cobalt) +
/// Right stacked Kitchen Today (Saffron) & Cashflow Shortcuts (Emerald).
class _DashboardBentoMosaic extends StatelessWidget {
  final String currencySymbol;
  final double totalExpenses;
  final List<MapEntry<String, double>> topCategories;
  final double todayMeals;
  final int dueCount;
  final VoidCallback onOpenExpenses;
  final VoidCallback onOpenDeposits;
  final VoidCallback onOpenMeals;
  final VoidCallback onOpenSummary;

  const _DashboardBentoMosaic({
    required this.currencySymbol,
    required this.totalExpenses,
    required this.topCategories,
    required this.todayMeals,
    required this.dueCount,
    required this.onOpenExpenses,
    required this.onOpenDeposits,
    required this.onOpenMeals,
    required this.onOpenSummary,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final topThree = topCategories.take(3).toList();
    final bool isLargeText = MediaQuery.textScalerOf(context).scale(14) >= 18;

    final Widget spendBento = KhataCard(
      onTap: onOpenExpenses,
      radius: KhataRadius.bento,
      padding: const EdgeInsets.all(KhataSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: khata.expenseBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.north_east_rounded,
                    size: 16,
                    color: khata.expense,
                  ),
                ),
              ),
              const SizedBox(width: KhataSpace.sm),
              Expanded(
                child: Text(
                  l10n.spending,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: khata.expense,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ExcludeSemantics(
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: khata.mutedForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: KhataSpace.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              KhataFormatters.formatCurrency(
                totalExpenses,
                currencySymbol,
                locale,
              ),
              style: context.khataAmountStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: KhataSpace.md),
          if (topThree.isEmpty)
            Text(
              l10n.noBillsLoggedThisMonth,
              style: textTheme.bodySmall?.copyWith(
                color: khata.mutedForeground,
              ),
            )
          else
            for (int i = 0; i < topThree.length; i++) ...[
              _MiniCategoryBar(
                currencySymbol: currencySymbol,
                name: KhataL10nMapper.categoryLabel(topThree[i].key, l10n),
                amount: topThree[i].value,
                fraction: totalExpenses > 0
                    ? topThree[i].value / totalExpenses
                    : 0.0,
              ),
              if (i < topThree.length - 1) const SizedBox(height: 8),
            ],
        ],
      ),
    );

    final Widget kitchenTile = KhataCard(
      onTap: onOpenMeals,
      color: khata.mealBg,
      borderColor: khata.meal.withValues(alpha: 0.25),
      elevated: false,
      radius: KhataRadius.bento,
      padding: const EdgeInsets.all(KhataSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.restaurant_menu_rounded,
                  size: 17,
                  color: khata.meal,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.today,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: khata.meal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ExcludeSemantics(
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: khata.meal,
                ),
              ),
            ],
          ),
          const SizedBox(height: KhataSpace.sm),
          Text(
            l10n.mealsCountLabel(
              KhataFormatters.formatFixed(
                todayMeals,
                locale,
                fractionDigits: 1,
              ),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.khataAmountStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: khata.meal,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.logDailySheet,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: khata.meal.withValues(alpha: 0.85),
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );

    final Widget settleTile = KhataCard(
      onTap: onOpenDeposits,
      color: khata.advanceBg,
      borderColor: khata.advance.withValues(alpha: 0.25),
      elevated: false,
      radius: KhataRadius.bento,
      padding: const EdgeInsets.all(KhataSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.south_west_rounded,
                  size: 17,
                  color: khata.advance,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.deposits,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: khata.advance,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ExcludeSemantics(
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: khata.advance,
                ),
              ),
            ],
          ),
          const SizedBox(height: KhataSpace.sm),
          Text(
            dueCount > 0
                ? l10n.dueCountLabel(
                    KhataFormatters.formatInt(dueCount, locale),
                  )
                : l10n.allClear,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.khataAmountStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: khata.advance,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.collectAndTrack,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: khata.advance.withValues(alpha: 0.85),
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );

    if (isLargeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          spendBento,
          const SizedBox(height: KhataSpace.md),
          Row(
            children: [
              Expanded(child: kitchenTile),
              const SizedBox(width: KhataSpace.md),
              Expanded(child: settleTile),
            ],
          ),
        ],
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 11, child: spendBento),
          const SizedBox(width: KhataSpace.md),
          Expanded(
            flex: 9,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: kitchenTile),
                const SizedBox(height: KhataSpace.md),
                Expanded(child: settleTile),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCategoryBar extends StatelessWidget {
  final String currencySymbol;
  final String name;
  final double amount;
  final double fraction;

  const _MiniCategoryBar({
    required this.currencySymbol,
    required this.name,
    required this.amount,
    required this.fraction,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.khataText.labelSmall?.copyWith(
                  color: khata.foreground,
                  letterSpacing: 0,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              KhataFormatters.formatCurrency(
                amount,
                currencySymbol,
                context.khataLocale,
              ),
              style: context.khataAmountStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: khata.mutedForeground,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        KhataProportionBar(
          fraction: fraction,
          fillColor: khata.expense,
          trackColor: khata.expenseBg,
          height: 4,
        ),
      ],
    );
  }
}

class _DashboardMemberLedgerRow extends StatelessWidget {
  final String currencySymbol;
  final Member member;
  final double meals;
  final double totalMeals;
  final double grossCost;
  final double paid;
  final double balance;
  final bool canManageDeposits;
  final List<Member> allMembers;

  const _DashboardMemberLedgerRow({
    super.key,
    required this.currencySymbol,
    required this.member,
    required this.meals,
    required this.totalMeals,
    required this.grossCost,
    required this.paid,
    required this.balance,
    required this.canManageDeposits,
    required this.allMembers,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final double share = totalMeals > 0 ? (meals / totalMeals) : 0.0;
    return KhataMemberRow(
      framed: false,
      currencySymbol: currencySymbol,
      name: member.name,
      subtitle: l10n.memberBreakdownSubtitle(
        KhataFormatters.formatFixed(meals, locale, fractionDigits: 1),
        currencySymbol,
        KhataFormatters.formatFixed(grossCost, locale, fractionDigits: 2),
        KhataFormatters.formatFixed(paid, locale, fractionDigits: 2),
      ),
      balance: balance,
      mealShare: share,
      onTap: () => _showMemberSettlementSheet(context),
    );
  }

  void _showMemberSettlementSheet(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final double paidCoverage = grossCost > 0
        ? (paid / grossCost).clamp(0.0, 1.0)
        : (paid > 0 ? 1.0 : 0.0);
    final bool hasDue = balance > 0.01;

    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  KhataAvatar(
                    name: member.name,
                    radius: 22,
                    tone: hasDue
                        ? KhataBadgeTone.due
                        : balance < -0.01
                        ? KhataBadgeTone.advance
                        : KhataBadgeTone.neutral,
                  ),
                  const SizedBox(width: KhataSpace.md),
                  Expanded(
                    child: Text(member.name, style: textTheme.titleLarge),
                  ),
                  KhataStatusChip(
                    balance: balance,
                    currencySymbol: currencySymbol,
                  ),
                ],
              ),
              const SizedBox(height: KhataSpace.lg),
              // Visual Paid vs Cost bar
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.paymentCoverage,
                        style: textTheme.labelMedium?.copyWith(
                          color: khata.mutedForeground,
                        ),
                      ),
                      Text(
                        '${KhataFormatters.formatFixed(paidCoverage * 100, locale)}%',
                        style: context.khataAmountStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: hasDue ? khata.due : khata.advance,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  KhataProportionBar(
                    fraction: paidCoverage,
                    fillColor: hasDue ? khata.due : khata.advance,
                    trackColor: khata.muted,
                    height: 8,
                  ),
                ],
              ),
              const SizedBox(height: KhataSpace.lg),
              KhataLedgerSheet(
                backgroundColor: khata.muted,
                children: [
                  _SheetStatLine(
                    label: l10n.totalMeals,
                    value: KhataFormatters.formatFixed(
                      meals,
                      locale,
                      fractionDigits: 1,
                    ),
                    valueColor: khata.meal,
                  ),
                  _SheetStatLine(
                    label: l10n.mealCost,
                    value: KhataFormatters.formatCurrency(
                      grossCost,
                      currencySymbol,
                      locale,
                      fractionDigits: 2,
                    ),
                  ),
                  _SheetStatLine(
                    label: l10n.totalPaid,
                    value: KhataFormatters.formatCurrency(
                      paid,
                      currencySymbol,
                      locale,
                      fractionDigits: 2,
                    ),
                    valueColor: khata.advance,
                  ),
                ],
              ),
              const SizedBox(height: KhataSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: KhataButton.secondary(
                      label: l10n.summary,
                      icon: Icons.summarize_outlined,
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        Get.to(() => const SummaryScreen());
                      },
                    ),
                  ),
                  const SizedBox(width: KhataSpace.md),
                  Expanded(
                    child: canManageDeposits
                        ? KhataButton.primary(
                            label: hasDue
                                ? l10n.collectDue
                                : l10n.recordDeposit,
                            icon: Icons.payments_outlined,
                            fullWidth: false,
                            onPressed: () {
                              Navigator.pop(sheetCtx);
                              showKhataPaymentDialog(
                                context,
                                PaymentScreenController.instance,
                                allMembers,
                                initialMemberId: member.id,
                                prefillDue: hasDue,
                              );
                            },
                          )
                        : KhataButton.primary(
                            label: l10n.payments,
                            icon: Icons.payments_outlined,
                            fullWidth: false,
                            onPressed: () {
                              Navigator.pop(sheetCtx);
                              Get.to(() => const PaymentScreen());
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

class _SheetStatLine extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SheetStatLine({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.lg,
        vertical: KhataSpace.md,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: context.khataText.bodyMedium?.copyWith(
              color: khata.mutedForeground,
            ),
          ),
          Text(
            value,
            style: context.khataAmountStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: valueColor ?? khata.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
