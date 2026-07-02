class AdhkarItem {
  const AdhkarItem({
    required this.text,
    required this.translation,
    required this.repeat,
  });

  final String text;
  final String translation;
  final int repeat;
}

class AdhkarSection {
  const AdhkarSection({
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String title;
  final String subtitle;
  final List<AdhkarItem> items;
}

abstract final class AdhkarContent {
  static const morning = AdhkarSection(
    title: 'Morning adhkar',
    subtitle: 'After Fajr until sunrise',
    items: [
      AdhkarItem(
        text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ',
        translation: 'We have entered morning and dominion belongs to Allah.',
        repeat: 1,
      ),
      AdhkarItem(
        text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
        translation: 'Glory be to Allah and praise Him.',
        repeat: 100,
      ),
      AdhkarItem(
        text: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
        translation: 'None has the right to be worshipped but Allah alone.',
        repeat: 10,
      ),
      AdhkarItem(
        text: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
        translation: 'I seek refuge in the perfect words of Allah from evil.',
        repeat: 3,
      ),
    ],
  );

  static const evening = AdhkarSection(
    title: 'Evening adhkar',
    subtitle: 'After Asr until Maghrib',
    items: [
      AdhkarItem(
        text: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ',
        translation: 'We have entered evening and dominion belongs to Allah.',
        repeat: 1,
      ),
      AdhkarItem(
        text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
        translation: 'Glory be to Allah and praise Him.',
        repeat: 100,
      ),
      AdhkarItem(
        text: 'آيَةُ الْكُرْسِيِّ',
        translation: 'Recite Ayat al-Kursi (2:255).',
        repeat: 1,
      ),
      AdhkarItem(
        text: 'قُلْ هُوَ اللَّهُ أَحَدٌ — الْمُعَوِّذَاتِ',
        translation: 'Surah Ikhlas and the Mu\'awwidhatayn.',
        repeat: 3,
      ),
    ],
  );
}
