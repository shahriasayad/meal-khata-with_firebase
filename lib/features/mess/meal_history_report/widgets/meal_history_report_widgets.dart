import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../models/meal_history_report_data.dart';

class MealHistoryMonthBanner extends StatelessWidget {
  final String monthLabel;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const MealHistoryMonthBanner({
    super.key,
    required this.monthLabel,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  @override
  Widget build(BuildContext context) {
    return KhataMonthSwitcher(
      label: monthLabel,
      onPrevious: onPreviousMonth,
      onNext: onNextMonth,
    );
  }
}

class MealHistorySpreadsheet extends StatelessWidget {
  final MealHistoryReportData reportData;
  final String currencySymbol;
  final double horizontalPadding;

  const MealHistorySpreadsheet({
    super.key,
    required this.reportData,
    this.currencySymbol = '৳',
    this.horizontalPadding = KhataSpace.lg,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final double memberCellWidth = reportData.members.length > 4 ? 92 : 104;
    final double scrollableSheetWidth =
        (reportData.members.length * memberCellWidth) + 110 + 110 + 112;

    return ListView(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        0,
        horizontalPadding,
        KhataSpace.xxl,
      ),
      children: [
        MealHistorySummaryCard(
          summary: reportData.summary,
          currencySymbol: currencySymbol,
        ),
        const SizedBox(height: KhataSpace.md),
        KhataCard(
          padding: EdgeInsets.zero,
          elevated: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fixed Date Column
              SizedBox(
                width: 118,
                child: Column(
                  children: [
                    Container(
                      color: khata.isDark
                          ? khata.masthead
                          : khata.mastheadSurface,
                      child: _HeaderCell(
                        label: l10n.dateColumnHeader,
                        width: 118,
                      ),
                    ),
                    for (
                      int index = 0;
                      index < reportData.rows.length;
                      index++
                    )
                      Container(
                        color: index.isEven ? khata.card : khata.muted,
                        child: _BodyCell(
                          label: KhataFormatters.localizeDigits(
                            reportData.rows[index].date,
                            locale,
                          ),
                          width: 118,
                          isStrong: true,
                        ),
                      ),
                  ],
                ),
              ),
              // Horizontally scrollable member + totals columns
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: scrollableSheetWidth,
                    child: Column(
                      children: [
                        _ScrollableHeaderRow(
                          members: reportData.members,
                          memberCellWidth: memberCellWidth,
                        ),
                        for (
                          int index = 0;
                          index < reportData.rows.length;
                          index++
                        )
                          _ScrollableDataRow(
                            row: reportData.rows[index],
                            members: reportData.members,
                            memberCellWidth: memberCellWidth,
                            isEvenRow: index.isEven,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Compact 2x2 inline KPI strip placed above the spreadsheet matrix.
class MealHistorySummaryCard extends StatelessWidget {
  final MealHistoryReportSummary summary;
  final String currencySymbol;

  const MealHistorySummaryCard({
    super.key,
    required this.summary,
    this.currencySymbol = '৳',
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return KhataCard(
      color: khata.muted,
      elevated: false,
      padding: const EdgeInsets.all(KhataSpace.md),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _MatrixKpi(
                  label: l10n.totalMeals,
                  value: KhataFormatters.formatFixed(
                    summary.totalMeals,
                    locale,
                    fractionDigits: 2,
                  ),
                  valueColor: khata.meal,
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: khata.border,
                margin: const EdgeInsets.symmetric(horizontal: KhataSpace.md),
              ),
              Expanded(
                child: _MatrixKpi(
                  label: l10n.mealCost,
                  value: KhataFormatters.formatCurrency(
                    summary.totalMealCost,
                    currencySymbol,
                    locale,
                    fractionDigits: 2,
                  ),
                  valueColor: khata.expense,
                ),
              ),
            ],
          ),
          Divider(color: khata.border, height: 20),
          Row(
            children: [
              Expanded(
                child: _MatrixKpi(
                  label: l10n.avgMealRate,
                  value: KhataFormatters.formatCurrency(
                    summary.averageMealRate,
                    currencySymbol,
                    locale,
                    fractionDigits: 4,
                  ),
                ),
              ),
              Container(
                width: 1,
                height: 28,
                color: khata.border,
                margin: const EdgeInsets.symmetric(horizontal: KhataSpace.md),
              ),
              Expanded(
                child: _MatrixKpi(
                  label: l10n.activeDays,
                  value: KhataFormatters.formatInt(
                    summary.totalActiveDays,
                    locale,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MatrixKpi extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _MatrixKpi({required this.label, required this.value, this.valueColor});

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
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: valueColor ?? khata.foreground,
          ),
        ),
      ],
    );
  }
}

class _ScrollableHeaderRow extends StatelessWidget {
  final List<Member> members;
  final double memberCellWidth;

  const _ScrollableHeaderRow({
    required this.members,
    required this.memberCellWidth,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final l10n = context.l10n;
    return Container(
      color: khata.isDark ? khata.masthead : khata.mastheadSurface,
      child: Row(
        children: [
          ...members.map(
            (member) => _HeaderCell(label: member.name, width: memberCellWidth),
          ),
          _HeaderCell(label: l10n.dailyTotalColumnHeader, width: 110),
          _HeaderCell(label: l10n.mealRateColumnHeader, width: 110),
          _HeaderCell(label: l10n.mealCostColumnHeader, width: 112),
        ],
      ),
    );
  }
}

class _ScrollableDataRow extends StatelessWidget {
  final MealHistoryReportRow row;
  final List<Member> members;
  final double memberCellWidth;
  final bool isEvenRow;

  const _ScrollableDataRow({
    required this.row,
    required this.members,
    required this.memberCellWidth,
    required this.isEvenRow,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final locale = context.khataLocale;

    return Container(
      color: isEvenRow ? khata.card : khata.muted,
      child: Row(
        children: [
          ...members.map(
            (member) => _BodyCell(
              label: KhataFormatters.formatFixed(
                row.mealsByMember[member.id] ?? 0.0,
                locale,
                fractionDigits: 2,
              ),
              width: memberCellWidth,
            ),
          ),
          _BodyCell(
            label: KhataFormatters.formatFixed(
              row.dailyTotal,
              locale,
              fractionDigits: 2,
            ),
            width: 110,
          ),
          _BodyCell(
            label: KhataFormatters.formatFixed(
              row.mealRate,
              locale,
              fractionDigits: 4,
            ),
            width: 110,
          ),
          _BodyCell(
            label: KhataFormatters.formatFixed(
              row.mealCost,
              locale,
              fractionDigits: 2,
            ),
            width: 112,
            isStrong: true,
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String label;
  final double width;

  const _HeaderCell({required this.label, required this.width});

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: khata.mastheadBorder),
          bottom: BorderSide(color: khata.mastheadBorder),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: context.khataText.labelMedium?.copyWith(
          color: khata.mastheadForeground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BodyCell extends StatelessWidget {
  final String label;
  final double width;
  final bool isStrong;

  const _BodyCell({
    required this.label,
    required this.width,
    this.isStrong = false,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;

    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: khata.border),
          bottom: BorderSide(color: khata.border),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: context.khataAmountStyle(
          fontSize: 12,
          fontWeight: isStrong ? FontWeight.w700 : FontWeight.w500,
          color: khata.foreground,
        ),
      ),
    );
  }
}
