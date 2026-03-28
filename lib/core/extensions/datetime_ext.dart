extension DateTimeExt on DateTime {
  /// Returns date normalized to midnight (00:00:00)
  DateTime get dateOnly => DateTime(year, month, day);

  /// Check if same day as another date
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  /// Days between this date and another
  int daysBetween(DateTime other) {
    return dateOnly.difference(other.dateOnly).inDays.abs();
  }

  /// Format as ISO date string (YYYY-MM-DD)
  String toDateString() {
    return '${year.toString().padLeft(4, '0')}-'
        '${month.toString().padLeft(2, '0')}-'
        '${day.toString().padLeft(2, '0')}';
  }

  /// Add months
  DateTime addMonths(int months) {
    var newMonth = month + months;
    var newYear = year;
    while (newMonth > 12) {
      newMonth -= 12;
      newYear++;
    }
    while (newMonth < 1) {
      newMonth += 12;
      newYear--;
    }
    final maxDay = DateTime(newYear, newMonth + 1, 0).day;
    return DateTime(newYear, newMonth, day > maxDay ? maxDay : day);
  }
}
