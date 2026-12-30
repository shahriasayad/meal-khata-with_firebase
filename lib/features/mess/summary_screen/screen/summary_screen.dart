import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../controller/summary_screen_controller.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SummaryScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text('Summary — ${controller.monthLabel}')),
        actions: [
          KhataIconButton(
            icon: Icons.picture_as_pdf_outlined,
            tooltip: 'Export PDF',
            color: context.khata.primaryInk,
            onPressed: controller.exportPdf,
          ),
        ],
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          final memberList = controller.members;
          final totalMeals = controller.totalMeals;
          final totalExpenses = controller.totalExpenses;
          final rate = controller.mealRate;
          final byCategory = controller.categoryBreakdown();
          final isSyncLoading = controller.isSyncLoading;
          final syncError = controller.syncError;
          final shoppers = memberList
              .where((m) => controller.memberShoppingExpenses(m.id) > 0)
              .toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: KhataSyncBanner(
                  isLoading: isSyncLoading,
                  errorMessage: syncError,
                  onRetry: controller.retrySync,
                  margin: const EdgeInsets.only(
                    top: KhataSpace.sm,
                    bottom: KhataSpace.sm,
                  ),
                ),
              ),
              Expanded(
                child: memberList.isEmpty
                    ? const KhataEmptyState(
                        icon: Icons.summarize_outlined,
                        title: 'No data yet',
                        message:
                            'Add members, meals, and expenses to generate the monthly summary.',
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          KhataSpace.sm,
                          gutter,
                          KhataSpace.xxl,
                        ),
                        children: [
                          _SummaryOverviewCard(
                            monthLabel: controller.monthLabel,
                            totalMeals: totalMeals,
                            totalExpenses: totalExpenses,
                            mealRate: rate,
                          ),
                          const SizedBox(height: KhataSpace.xl),
                          KhataSectionHeader(
                            title: 'Per Member Summary',
                            subtitle: '${memberList.length} members',
                          ),
                          const SizedBox(height: KhataSpace.md),
                          for (int i = 0; i < memberList.length; i++) ...[
                            _SummaryMemberCard(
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
                          if (shoppers.isNotEmpty) ...[
                            const SizedBox(height: KhataSpace.xl),
                            const KhataSectionHeader(
                              title: 'Shopping Expenses per Member',
                            ),
                            const SizedBox(height: KhataSpace.md),
                            KhataCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  for (int i = 0; i < shoppers.length; i++) ...[
                                    _KeyValueRow(
                                      leading: KhataAvatar(
                                        name: shoppers[i].name,
                                        radius: 16,
                                        soft: true,
                                      ),
                                      label: shoppers[i].name,
                                      value:
                                          '৳${controller.memberShoppingExpenses(shoppers[i].id).toStringAsFixed(0)}',
                                    ),
                                    if (i < shoppers.length - 1)
                                      Divider(
                                        color: context.khata.border,
                                        height: 1,
                                        indent: KhataSpace.lg,
                                        endIndent: KhataSpace.lg,
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          if (byCategory.isNotEmpty) ...[
                            const SizedBox(height: KhataSpace.xl),
                            const KhataSectionHeader(
                              title: 'Expense by Category',
                            ),
                            const SizedBox(height: KhataSpace.md),
                            KhataCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  for (int i = 0;
                                      i < byCategory.entries.length;
                                      i++) ...[
                                    Builder(
                                      builder: (context) {
                                        final entry =
                                            byCategory.entries.elementAt(i);
                                        return _KeyValueRow(
                                          leading: Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                              color: context.khata.primarySoft,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: ExcludeSemantics(
                                              child: Icon(
                                                Icons.label_outline,
                                                size: 16,
                                                color: context.khata.primaryInk,
                                              ),
                                            ),
                                          ),
                                          label: entry.key,
                                          value:
                                              '৳${entry.value.toStringAsFixed(2)}',
                                          valueColor: context.khata.primaryInk,
                                        );
                                      },
                                    ),
                                    if (i < byCategory.entries.length - 1)
                                      Divider(
                                        color: context.khata.border,
                                        height: 1,
                                        indent: KhataSpace.lg,
                                        endIndent: KhataSpace.lg,
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _SummaryOverviewCard extends StatelessWidget {
  final String monthLabel;
  final double totalMeals;
  final double totalExpenses;
  final double mealRate;

  const _SummaryOverviewCard({
    required this.monthLabel,
    required this.totalMeals,
    required this.totalExpenses,
    required this.mealRate,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KhataBadge(label: monthLabel, tone: KhataBadgeTone.primary),
          const SizedBox(height: KhataSpace.md),
          Text(
            'Meal Rate (per meal)',
            style: textTheme.bodySmall?.copyWith(color: khata.mutedForeground),
          ),
          const SizedBox(height: 2),
          Text(
            '৳${mealRate.toStringAsFixed(4)}',
            style: context.khataAmountStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: khata.foreground,
              height: 1.15,
            ),
          ),
          const SizedBox(height: KhataSpace.lg),
          Divider(color: khata.border, height: 1),
          const SizedBox(height: KhataSpace.md),
          Row(
            children: [
              Expanded(
                child: _OverviewMetric(
                  label: 'Total Meals',
                  value: totalMeals.toStringAsFixed(2),
                ),
              ),
              Container(
                width: 1,
                height: 32,
                color: khata.border,
                margin: const EdgeInsets.symmetric(horizontal: KhataSpace.md),
              ),
              Expanded(
                child: _OverviewMetric(
                  label: 'Total Expenses',
                  value: '৳${totalExpenses.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewMetric extends StatelessWidget {
  final String label;
  final String value;

  const _OverviewMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.khataText.bodySmall?.copyWith(
            color: khata.mutedForeground,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: context.khataAmountStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _SummaryMemberCard extends StatelessWidget {
  final Member member;
  final double meals;
  final double grossCost;
  final double paid;
  final double balance;

  const _SummaryMemberCard({
    super.key,
    required this.member,
    required this.meals,
    required this.grossCost,
    required this.paid,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      padding: const EdgeInsets.all(KhataSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              KhataAvatar(name: member.name, radius: 18),
              const SizedBox(width: KhataSpace.md),
              Expanded(
                child: Text(
                  member.name,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: KhataSpace.sm),
              KhataStatusChip(balance: balance),
            ],
          ),
          const SizedBox(height: KhataSpace.md),
          Divider(color: khata.border, height: 1),
          const SizedBox(height: KhataSpace.md),
          Row(
            children: [
              Expanded(
                child: _CellStat(
                  label: 'Meals',
                  value: meals.toStringAsFixed(2),
                ),
              ),
              Expanded(
                child: _CellStat(
                  label: 'Meal Cost',
                  value: '৳${grossCost.toStringAsFixed(2)}',
                ),
              ),
              Expanded(
                child: _CellStat(
                  label: 'Paid',
                  value: '৳${paid.toStringAsFixed(2)}',
                  valueColor: khata.advance,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CellStat extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _CellStat({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.khataText.labelSmall?.copyWith(
            color: khata.mutedForeground,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.khataAmountStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: valueColor ?? khata.foreground,
          ),
        ),
      ],
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  final Widget leading;
  final String label;
  final String value;
  final Color? valueColor;

  const _KeyValueRow({
    required this.leading,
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
        children: [
          leading,
          const SizedBox(width: KhataSpace.md),
          Expanded(
            child: Text(
              label,
              style: context.khataText.titleSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: KhataSpace.sm),
          Text(
            value,
            style: context.khataAmountStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor ?? khata.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
