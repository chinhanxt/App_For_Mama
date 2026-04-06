import 'menu_item_model.dart';

class EntryItemView {
  const EntryItemView({required this.menuItem, required this.quantity});

  final MenuItemModel menuItem;
  final int quantity;
}

class ReportEntry {
  const ReportEntry({
    required this.itemId,
    required this.itemName,
    required this.unit,
    required this.quantity,
  });

  final String itemId;
  final String itemName;
  final String unit;
  final int quantity;
}
