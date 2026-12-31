import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../controller/meal_history_report_controller.dart';
import '../widgets/meal_history_report_widgets.dart';

class MealHistoryReportScreen extends StatelessWidget {
  const MealHistoryReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MealHistoryReportController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);
    final khata = context.khata;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.mealHistoryTitle),
        actions: [
          KhataIconButton(
            icon: Icons.picture_as_pdf_outlined,
            tooltip: l10n.exportPdfTooltip,
            color: khata.primaryInk,
            onPressed: controller.exportPdf,
          ),
          KhataIconButton(
            icon: Icons.share_outlined,
            tooltip: l10n.sharePdfTooltip,
            color: khata.foreground,
            onPressed: controller.sharePdf,
          ),
        ],
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          final report = controller.reportData.value;
          final isSyncLoading = controller.isSyncLoading;
          final syncError = controller.syncError;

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
                      isLoading: isSyncLoading,
                      errorMessage: syncError,
                      onRetry: controller.retrySync,
                      margin: const EdgeInsets.only(bottom: KhataSpace.md),
                    ),
                    MealHistoryMonthBanner(
                      monthLabel: controller.monthLabel,
                      onPreviousMonth: controller.prevMonth,
                      onNextMonth: controller.nextMonth,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: (report == null || report.rows.isEmpty)
                    ? KhataEmptyState(
                        icon: Icons.table_view_outlined,
                        title: l10n.noMealRecordsTitle,
                        message: l10n.noMealRecordsMessage,
                      )
                    : MealHistorySpreadsheet(
                        reportData: report,
                        currencySymbol: controller.currencySymbol,
                        horizontalPadding: gutter,
                      ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
