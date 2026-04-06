import '../models/daily_item_total.dart';
import '../models/menu_item_model.dart';
import '../models/report_models.dart';
import '../utils/string_utils.dart';

class ReportService {
  const ReportService();

  List<EntryItemView> buildEntryItems({
    required List<MenuItemModel> menuItems,
    required Map<String, DailyItemTotal> totals,
    String query = '',
  }) {
    final normalizedQuery = StringUtils.removeDiacritics(query.trim());
    final filtered =
        menuItems.where((item) {
          if (normalizedQuery.isEmpty) {
            return true;
          }
          final normalizedName = StringUtils.removeDiacritics(item.name);
          return normalizedName.contains(normalizedQuery);
        }).toList()..sort((a, b) {
          final order = a.sortOrder.compareTo(b.sortOrder);
          if (order != 0) {
            return order;
          }
          return a.name.compareTo(b.name);
        });

    return filtered
        .map(
          (item) => EntryItemView(
            menuItem: item,
            quantity: totals[item.id]?.quantity ?? 0,
          ),
        )
        .toList();
  }

  List<ReportEntry> buildDayReport(Map<String, DailyItemTotal> totals) {
    return totals.values
        .where((item) => item.quantity > 0)
        .map(
          (item) => ReportEntry(
            itemId: item.itemId,
            itemName: item.itemNameSnapshot,
            unit: item.unitSnapshot,
            quantity: item.quantity,
          ),
        )
        .toList()
      ..sort((a, b) => b.quantity.compareTo(a.quantity));
  }

  List<ReportEntry> aggregate(List<DailyItemTotal> totals) {
    final grouped = <String, ReportEntry>{};
    for (final item in totals.where((element) => element.quantity > 0)) {
      final existing = grouped[item.itemId];
      grouped[item.itemId] = ReportEntry(
        itemId: item.itemId,
        itemName: item.itemNameSnapshot,
        unit: item.unitSnapshot,
        quantity: (existing?.quantity ?? 0) + item.quantity,
      );
    }

    return grouped.values.toList()
      ..sort((a, b) => b.quantity.compareTo(a.quantity));
  }
}
