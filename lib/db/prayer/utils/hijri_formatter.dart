/// Formats Aladhan API hijri date payload for display.
abstract final class HijriFormatter {
  static String format(Map<String, dynamic>? hijri) {
    if (hijri == null || hijri.isEmpty) return '';

    final day = hijri['day']?.toString();
    final monthRaw = hijri['month'];
    final month = monthRaw is Map
        ? (monthRaw['en'] ?? monthRaw['ar'])?.toString()
        : monthRaw?.toString();
    final year = hijri['year']?.toString();

    if (day == null || month == null || year == null) return '';
    return '$day $month $year AH';
  }

  static String weekday(Map<String, dynamic>? hijri) {
    if (hijri == null) return '';
    final w = hijri['weekday'];
    if (w is Map) return (w['en'] ?? w['ar'])?.toString() ?? '';
    return w?.toString() ?? '';
  }
}
