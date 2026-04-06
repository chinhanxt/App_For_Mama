import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/core/utils/business_date.dart';

void main() {
  test('docId is stable for same date and item', () {
    final date = DateTime(2026, 4, 6, 23, 45);
    expect(
      BusinessDate.docId(date, 'lau'),
      BusinessDate.docId(DateTime(2026, 4, 6, 1), 'lau'),
    );
  });

  test('docId changes across day or item', () {
    expect(
      BusinessDate.docId(DateTime(2026, 4, 6), 'lau'),
      isNot(BusinessDate.docId(DateTime(2026, 4, 7), 'lau')),
    );
    expect(
      BusinessDate.docId(DateTime(2026, 4, 6), 'lau'),
      isNot(BusinessDate.docId(DateTime(2026, 4, 6), 'tom')),
    );
  });
}
