enum PrayerName {
  fajr('Fajr'),
  sunrise('Sunrise'),
  dhuhr('Dhuhr'),
  asr('Asr'),
  maghrib('Maghrib'),
  isha('Isha');

  const PrayerName(this.apiKey);

  final String apiKey;

  static PrayerName? fromApiKey(String key) {
    for (final p in PrayerName.values) {
      if (p.apiKey == key) return p;
    }
    return null;
  }

  static const List<PrayerName> salatSequence = [
    PrayerName.fajr,
    PrayerName.dhuhr,
    PrayerName.asr,
    PrayerName.maghrib,
    PrayerName.isha,
  ];
}
