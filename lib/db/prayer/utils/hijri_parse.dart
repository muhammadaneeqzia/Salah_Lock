/// Parse Hijri fields from Aladhan API `date.hijri` payload.
abstract final class HijriParse {
  static int monthNumber(Map<String, dynamic>? hijri) {
    if (hijri == null) return 1;
    final m = hijri['month'];
    if (m is Map) return (m['number'] as num?)?.toInt() ?? 1;
    return int.tryParse(m?.toString() ?? '') ?? 1;
  }

  static int day(Map<String, dynamic>? hijri) {
    if (hijri == null) return 1;
    return int.tryParse(hijri['day']?.toString() ?? '') ?? 1;
  }

  static int year(Map<String, dynamic>? hijri) {
    if (hijri == null) return DateTime.now().year;
    return int.tryParse(hijri['year']?.toString() ?? '') ?? DateTime.now().year;
  }
}
