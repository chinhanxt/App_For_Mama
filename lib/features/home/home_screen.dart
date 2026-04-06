import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/widgets/friendly_ui.dart';
import '../../core/state/app_controller.dart';
import '../../core/state/app_scope.dart';
import '../../core/utils/business_date.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);

    return ScreenShell(
      title: 'Chào ngày mới',
      subtitle: 'Mình giúp bạn ghi món nhanh, gọn và nhẹ đầu hơn.',
      trailing: IconButton.filledTonal(
        onPressed: controller.signOut,
        icon: const Icon(Icons.logout_rounded),
      ),
      child: ListView(
        children: [
          StatusBanner(
            message: controller.errorMessage.isNotEmpty
                ? controller.errorMessage
                : controller.statusMessage,
            error: controller.errorMessage.isNotEmpty,
          ),
          SummaryStatCard(
            label: 'Ngày đang xem',
            value: BusinessDate.fullLabel(controller.selectedDate),
            icon: Icons.calendar_month_rounded,
          ),
          const SizedBox(height: 14),
          const SizedBox(height: 14),
          SoftCard(
            backgroundColor: AppPalette.peach,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hôm nay mình bán thế nào rồi?',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Mở danh sách món để cập nhật ngay, mọi thao tác đều được giữ nhé.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () => controller.setTab(AppTab.entry),
                  child: const Text('Nhập hôm nay'),
                ),
                if (controller.allMenuItems.length < 5) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppPalette.coral,
                      side: const BorderSide(color: AppPalette.coral),
                    ),
                    onPressed: controller.importMenuFromData,
                    icon: const Icon(Icons.auto_awesome),
                    label: const Text('Tự động nạp thực đơn mẫu (60+ món)'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: SoftCard(
                  onTap: () => controller.setTab(AppTab.reports),
                  child: const _QuickLink(
                    icon: Icons.insert_chart_rounded,
                    title: 'Báo cáo',
                    subtitle: 'Xem tổng theo ngày, tháng, năm',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SoftCard(
                  onTap: () => controller.setTab(AppTab.menu),
                  child: const _QuickLink(
                    icon: Icons.tapas_rounded,
                    title: 'Danh mục',
                    subtitle: 'Thêm, sửa, tìm món',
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

class _QuickLink extends StatelessWidget {
  const _QuickLink({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: AppPalette.sky,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: AppPalette.warmInk),
        ),
        const SizedBox(height: 14),
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(subtitle, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
