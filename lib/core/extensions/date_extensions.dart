extension DateOnly on DateTime {
  DateTime get dateOnly => DateTime(year, month, day);

  /// Moves by whole calendar days. Unlike `add(Duration(days: n))` this keeps
  /// the wall-clock time across daylight-saving changes.
  DateTime addCalendarDays(int days) {
    return DateTime(
      year,
      month,
      day + days,
      hour,
      minute,
      second,
      millisecond,
      microsecond,
    );
  }
}
