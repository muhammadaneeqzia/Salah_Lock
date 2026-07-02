/// Rotating Quranic verses & hadith for the home inspiration card.
class DailyInspiration {
  const DailyInspiration({
    required this.text,
    required this.source,
    required this.type,
  });

  final String text;
  final String source;
  final String type; // quran | hadith

  static List<DailyInspiration> get all => _items;

  static DailyInspiration forDay(DateTime date) {
    final index = date.difference(DateTime(2024, 1, 1)).inDays % _items.length;
    return _items[index.abs()];
  }

  static const _items = [
    DailyInspiration(
      text: 'Indeed, prayer prohibits immorality and wrongdoing.',
      source: 'Qur\'an 29:45',
      type: 'quran',
    ),
    DailyInspiration(
      text: 'The first matter that the servant will be brought to account for is the prayer.',
      source: 'Sunan al-Tirmidhi',
      type: 'hadith',
    ),
    DailyInspiration(
      text: 'And seek help through patience and prayer.',
      source: 'Qur\'an 2:45',
      type: 'quran',
    ),
    DailyInspiration(
      text: 'Whoever maintains the prayers will have light on the Day of Resurrection.',
      source: 'Sahih Muslim',
      type: 'hadith',
    ),
    DailyInspiration(
      text: 'Successful indeed are the believers — those who are humble in their prayers.',
      source: 'Qur\'an 23:1-2',
      type: 'quran',
    ),
    DailyInspiration(
      text: 'The coolness of my eyes is in prayer.',
      source: 'Sunan an-Nasa\'i',
      type: 'hadith',
    ),
    DailyInspiration(
      text: 'Guard strictly the prayers, especially the middle prayer.',
      source: 'Qur\'an 2:238',
      type: 'quran',
    ),
  ];
}
