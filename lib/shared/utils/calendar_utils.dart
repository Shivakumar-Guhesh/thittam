class CalendarUtils {
  /// Returns a list of nullable day numbers where `null` represents leading
  /// empty cells before the 1st of the month (Sunday = index 0).
  static List<int?> buildMonthCells(int year, int month) {
    final firstWeekday = DateTime(year, month, 1).weekday; // Mon=1..Sun=7
    final leadingBlanks = firstWeekday % 7; // Sun=0, Mon=1..Sat=6
    final daysInMonth = DateTime(year, month + 1, 0).day;

    return [
      ...List<int?>.filled(leadingBlanks, null),
      for (var day = 1; day <= daysInMonth; day++) day,
    ];
  }

  static String formatIsoDate(int year, int month, int day) {
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$year-$m-$d';
  }

  static String monthPrefix(int year, int month) {
    final m = month.toString().padLeft(2, '0');
    return '$year-$m';
  }
}
