import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal History'),
        actions: [
          KhataIconButton(
            icon: Icons.picture_as_pdf_outlined,
            tooltip: 'Export PDF',
            color: khata.primaryInk,
            onPressed: controller.exportPdf,
          ),
          KhataIconButton(
            icon: Icons.share_outlined,
            tooltip: 'Share PDF',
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
                    ? const KhataEmptyState(
                        icon: Icons.table_view_outlined,
                        title: 'No meal records',
                        message:
                            'No meal records were found for this month.',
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
