class AllahName {
  const AllahName({
    required this.arabic,
    required this.transliteration,
    required this.meaning,
  });

  final String arabic;
  final String transliteration;
  final String meaning;
}

/// Selected names from Asma ul Husna (expandable in app).
abstract final class AsmaUlHusna {
  static const List<AllahName> names = [
    AllahName(arabic: 'الرَّحْمَٰنُ', transliteration: 'Ar-Rahman', meaning: 'The Most Merciful'),
    AllahName(arabic: 'الرَّحِيمُ', transliteration: 'Ar-Raheem', meaning: 'The Especially Merciful'),
    AllahName(arabic: 'الْمَلِكُ', transliteration: 'Al-Malik', meaning: 'The King'),
    AllahName(arabic: 'الْقُدُّوسُ', transliteration: 'Al-Quddus', meaning: 'The Holy'),
    AllahName(arabic: 'السَّلَامُ', transliteration: 'As-Salam', meaning: 'The Source of Peace'),
    AllahName(arabic: 'الْعَزِيزُ', transliteration: 'Al-Aziz', meaning: 'The Almighty'),
    AllahName(arabic: 'الْحَكِيمُ', transliteration: 'Al-Hakeem', meaning: 'The All-Wise'),
    AllahName(arabic: 'الْغَفُورُ', transliteration: 'Al-Ghafoor', meaning: 'The Forgiving'),
    AllahName(arabic: 'الْوَدُودُ', transliteration: 'Al-Wadud', meaning: 'The Loving'),
    AllahName(arabic: 'الْحَيُّ', transliteration: 'Al-Hayy', meaning: 'The Ever-Living'),
    AllahName(arabic: 'الْقَيُّومُ', transliteration: 'Al-Qayyum', meaning: 'The Sustainer'),
    AllahName(arabic: 'الْوَكِيلُ', transliteration: 'Al-Wakeel', meaning: 'The Trustee'),
    AllahName(arabic: 'الْحَمِيدُ', transliteration: 'Al-Hameed', meaning: 'The Praiseworthy'),
    AllahName(arabic: 'الْحَقُّ', transliteration: 'Al-Haqq', meaning: 'The Truth'),
    AllahName(arabic: 'النُّورُ', transliteration: 'An-Noor', meaning: 'The Light'),
    AllahName(arabic: 'الْغَفَّارُ', transliteration: 'Al-Ghaffar', meaning: 'The Oft-Forgiving'),
    AllahName(arabic: 'الرَّزَّاقُ', transliteration: 'Ar-Razzaq', meaning: 'The Provider'),
    AllahName(arabic: 'الْوَهَّابُ', transliteration: 'Al-Wahhab', meaning: 'The Bestower'),
    AllahName(arabic: 'الْعَلِيمُ', transliteration: 'Al-Aleem', meaning: 'The All-Knowing'),
    AllahName(arabic: 'السَّمِيعُ', transliteration: 'As-Samee', meaning: 'The All-Hearing'),
  ];
}
