/// Approximate Hijri date for in-app display (confirm with local moon sighting).
class HijriDate {
  const HijriDate({
    required this.day,
    required this.month,
    required this.year,
    required this.monthName,
  });

  final int day;
  final int month;
  final int year;
  final String monthName;

  static const _months = [
    'Muharram',
    'Safar',
    'Rabi al-awwal',
    'Rabi al-thani',
    'Jumada al-awwal',
    'Jumada al-thani',
    'Rajab',
    'Sha\'ban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qi\'dah',
    'Dhu al-Hijjah',
  ];

  static HijriDate fromGregorian(DateTime g) {
    final epoch = DateTime(622, 7, 16);
    final days = g.difference(epoch).inDays;
    if (days < 0) {
      return HijriDate(day: 1, month: 1, year: 1, monthName: _months[0]);
    }

    var hYear = (days / 354.367).floor() + 1;
    var rem = days - ((hYear - 1) * 354.367).floor();
    var hMonth = (rem / 29.53).floor() + 1;
    var hDay = (rem % 29.53).floor() + 1;

    if (hMonth > 12) {
      hMonth = 12;
      hDay = 29;
    }
    if (hDay > 30) hDay = 30;
    if (hDay < 1) hDay = 1;
    if (hMonth < 1) hMonth = 1;

    return HijriDate(
      day: hDay,
      month: hMonth,
      year: hYear,
      monthName: _months[hMonth - 1],
    );
  }

  String get formatted => '$day $monthName $year AH';
}
