import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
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
  final double horizontalPadding;

  const MealHistorySpreadsheet({
    super.key,
    required this.reportData,
    this.horizontalPadding = KhataSpace.lg,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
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
        KhataCard(
          padding: EdgeInsets.zero,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fixed Date Column
              SizedBox(
                width: 118,
                child: Column(
                  children: [
                    Container(
                      color: khata.primary,
                      child: const _HeaderCell(label: 'Date', width: 118),
                    ),
                    for (int index = 0;
                        index < reportData.rows.length;
                        index++)
                      Container(
                        color: index.isEven ? khata.card : khata.muted,
                        child: _BodyCell(
                          label: reportData.rows[index].date,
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
                        for (int index = 0;
                            index < reportData.rows.length;
                            index++)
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
        const SizedBox(height: KhataSpace.md),
        MealHistorySummaryCard(summary: reportData.summary),
      ],
    );
  }
}

class MealHistorySummaryCard extends StatelessWidget {
  final MealHistoryReportSummary summary;

  const MealHistorySummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;

    return KhataCard(
      color: khata.muted,
      elevated: false,
      padding: const EdgeInsets.all(KhataSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const KhataSectionHeader(title: 'Monthly Summary'),
          const SizedBox(height: KhataSpace.md),
          _SummaryLine(
            label: 'Total meals',
            value: summary.totalMeals.toStringAsFixed(2),
          ),
          Divider(color: khata.border, height: 18),
          _SummaryLine(
            label: 'Total meal cost',
            value: '৳${summary.totalMealCost.toStringAsFixed(2)}',
          ),
          Divider(color: khata.border, height: 18),
          _SummaryLine(
            label: 'Average meal rate',
            value: '৳${summary.averageMealRate.toStringAsFixed(4)}',
          ),
          Divider(color: khata.border, height: 18),
          _SummaryLine(
            label: 'Total active days',
            value: summary.totalActiveDays.toString(),
          ),
        ],
      ),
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
    return Container(
      color: context.khata.primary,
      child: Row(
        children: [
          ...members.map(
            (member) => _HeaderCell(label: member.name, width: memberCellWidth),
          ),
          const _HeaderCell(label: 'Daily Total', width: 110),
          const _HeaderCell(label: 'Meal Rate', width: 110),
          const _HeaderCell(label: 'Meal Cost', width: 112),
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

    return Container(
      color: isEvenRow ? khata.card : khata.muted,
      child: Row(
        children: [
          ...members.map(
            (member) => _BodyCell(
              label: row.mealsByMember[member.id]?.toStringAsFixed(2) ?? '0.00',
              width: memberCellWidth,
            ),
          ),
          _BodyCell(label: row.dailyTotal.toStringAsFixed(2), width: 110),
          _BodyCell(label: row.mealRate.toStringAsFixed(4), width: 110),
          _BodyCell(
            label: row.mealCost.toStringAsFixed(2),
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
          right: BorderSide(color: khata.onPrimary.withValues(alpha: 0.2)),
          bottom: BorderSide(color: khata.onPrimary.withValues(alpha: 0.2)),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: context.khataText.labelMedium?.copyWith(
          color: khata.onPrimary,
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

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: context.khataText.bodySmall?.copyWith(
              color: khata.mutedForeground,
            ),
          ),
        ),
        Text(
          value,
          style: context.khataAmountStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: khata.foreground,
          ),
        ),
      ],
    );
  }
}
