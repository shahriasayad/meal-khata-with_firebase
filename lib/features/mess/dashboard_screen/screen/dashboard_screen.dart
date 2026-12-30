import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../../payment_screen/screen/payment_screen.dart';
import '../../summary_screen/screen/summary_screen.dart';
import '../controller/dashboard_screen_controller.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = DashboardScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      key: controller.scaffoldKey,
      appBar: AppBar(
        title: const _BrandAppBarTitle(),
        actions: [
          KhataIconButton(
            icon: Icons.summarize_outlined,
            tooltip: 'Monthly Summary',
            onPressed: () => Get.to(() => const SummaryScreen()),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: context.khata.primaryInk,
        onRefresh: () async => controller.retrySync(),
        child: KhataConstrainedBody(
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  KhataSpace.sm,
                  gutter,
                  KhataSpace.xl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Obx(
                    () => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KhataMonthSwitcher(
                          label: controller.monthLabel,
                          onPrevious: controller.prevMonth,
                          onNext: controller.nextMonth,
                        ),
                        KhataSyncBanner(
                          isLoading: controller.isSyncLoading,
                          errorMessage: controller.syncError,
                          onRetry: controller.retrySync,
                          margin: const EdgeInsets.only(top: KhataSpace.md),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(gutter, 0, gutter, KhataSpace.xxl),
                sliver: SliverToBoxAdapter(
                  child: Obx(() {
                    final memberList = controller.members;
                    final totalMeals = controller.totalMeals;
                    final totalExpenses = controller.totalExpenses;
                    final rate = controller.mealRate;
                    final totalPaid = controller.totalPaid;
                    final remainingBalance = controller.remainingBalance;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        KhataHeroLedgerCard(
                          eyebrow: controller.monthLabel,
                          mealRateValue: '৳${rate.toStringAsFixed(2)}',
                          totalMealsValue: totalMeals.toStringAsFixed(1),
                          messBalanceValue:
                              '৳${remainingBalance.toStringAsFixed(0)}',
                          balanceIsNegative: remainingBalance < 0,
                        ),
                        const SizedBox(height: KhataSpace.md),
                        _DashboardStatGrid(
                          totalMeals: totalMeals,
                          totalExpenses: totalExpenses,
                          totalPaid: totalPaid,
                          remainingBalance: remainingBalance,
                        ),
                        const SizedBox(height: KhataSpace.md),
                        Row(
                          children: [
                            Expanded(
                              child: _QuickNavCard(
                                label: 'Payments',
                                subtitle: 'Deposits & dues',
                                icon: Icons.payments_outlined,
                                onTap: () =>
                                    Get.to(() => const PaymentScreen()),
                              ),
                            ),
                            const SizedBox(width: KhataSpace.md),
                            Expanded(
                              child: _QuickNavCard(
                                label: 'Summary',
                                subtitle: 'Report & PDF',
                                icon: Icons.summarize_outlined,
                                onTap: () =>
                                    Get.to(() => const SummaryScreen()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: KhataSpace.xl),
                        if (memberList.isEmpty)
                          const KhataEmptyState(
                            icon: Icons.people_outline,
                            title: 'No members yet',
                            message:
                                'Add members from Menu to start tracking meals and balances.',
                          )
                        else ...[
                          KhataSectionHeader(
                            title: 'Member Breakdown',
                            subtitle: '${memberList.length} members',
                          ),
                          const SizedBox(height: KhataSpace.md),
                          for (int i = 0; i < memberList.length; i++) ...[
                            _DashboardMemberItem(
                              key: ValueKey(memberList[i].id),
                              member: memberList[i],
                              meals: controller.memberMeals(memberList[i].id),
                              grossCost: controller.memberGrossCost(
                                memberList[i].id,
                              ),
                              paid: controller.memberPaid(memberList[i].id),
                              balance: controller.memberBalance(
                                memberList[i].id,
                              ),
                            ),
                            if (i < memberList.length - 1)
                              const SizedBox(height: KhataSpace.sm),
                          ],
                        ],
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandAppBarTitle extends StatelessWidget {
  const _BrandAppBarTitle();

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: khata.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ExcludeSemantics(
            child: Icon(
              Icons.menu_book_outlined,
              size: 17,
              color: khata.onPrimary,
            ),
          ),
        ),
        const SizedBox(width: KhataSpace.sm),
        const Text('Meal Khata'),
      ],
    );
  }
}

class _DashboardStatGrid extends StatelessWidget {
  final double totalMeals;
  final double totalExpenses;
  final double totalPaid;
  final double remainingBalance;

  const _DashboardStatGrid({
    required this.totalMeals,
    required this.totalExpenses,
    required this.totalPaid,
    required this.remainingBalance,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;

    final tiles = [
      KhataStatTile(
        label: 'Total Meals',
        value: totalMeals.toStringAsFixed(1),
        icon: Icons.restaurant_outlined,
      ),
      KhataStatTile(
        label: 'Total Expenses',
        value: '৳${totalExpenses.toStringAsFixed(0)}',
        icon: Icons.receipt_long_outlined,
      ),
      KhataStatTile(
        label: 'Total Paid',
        value: '৳${totalPaid.toStringAsFixed(0)}',
        icon: Icons.payments_outlined,
        valueColor: khata.advance,
      ),
      KhataStatTile(
        label: 'Remaining Balance',
        value: '৳${remainingBalance.toStringAsFixed(0)}',
        icon: Icons.account_balance_wallet_outlined,
        valueColor: remainingBalance < 0 ? khata.due : khata.advance,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool useFourColumns = constraints.maxWidth >= 620;
        if (useFourColumns) {
          return Row(
            children: [
              for (int i = 0; i < tiles.length; i++) ...[
                Expanded(child: tiles[i]),
                if (i < tiles.length - 1) const SizedBox(width: KhataSpace.md),
              ],
            ],
          );
        }

        return Column(
          children: [
            Row(
              children: [
                Expanded(child: tiles[0]),
                const SizedBox(width: KhataSpace.md),
                Expanded(child: tiles[1]),
              ],
            ),
            const SizedBox(height: KhataSpace.md),
            Row(
              children: [
                Expanded(child: tiles[2]),
                const SizedBox(width: KhataSpace.md),
                Expanded(child: tiles[3]),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _QuickNavCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickNavCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.md,
        vertical: KhataSpace.md,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: khata.primarySoft,
              borderRadius: BorderRadius.circular(KhataRadius.control),
            ),
            child: ExcludeSemantics(
              child: Icon(icon, size: 20, color: khata.primaryInk),
            ),
          ),
          const SizedBox(width: KhataSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelSmall?.copyWith(
                    color: khata.mutedForeground,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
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
    );
  }
}

class _DashboardMemberItem extends StatelessWidget {
  final Member member;
  final double meals;
  final double grossCost;
  final double paid;
  final double balance;

  const _DashboardMemberItem({
    super.key,
    required this.member,
    required this.meals,
    required this.grossCost,
    required this.paid,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    return KhataMemberRow(
      name: member.name,
      subtitle:
          '${meals.toStringAsFixed(1)} meals · Cost ৳${grossCost.toStringAsFixed(2)} · Paid ৳${paid.toStringAsFixed(2)}',
      balance: balance,
      onTap: () => _showMemberBreakdownSheet(context),
    );
  }

  void _showMemberBreakdownSheet(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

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
                  KhataAvatar(name: member.name, radius: 22),
                  const SizedBox(width: KhataSpace.md),
                  Expanded(
                    child: Text(member.name, style: textTheme.titleLarge),
                  ),
                  KhataStatusChip(balance: balance),
                ],
              ),
              const SizedBox(height: KhataSpace.lg),
              KhataCard(
                color: khata.muted,
                elevated: false,
                padding: const EdgeInsets.all(KhataSpace.lg),
                child: Column(
                  children: [
                    _SheetStatLine(
                      label: 'Total Meals',
                      value: meals.toStringAsFixed(1),
                    ),
                    Divider(color: khata.border, height: 20),
                    _SheetStatLine(
                      label: 'Meal Cost',
                      value: '৳${grossCost.toStringAsFixed(2)}',
                    ),
                    Divider(color: khata.border, height: 20),
                    _SheetStatLine(
                      label: 'Total Paid',
                      value: '৳${paid.toStringAsFixed(2)}',
                      valueColor: khata.advance,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KhataSpace.lg),
              Row(
                children: [
                  Expanded(
                    child: KhataButton.secondary(
                      label: 'Summary',
                      icon: Icons.summarize_outlined,
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        Get.to(() => const SummaryScreen());
                      },
                    ),
                  ),
                  const SizedBox(width: KhataSpace.md),
                  Expanded(
                    child: KhataButton.primary(
                      label: 'Payments',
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
    return Row(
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
    );
  }
}
