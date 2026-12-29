import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/mess_widgets.dart';
import '../controller/meal_history_report_controller.dart';
import '../widgets/meal_history_report_widgets.dart';

class MealHistoryReportScreen extends StatelessWidget {
  const MealHistoryReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MealHistoryReportController.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Export PDF',
            onPressed: controller.exportPdf,
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share PDF',
            onPressed: controller.sharePdf,
          ),
        ],
      ),
      body: Obx(() {
        final report = controller.reportData.value;
        final isSyncLoading = controller.isSyncLoading;
        final syncError = controller.syncError;

        return Column(
          children: [
            if (isSyncLoading) const LinearProgressIndicator(minHeight: 2),
            if (syncError != null)
              Container(
                width: double.infinity,
                color: Colors.red.withValues(alpha: 0.10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 18,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        syncError,
                        style: const TextStyle(fontSize: 12, color: Colors.red),
                      ),
                    ),
                    TextButton(
                      onPressed: controller.retrySync,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            MealHistoryMonthBanner(
              monthLabel: controller.monthLabel,
              onPreviousMonth: controller.prevMonth,
              onNextMonth: controller.nextMonth,
            ),
            Expanded(
              child: (report == null || report.rows.isEmpty)
                  ? const AppEmptyHint(
                      message: 'No meal records found for this month.',
                    )
                  : MealHistorySpreadsheet(reportData: report),
            ),
          ],
        );
      }),
    );
  }
}
