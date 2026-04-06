import 'package:flutter/material.dart';

import '../../app/widgets/friendly_ui.dart';
import '../../core/models/menu_item_model.dart';
import '../../core/state/app_scope.dart';
import 'menu_form_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return ScreenShell(
      title: 'Danh mục món',
      subtitle: 'Thêm, sửa, ẩn món và sắp xếp cho thao tác mỗi ngày.',
      trailing: FilledButton.tonalIcon(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const MenuFormScreen()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Thêm'),
      ),
      child: Column(
        children: [
          StatusBanner(
            message: controller.errorMessage.isNotEmpty
                ? controller.errorMessage
                : controller.statusMessage,
            error: controller.errorMessage.isNotEmpty,
          ),
          TextField(
            onChanged: controller.setMenuSearch,
            decoration: const InputDecoration(
              hintText: 'Tìm theo tên món',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              FilterChip(
                label: const Text('Hiện món đã ẩn'),
                selected: controller.showArchived,
                onSelected: controller.setShowArchived,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (controller.categories.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Tất cả'),
                    selected: controller.menuSelectedCategory == null,
                    onSelected: (val) => controller.setMenuSelectedCategory(null),
                  ),
                  const SizedBox(width: 8),
                  ...controller.categories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: controller.menuSelectedCategory == cat,
                        onSelected: (val) =>
                            controller.setMenuSelectedCategory(val ? cat : null),
                      ),
                    );
                  }),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: controller.visibleMenuItems.isEmpty
                ? FriendlyEmptyState(
                    title: 'Danh mục của bạn đang trống',
                    subtitle: 'Thêm món đầu tiên để bắt đầu ghi sổ nhé.',
                    icon: Icons.tapas_rounded,
                    action: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const MenuFormScreen(),
                          ),
                        );
                      },
                      child: const Text('Thêm món đầu tiên'),
                    ),
                    secondaryAction: OutlinedButton(
                      onPressed: controller.importMenuFromData,
                      child: const Text('Nạp mẫu thực đơn'),
                    ),
                  )
                : ListView.separated(
                    itemCount: controller.visibleMenuItems.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (itemContext, index) {
                      final item = controller.visibleMenuItems[index];
                      return MenuItemCard(
                        item: item,
                        onEdit: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MenuFormScreen(item: item),
                            ),
                          );
                        },
                        onArchive: () => controller.toggleArchive(item),
                        onDelete: () => _confirmDelete(context, item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, MenuItemModel item) async {
    final controller = AppScope.of(context, listen: false);
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa danh mục?'),
          content: Text(
            'Món "${item.name}" sẽ bị xóa khỏi danh mục và các số lượng đã ghi cho món này cũng sẽ bị xóa.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (shouldDelete == true) {
      await controller.deleteMenuItem(item);
    }
  }
}
