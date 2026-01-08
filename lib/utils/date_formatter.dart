import 'package:intl/intl.dart';

class DateFormatter {
  static String formatDate(DateTime date) {
    final formatter = DateFormat('dd/MM/yyyy', 'fr_FR');
    return formatter.format(date);
  }

  static String formatDateTime(DateTime date) {
    final formatter = DateFormat('dd/MM/yyyy HH:mm', 'fr_FR');
    return formatter.format(date);
  }

  static String formatDateLong(DateTime date) {
    final formatter = DateFormat('EEEE d MMMM yyyy', 'fr_FR');
    return formatter.format(date);
  }

  static String formatDateShort(DateTime date) {
    final formatter = DateFormat('d MMM yyyy', 'fr_FR');
    return formatter.format(date);
  }

  static String formatDateMedium(DateTime date) {
    final formatter = DateFormat('d MMMM yyyy', 'fr_FR');
    return formatter.format(date);
  }

  static String formatMonthYear(DateTime date) {
    final formatter = DateFormat('MMMM yyyy', 'fr_FR');
    return formatter.format(date);
  }

  static String formatDayMonth(DateTime date) {
    final formatter = DateFormat('d MMMM', 'fr_FR');
    return formatter.format(date);
  }
}
