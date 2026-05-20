extension DateTimeExtensions on DateTime {
  /// Get only the date part (no time)
  DateTime get dateOnly => DateTime(year, month, day);

  /// Check if two dates are the same day
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Check if this date is today
  bool get isToday => isSameDay(DateTime.now());

  /// Get the first day of the month
  DateTime get firstDayOfMonth => DateTime(year, month, 1);

  /// Get the last day of the month
  DateTime get lastDayOfMonth => DateTime(year, month + 1, 0);

  /// Get the start of the week (Sunday)
  DateTime get startOfWeek => subtract(Duration(days: weekday % 7));

  /// Format as "yyyy-MM-dd"
  String get toDateString =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}
