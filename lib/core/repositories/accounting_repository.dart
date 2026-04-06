import '../models/daily_item_total.dart';
import '../models/menu_item_model.dart';

abstract class AccountingRepository {
  Future<void> ensureOwnerProfile({required String email});
  Future<List<MenuItemModel>> fetchMenuItems({bool includeArchived = false});
  Stream<List<MenuItemModel>> menuItemsStream();
  Future<void> saveMenuItem(MenuItemModel item);
  Future<void> setMenuItemActive(String itemId, bool isActive);
  Future<void> deleteMenuItem(String itemId);
  Future<Map<String, DailyItemTotal>> fetchDailyTotals(DateTime businessDate);
  Stream<Map<String, DailyItemTotal>> dailyTotalsStream(DateTime businessDate);
  Future<List<DailyItemTotal>> fetchTotalsByMonth(int monthKey);
  Future<List<DailyItemTotal>> fetchTotalsByYear(int yearKey);
  Future<void> upsertDailyTotal({
    required DateTime businessDate,
    required MenuItemModel item,
    required int quantity,
  });
}
