import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../app/widgets/friendly_ui.dart';
import '../../core/models/report_models.dart';
import '../../core/state/app_controller.dart';
import '../../core/state/app_scope.dart';
import '../../core/utils/business_date.dart';

class DailyEntryScreen extends StatefulWidget {
  const DailyEntryScreen({super.key});

  @override
  State<DailyEntryScreen> createState() => _DailyEntryScreenState();
}

class _DailyEntryScreenState extends State<DailyEntryScreen> {
  final ItemScrollController _itemScrollController = ItemScrollController();
  String? _highlightedItemId;
  String? _activeFocusRequestId;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final entryItems = controller.entryItems;
    final pendingFocusItemId = controller.pendingEntryFocusItemId;

    if (pendingFocusItemId != null &&
        pendingFocusItemId != _activeFocusRequestId &&
        entryItems.any((item) => item.menuItem.id == pendingFocusItemId)) {
      _activeFocusRequestId = pendingFocusItemId;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _focusPendingItem(controller, entryItems, pendingFocusItemId);
      });
    }

    return ScreenShell(
      title: 'Nhập số lượng',
      subtitle: 'Mỗi món là một thao tác nhỏ, cập nhật xong là xong ngay.',
      child: Column(
        children: [
          StatusBanner(
            message: controller.errorMessage.isNotEmpty
                ? controller.errorMessage
                : controller.statusMessage,
            error: controller.errorMessage.isNotEmpty,
          ),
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
                  label: Text(BusinessDate.fullLabel(controller.selectedDate)),
                ),
              ),
            ],
          ),
          TextField(
            onChanged: controller.setEntrySearch,
            decoration: const InputDecoration(
              hintText: 'Tìm món trong danh sách',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          if (controller.categories.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Tất cả'),
                    selected: controller.entrySelectedCategory == null,
                    onSelected: (val) => controller.setEntrySelectedCategory(null),
                  ),
                  const SizedBox(width: 8),
                  ...controller.categories.map((cat) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: controller.entrySelectedCategory == cat,
                        onSelected: (val) =>
                            controller.setEntrySelectedCategory(val ? cat : null),
                      ),
                    );
                  }),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Expanded(
            child: entryItems.isEmpty
                ? FriendlyEmptyState(
                    title: 'Chưa có món nào để nhập',
                    subtitle:
                        'Thêm món trong danh mục trước, rồi quay lại đây để cập nhật số lượng nhé.',
                    icon: Icons.ramen_dining_rounded,
                    action: OutlinedButton(
                      onPressed: () => controller.setTab(AppTab.menu),
                      child: const Text('Mở danh mục món'),
                    ),
                  )
                : ScrollablePositionedList.separated(
                    itemScrollController: _itemScrollController,
                    itemCount: entryItems.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final entry = entryItems[index];
                      return QuantityCard(
                        entry: entry,
                        isHighlighted: _highlightedItemId == entry.menuItem.id,
                        onDecrease: () =>
                            controller.changeQuantity(entry.menuItem, -1),
                        onIncrease: () =>
                            controller.changeQuantity(entry.menuItem, 1),
                        onSubmitted: (value) =>
                            controller.setQuantity(entry.menuItem, value),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _focusPendingItem(
    AppController controller,
    List<EntryItemView> entryItems,
    String itemId,
  ) async {
    final itemIndex = entryItems.indexWhere((item) => item.menuItem.id == itemId);
    if (!mounted || itemIndex == -1) {
      return;
    }

    controller.consumePendingEntryFocus();
    _activeFocusRequestId = null;
    setState(() {
      _highlightedItemId = itemId;
    });

    _itemScrollController.scrollTo(
      index: itemIndex,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      alignment: 0.25,
    );

    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (!mounted || _highlightedItemId != itemId) {
      return;
    }

    setState(() {
      _highlightedItemId = null;
    });
  }
}
