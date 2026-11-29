import 'package:intl/intl.dart';

/// Formats dates the same way on every screen.
class DateFormatter {
  DateFormatter._();

  /// Nov 29, 2026
  static String date(DateTime value) => DateFormat('MMM d, yyyy').format(value);

  /// 6:30 PM
  static String time(DateTime value) => DateFormat('h:mm a').format(value);

  /// Mon, Nov 29 · 6:30 PM
  static String dayAndTime(DateTime value) =>
      '${DateFormat('EEE, MMM d').format(value)} · ${time(value)}';

  /// Nov 29, 2026 · 6:30 PM
  static String dateAndTime(DateTime value) => '${date(value)} · ${time(value)}';

  /// Whole days from [now] until [value] (negative when in the past).
  static int daysUntil(DateTime value, {DateTime? now}) {
    final start = now ?? DateTime.now();
    final from = DateTime(start.year, start.month, start.day);
    final to = DateTime(value.year, value.month, value.day);
    return to.difference(from).inDays;
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
