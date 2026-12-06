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

  static String todayIsoDate() {
    final now = DateTime.now();
    return formatIsoDate(now.year, now.month, now.day);
  }

  static String isoDateOffset(int days) {
    final target = DateTime.now().add(Duration(days: days));
    return formatIsoDate(target.year, target.month, target.day);
  }

  static String nowIsoTimestamp() => DateTime.now().toIso8601String();

  static String formatDisplayDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw.trim();
    final local = parsed.toLocal();
    return formatIsoDate(local.year, local.month, local.day);
  }

  static String formatDisplayDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw.trim();
    final local = parsed.toLocal();
    final date = formatIsoDate(local.year, local.month, local.day);
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$date · $hh:$mm';
  }
}
