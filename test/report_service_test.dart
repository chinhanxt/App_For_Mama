import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/core/models/daily_item_total.dart';
import 'package:my_app/core/models/menu_item_model.dart';
import 'package:my_app/core/services/report_service.dart';

void main() {
  const reportService = ReportService();

  test('buildEntryItems returns zero for active items without totals', () {
    final menuItems = [
      MenuItemModel.create(id: 'lau', name: 'Lau', unit: 'cai', sortOrder: 1),
      MenuItemModel.create(
        id: 'khoai',
        name: 'Khoai tay chien',
        unit: 'phan',
        sortOrder: 2,
      ),
    ];

    final results = reportService.buildEntryItems(
      menuItems: menuItems,
      totals: const {},
    );

    expect(results.length, 2);
    expect(results.first.menuItem.id, 'lau');
    expect(results.first.quantity, 0);
    expect(results.last.quantity, 0);
  });

  test('aggregate keeps historical snapshot names and sums by item', () {
    final totals = [
      const DailyItemTotal(
        id: '20260406_lau',
        dateKey: 20260406,
        monthKey: 202604,
        yearKey: 2026,
        itemId: 'lau',
        itemNameSnapshot: 'Lau',
        unitSnapshot: 'cai',
        quantity: 10,
      ),
      const DailyItemTotal(
        id: '20260407_lau',
        dateKey: 20260407,
        monthKey: 202604,
        yearKey: 2026,
        itemId: 'lau',
        itemNameSnapshot: 'Lau',
        unitSnapshot: 'cai',
        quantity: 5,
      ),
      const DailyItemTotal(
        id: '20260407_tom',
        dateKey: 20260407,
        monthKey: 202604,
        yearKey: 2026,
        itemId: 'tom',
        itemNameSnapshot: 'Tom',
        unitSnapshot: 'dia',
        quantity: 4,
      ),
    ];

    final results = reportService.aggregate(totals);

    expect(results.length, 2);
    expect(results.first.itemName, 'Lau');
    expect(results.first.quantity, 15);
    expect(results.last.itemName, 'Tom');
    expect(results.last.quantity, 4);
  });

  test('manual sample data matches expected day month and year totals', () {
    final todayTotals = {
      'lau': const DailyItemTotal(
        id: '20260406_lau',
        dateKey: 20260406,
        monthKey: 202604,
        yearKey: 2026,
        itemId: 'lau',
        itemNameSnapshot: 'Lau',
        unitSnapshot: 'cai',
        quantity: 10,
      ),
      'khoai': const DailyItemTotal(
        id: '20260406_khoai',
        dateKey: 20260406,
        monthKey: 202604,
        yearKey: 2026,
        itemId: 'khoai',
        itemNameSnapshot: 'Khoai tay chien',
        unitSnapshot: 'phan',
        quantity: 5,
      ),
      'tom': const DailyItemTotal(
        id: '20260406_tom',
        dateKey: 20260406,
        monthKey: 202604,
        yearKey: 2026,
        itemId: 'tom',
        itemNameSnapshot: 'Tom',
        unitSnapshot: 'dia',
        quantity: 4,
      ),
    };

    final dayReport = reportService.buildDayReport(todayTotals);
    final monthReport = reportService.aggregate(todayTotals.values.toList());
    final yearReport = reportService.aggregate(todayTotals.values.toList());

    expect(dayReport.map((item) => item.quantity), orderedEquals([10, 5, 4]));
    expect(monthReport.map((item) => item.quantity), orderedEquals([10, 5, 4]));
    expect(yearReport.map((item) => item.quantity), orderedEquals([10, 5, 4]));
  });
}
