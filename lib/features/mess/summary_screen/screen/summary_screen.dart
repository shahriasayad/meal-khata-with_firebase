import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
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
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(l10n.summaryMonthTitle(controller.monthLabel))),
        actions: [
          KhataIconButton(
            icon: Icons.picture_as_pdf_outlined,
            tooltip: l10n.exportPdfTooltip,
            color: khata.primaryInk,
            onPressed: controller.exportPdf,
          ),
        ],
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          final memberList = controller.members;
          final currency = controller.currencySymbol;
          final totalMeals = controller.totalMeals;
          final totalExpenses = controller.totalExpenses;
          final rate = controller.mealRate;
          final byCategory = controller.categoryBreakdown().entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));
          final isSyncLoading = controller.isSyncLoading;
          final syncError = controller.syncError;
          final shoppers = memberList
              .where((m) => controller.memberShoppingExpenses(m.id) > 0)
              .toList();
          final formattedMemberCount = KhataFormatters.formatInt(
            memberList.length,
            locale,
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: gutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    KhataSyncBanner(
                      isLoading: isSyncLoading,
                      errorMessage: syncError,
                      onRetry: controller.retrySync,
                      margin: const EdgeInsets.only(
                        top: KhataSpace.sm,
                        bottom: KhataSpace.sm,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(
                        top: KhataSpace.xs,
                        bottom: KhataSpace.sm,
                      ),
                      child: KhataMonthSwitcher(
                        label: controller.monthLabel,
                        onPrevious: controller.prevMonth,
                        onNext: controller.nextMonth,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: memberList.isEmpty
                    ? KhataEmptyState(
                        icon: Icons.summarize_outlined,
                        title: l10n.noDataYetTitle,
                        message: l10n.noDataSummaryMessage,
                      )
                    : ListView(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          KhataSpace.sm,
                          gutter,
                          KhataSpace.xxl,
                        ),
                        children: [
                          // Print-inspired Statement Masthead
                          _StatementHeaderBlock(
                            monthLabel: controller.monthLabel,
                            currencySymbol: currency,
                            totalMeals: totalMeals,
                            totalExpenses: totalExpenses,
                            mealRate: rate,
                            onExportPdf: controller.exportPdf,
                          ),

                          const SizedBox(height: KhataSpace.xl),

                          // Structured Member Statement Table
                          KhataSectionHeader(
                            eyebrow: l10n.settlementSheetEyebrow,
                            title: l10n.perMemberSummaryTitle,
                            subtitle: memberList.length == 1
                                ? l10n.memberCountSingle(formattedMemberCount)
                                : l10n.membersCountFormatted(
                                    formattedMemberCount,
                                  ),
                          ),
                          const SizedBox(height: KhataSpace.md),
                          KhataLedgerSheet(
                            dividerIndent: 0,
                            dividerEndIndent: 0,
                            children: [
                              for (final member in memberList)
                                _StatementMemberRow(
                                  key: ValueKey(member.id),
                                  currencySymbol: currency,
                                  member: member,
                                  meals: controller.memberMeals(member.id),
                                  grossCost: controller.memberGrossCost(
                                    member.id,
                                  ),
                                  paid: controller.memberPaid(member.id),
                                  balance: controller.memberBalance(member.id),
                                ),
                            ],
                          ),

                          // Visual Category Breakdown with Proportional Bars
                          if (byCategory.isNotEmpty) ...[
                            const SizedBox(height: KhataSpace.xl),
                            KhataSectionHeader(
                              eyebrow: l10n.outflowShareEyebrow,
                              title: l10n.expenseByCategoryTitle,
                            ),
                            const SizedBox(height: KhataSpace.md),
                            KhataLedgerSheet(
                              children: [
                                for (final entry in byCategory)
                                  _CategoryStatementRow(
                                    currencySymbol: currency,
                                    category: KhataL10nMapper.categoryLabel(
                                      entry.key,
                                      l10n,
                                    ),
                                    amount: entry.value,
                                    fraction: totalExpenses > 0
                                        ? entry.value / totalExpenses
                                        : 0.0,
                                  ),
                              ],
                            ),
                          ],

                          // Shopping Expenses per Member
                          if (shoppers.isNotEmpty) ...[
                            const SizedBox(height: KhataSpace.xl),
                            KhataSectionHeader(
                              eyebrow: l10n.bazaarContributionsEyebrow,
                              title: l10n.shoppingExpensesPerMemberTitle,
                            ),
                            const SizedBox(height: KhataSpace.md),
                            KhataLedgerSheet(
                              children: [
                                for (final shopper in shoppers)
                                  _KeyValueRow(
                                    leading: KhataAvatar(
                                      name: shopper.name,
                                      radius: 16,
                                      tone: KhataBadgeTone.expense,
                                    ),
                                    label: shopper.name,
                                    value: KhataFormatters.formatCurrency(
                                      controller.memberShoppingExpenses(
                                        shopper.id,
                                      ),
                                      currency,
                                      locale,
                                    ),
                                  ),
                              ],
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

class _StatementHeaderBlock extends StatelessWidget {
  final String monthLabel;
  final String currencySymbol;
  final double totalMeals;
  final double totalExpenses;
  final double mealRate;
  final VoidCallback onExportPdf;

  const _StatementHeaderBlock({
    required this.monthLabel,
    required this.currencySymbol,
    required this.totalMeals,
    required this.totalExpenses,
    required this.mealRate,
    required this.onExportPdf,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: khata.masthead,
        borderRadius: BorderRadius.circular(KhataRadius.bento),
        border: Border.all(color: khata.mastheadBorder),
        boxShadow: khata.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: khata.mastheadSurface,
                    borderRadius: BorderRadius.circular(KhataRadius.pill),
                    border: Border.all(color: khata.mastheadBorder),
                  ),
                  child: Text(
                    context.isBangla ? monthLabel : monthLabel.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall?.copyWith(
                      color: khata.mastheadForeground,
                      letterSpacing: context.isBangla ? 0 : 0.7,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: KhataSpace.sm),
              TextButton.icon(
                onPressed: onExportPdf,
                style: TextButton.styleFrom(
                  foregroundColor: khata.expense,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                label: Text(l10n.pdfButtonLabel),
              ),
            ],
          ),
          const SizedBox(height: KhataSpace.md),
          Text(
            l10n.mealRateExact,
            style: textTheme.labelSmall?.copyWith(
              color: khata.mastheadMuted,
              letterSpacing: context.isBangla ? 0 : 0.9,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            KhataFormatters.formatCurrency(
              mealRate,
              currencySymbol,
              locale,
              fractionDigits: 4,
            ),
            style: context.khataAmountStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: khata.mastheadForeground,
              height: 1.1,
            ),
          ),
          const SizedBox(height: KhataSpace.lg),
          Divider(color: khata.mastheadBorder, height: 1),
          const SizedBox(height: KhataSpace.md),
          Row(
            children: [
              Expanded(
                child: _StatementKpi(
                  label: l10n.totalMeals,
                  value: KhataFormatters.formatFixed(
                    totalMeals,
                    locale,
                    fractionDigits: 2,
                  ),
                  valueColor: khata.meal,
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: khata.mastheadBorder,
                margin: const EdgeInsets.symmetric(horizontal: KhataSpace.md),
              ),
              Expanded(
                child: _StatementKpi(
                  label: l10n.totalExpenses,
                  value: KhataFormatters.formatCurrency(
                    totalExpenses,
                    currencySymbol,
                    locale,
                    fractionDigits: 2,
                  ),
                  valueColor: khata.expense,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatementKpi extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatementKpi({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.khataText.labelSmall?.copyWith(
            color: context.khata.mastheadMuted,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: context.khataAmountStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _StatementMemberRow extends StatelessWidget {
  final String currencySymbol;
  final Member member;
  final double meals;
  final double grossCost;
  final double paid;
  final double balance;

  const _StatementMemberRow({
    super.key,
    required this.currencySymbol,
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
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final status = KhataBalanceStatus.fromBalance(balance);

    return Padding(
      padding: const EdgeInsets.all(KhataSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              KhataAvatar(
                name: member.name,
                radius: 17,
                tone: switch (status) {
                  KhataBalanceStatus.due => KhataBadgeTone.due,
                  KhataBalanceStatus.advance => KhataBadgeTone.advance,
                  KhataBalanceStatus.settled => KhataBadgeTone.neutral,
                },
              ),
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
              KhataStatusChip(
                balance: balance,
                currencySymbol: currencySymbol,
              ),
            ],
          ),
          const SizedBox(height: KhataSpace.md),
          Row(
            children: [
              Expanded(
                child: _CellStat(
                  label: l10n.mealsLabel,
                  value: KhataFormatters.formatFixed(
                    meals,
                    locale,
                    fractionDigits: 2,
                  ),
                  valueColor: khata.meal,
                ),
              ),
              Expanded(
                child: _CellStat(
                  label: l10n.mealCost,
                  value: KhataFormatters.formatCurrency(
                    grossCost,
                    currencySymbol,
                    locale,
                    fractionDigits: 2,
                  ),
                ),
              ),
              Expanded(
                child: _CellStat(
                  label: l10n.paidLabel,
                  value: KhataFormatters.formatCurrency(
                    paid,
                    currencySymbol,
                    locale,
                    fractionDigits: 2,
                  ),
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

class _CategoryStatementRow extends StatelessWidget {
  final String currencySymbol;
  final String category;
  final double amount;
  final double fraction;

  const _CategoryStatementRow({
    required this.currencySymbol,
    required this.category,
    required this.amount,
    required this.fraction,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final locale = context.khataLocale;
    final pct = KhataFormatters.formatFixed(fraction * 100, locale);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.lg,
        vertical: KhataSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.khataText.titleSmall,
                ),
              ),
              const SizedBox(width: KhataSpace.sm),
              Text(
                '$pct%',
                style: context.khataAmountStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: khata.mutedForeground,
                ),
              ),
              const SizedBox(width: KhataSpace.sm),
              Text(
                KhataFormatters.formatCurrency(
                  amount,
                  currencySymbol,
                  locale,
                  fractionDigits: 2,
                ),
                style: context.khataAmountStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: khata.expense,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          KhataProportionBar(
            fraction: fraction,
            fillColor: khata.expense,
            trackColor: khata.expenseBg,
            height: 6,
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
            letterSpacing: 0,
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

  const _KeyValueRow({
    required this.leading,
    required this.label,
    required this.value,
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
              color: khata.foreground,
            ),
          ),
        ],
      ),
    );
  }
}
