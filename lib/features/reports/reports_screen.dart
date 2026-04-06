import 'package:flutter/material.dart';

import '../../app/widgets/friendly_ui.dart';
import '../../core/state/app_controller.dart';
import '../../core/state/app_scope.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return ScreenShell(
      title: 'Báo cáo',
      subtitle: 'Tổng hợp gọn gàng để bạn nhìn một lần là hiểu.',
      trailing: controller.reportEntries.isEmpty
          ? null
          : IconButton.filledTonal(
              onPressed: controller.exportCurrentReport,
              icon: const Icon(Icons.share_rounded),
              tooltip: 'Chia sẻ báo cáo PDF',
            ),
      child: Column(
        children: [
          StatusBanner(
            message: controller.errorMessage.isNotEmpty
                ? controller.errorMessage
                : controller.statusMessage,
            error: controller.errorMessage.isNotEmpty,
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Ngày'),
                  selected: controller.reportRange == ReportRange.day,
                  onSelected: (_) => controller.setReportRange(ReportRange.day),
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text('Tháng'),
                  selected: controller.reportRange == ReportRange.month,
                  onSelected: (_) =>
                      controller.setReportRange(ReportRange.month),
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text('Năm'),
                  selected: controller.reportRange == ReportRange.year,
                  onSelected: (_) =>
                      controller.setReportRange(ReportRange.year),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: controller.selectedDate,
                      firstDate: DateTime(2024),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      await controller.setSelectedDate(picked);
                    }
                  },
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: Text(controller.reportTitle),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: controller.reportEntries.isEmpty
                ? const FriendlyEmptyState(
                    title: 'Chưa có dữ liệu cho kỳ này',
                    subtitle:
                        'Khi bạn cập nhật số lượng món, báo cáo sẽ xuất hiện ở đây ngay.',
                    icon: Icons.data_usage_rounded,
                  )
                : ListView.separated(
                    itemCount: controller.reportEntries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final entry = controller.reportEntries[index];
                      return ReportCard(
                        entry: entry,
                        onTap: () => controller.openEntryForItem(entry.itemId),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
