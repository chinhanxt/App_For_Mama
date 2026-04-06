import 'package:intl/intl.dart';

class BusinessDate {
  static DateTime normalize(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static int dateKey(DateTime value) {
    final date = normalize(value);
    return (date.year * 10000) + (date.month * 100) + date.day;
  }

  static int monthKey(DateTime value) {
    final date = normalize(value);
    return (date.year * 100) + date.month;
  }

  static int yearKey(DateTime value) => normalize(value).year;

  static String docId(DateTime date, String itemId) {
    return '${dateKey(date)}_$itemId';
  }

  static String fullLabel(DateTime value) {
    return DateFormat('dd/MM/yyyy').format(normalize(value));
  }

  static String monthLabel(DateTime value) {
    return DateFormat('MM/yyyy').format(normalize(value));
  }

  static String yearLabel(DateTime value) {
    return DateFormat('yyyy').format(normalize(value));
  }
}
