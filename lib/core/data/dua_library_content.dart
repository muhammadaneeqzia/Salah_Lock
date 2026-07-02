/// Curated duas from the Sunnah (Hisnul Muslim style).
class DuaEntry {
  const DuaEntry({
    required this.category,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    this.reference,
  });

  final String category;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String? reference;
}

abstract final class DuaLibraryContent {
  static const categories = [
    'All',
    'Morning & evening',
    'Eating & drinking',
    'Home & travel',
    'Mosque & salah',
    'Protection',
    'Forgiveness',
    'Distress & worry',
    'Gratitude',
    'Sleep',
    'Rizq & work',
    'Health',
    'Family',
    'Special occasions',
  ];

  static const List<DuaEntry> duas = [
    // —— Morning & evening ——
    DuaEntry(
      category: 'Morning & evening',
      title: 'Master supplication (morning/evening)',
      arabic:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ',
      transliteration:
          'Allahumma anta rabbi la ilaha illa anta, khalaqtani wa ana abduka, wa ana ala ahdika wa wadika mastata\'tu, a\'udhu bika min sharri ma sana\'tu, abu\'u laka bini\'matika alayya wa abu\'u bidhanbi faghfir li fa innahu la yaghfirudh-dhunuba illa anta',
      translation:
          'O Allah, You are my Lord. None has the right to be worshipped but You. You created me and I am Your slave. I keep Your covenant as much as I can. I seek refuge in You from the evil of what I have done. I admit Your blessings and my sins — forgive me, for none forgives sins except You.',
      reference: 'Sayyidul Istighfar — Bukhari',
    ),
    DuaEntry(
      category: 'Morning & evening',
      title: 'Morning — we have entered a new day',
      arabic:
          'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      transliteration:
          'Asbahna wa asbahal-mulku lillah, walhamdu lillah, la ilaha illallahu wahdahu la sharika lah',
      translation:
          'We have entered morning and the dominion belongs to Allah. All praise is for Allah. None has the right to be worshipped except Allah alone, without partner.',
    ),
    DuaEntry(
      category: 'Morning & evening',
      title: 'Morning — by You we enter the day',
      arabic:
          'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
      transliteration:
          'Allahumma bika asbahna wa bika amsayna wa bika nahya wa bika namutu wa ilaykan-nushur',
      translation:
          'O Allah, by You we enter the morning, by You we enter the evening, by You we live, by You we die, and to You is the resurrection.',
    ),
    DuaEntry(
      category: 'Morning & evening',
      title: 'Evening — we have entered the evening',
      arabic:
          'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      transliteration:
          'Amsayna wa amsal-mulku lillah, walhamdu lillah, la ilaha illallahu wahdahu la sharika lah',
      translation:
          'We have entered evening and the dominion belongs to Allah. All praise is for Allah. None has the right to be worshipped except Allah alone.',
    ),
    DuaEntry(
      category: 'Morning & evening',
      title: 'Evening — by You we enter the night',
      arabic:
          'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ',
      transliteration:
          'Allahumma bika amsayna wa bika asbahna wa bika nahya wa bika namutu wa ilaykal-masir',
      translation:
          'O Allah, by You we enter the evening, by You we enter the morning, by You we live and die, and to You is the final return.',
    ),
    DuaEntry(
      category: 'Morning & evening',
      title: 'Pleased with Allah as Lord',
      arabic:
          'رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
      transliteration:
          'Raditu billahi rabban wa bil-islami dinan wa bi Muhammadin sallallahu alayhi wa sallama nabiyyan',
      translation:
          'I am pleased with Allah as my Lord, Islam as my religion, and Muhammad (peace be upon him) as my Prophet.',
      reference: '3× morning & evening',
    ),
    DuaEntry(
      category: 'Morning & evening',
      title: 'Asking Allah for a good day',
      arabic:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذَا الْيَوْمِ فَتْحَهُ وَنَصْرَهُ وَنُورَهُ وَبَرَكَتَهُ وَهُدَاهُ',
      transliteration:
          'Allahumma inni as\'aluka khayra hadhal-yawmi fathahu wa nasrahu wa nurahu wa barakatahu wa hudahu',
      translation:
          'O Allah, I ask You for the good of this day: its victory, help, light, blessings, and guidance.',
    ),
    DuaEntry(
      category: 'Morning & evening',
      title: 'Protection — three Quls (once)',
      arabic:
          'قُلْ هُوَ اللَّهُ أَحَدٌ … قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ … قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
      transliteration: 'Surah Al-Ikhlas, Al-Falaq, and An-Nas',
      translation:
          'Recite Surah Al-Ikhlas, Al-Falaq, and An-Nas — each three times morning and evening for protection.',
      reference: 'Abu Dawud',
    ),
    DuaEntry(
      category: 'Morning & evening',
      title: 'Ayatul Kursi',
      arabic:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ … (آيَةُ الْكُرْسِيِّ)',
      transliteration: 'Ayatul Kursi — Surah Al-Baqarah 2:255',
      translation:
          'Allah — there is no deity except Him, the Ever-Living, the Sustainer of existence… Recite after every obligatory prayer and morning/evening for protection.',
    ),

    // —— Eating & drinking ——
    DuaEntry(
      category: 'Eating & drinking',
      title: 'Before eating',
      arabic: 'بِسْمِ اللَّهِ',
      transliteration: 'Bismillah',
      translation: 'In the name of Allah.',
      reference: 'If forgotten: Bismillahi awwalahu wa akhirahu',
    ),
    DuaEntry(
      category: 'Eating & drinking',
      title: 'If you forgot Bismillah before eating',
      arabic: 'بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ',
      transliteration: 'Bismillahi awwalahu wa akhirahu',
      translation: 'In the name of Allah at its beginning and end.',
    ),
    DuaEntry(
      category: 'Eating & drinking',
      title: 'After eating',
      arabic:
          'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
      transliteration:
          'Alhamdu lillahil-ladhi at\'amani hadha wa razaqanihi min ghayri hawlin minni wa la quwwah',
      translation:
          'All praise is for Allah who fed me this and provided it for me without any power or strength from me.',
    ),
    DuaEntry(
      category: 'Eating & drinking',
      title: 'After drinking milk',
      arabic: 'اللَّهُمَّ بَارِكْ لَنَا فِيهِ وَزِدْنَا مِنْهُ',
      transliteration: 'Allahumma barik lana fihi wa zidna minhu',
      translation: 'O Allah, bless it for us and give us more of it.',
    ),
    DuaEntry(
      category: 'Eating & drinking',
      title: 'When breaking fast',
      arabic: 'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
      transliteration: 'Dhahabaz-zama\'u wabtallatil-uruqu wa thabatal-ajru in sha Allah',
      translation:
          'The thirst has gone, the veins are moistened, and the reward is confirmed, if Allah wills.',
    ),
    DuaEntry(
      category: 'Eating & drinking',
      title: 'Dua for the host',
      arabic:
          'اللَّهُمَّ بَارِكْ لَهُمْ فِيمَا رَزَقْتَهُمْ وَاغْفِرْ لَهُمْ وَارْحَمْهُمْ',
      transliteration: 'Allahumma barik lahum fima razaqtahum waghfir lahum warhamhum',
      translation: 'O Allah, bless them in what You provided, forgive them, and have mercy on them.',
    ),
    DuaEntry(
      category: 'Eating & drinking',
      title: 'Before drinking (general)',
      arabic: 'بِسْمِ اللَّهِ',
      transliteration: 'Bismillah',
      translation: 'In the name of Allah — say before drinking.',
    ),

    // —— Home & travel ——
    DuaEntry(
      category: 'Home & travel',
      title: 'Entering the home',
      arabic: 'بِسْمِ اللَّهِ وَلَجْنَا وَبِسْمِ اللَّهِ خَرَجْنَا وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا',
      transliteration:
          'Bismillahi walajna wa bismillahi kharajna wa alallahi rabbina tawakkalna',
      translation:
          'In the name of Allah we enter, in the name of Allah we leave, and upon our Lord we rely.',
    ),
    DuaEntry(
      category: 'Home & travel',
      title: 'Leaving the home',
      arabic:
          'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      transliteration: 'Bismillahi tawakkaltu alallahi la hawla wa la quwwata illa billah',
      translation:
          'In the name of Allah, I place my trust in Allah. There is no might nor power except with Allah.',
      reference: 'You are guided, defended, and sufficed — Muslim',
    ),
    DuaEntry(
      category: 'Home & travel',
      title: 'Travel — embarking',
      arabic:
          'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
      transliteration:
          'Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin wa inna ila rabbina lamunqalibun',
      translation:
          'Glory to Him who subjected this to us, though we could not have tamed it, and to our Lord we shall return.',
    ),
    DuaEntry(
      category: 'Home & travel',
      title: 'Travel — comprehensive',
      arabic:
          'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى وَمِنَ الْعَمَلِ مَا تَرْضَى',
      transliteration:
          'Allahumma inna nas\'aluka fi safarina hadhal-birra wat-taqwa wa minal-amali ma tarda',
      translation:
          'O Allah, we ask You on this journey for righteousness, piety, and deeds that please You.',
    ),
    DuaEntry(
      category: 'Home & travel',
      title: 'Returning from travel',
      arabic:
          'آيِبُونَ تَائِبُونَ عَابِدُونَ لِرَبِّنَا حَامِدُونَ',
      transliteration: 'Ayibuna, ta\'ibuna, abiduna, lirabbina hamidun',
      translation:
          'We return repentant, worshipping, praising our Lord.',
    ),
    DuaEntry(
      category: 'Home & travel',
      title: 'Entering the marketplace',
      arabic:
          'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ يُحْيِي وَيُمِيتُ وَهُوَ حَيٌّ لَا يَمُوتُ بِيَدِهِ الْخَيْرُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      transliteration:
          'La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamdu yuhyi wa yumitu wa huwa hayyun la yamutu…',
      translation:
          'None has the right to be worshipped except Allah alone… — a million good deeds are recorded.',
      reference: 'Tirmidhi',
    ),
    DuaEntry(
      category: 'Home & travel',
      title: 'Entering the bathroom',
      arabic: 'بِسْمِ اللَّهِ اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
      transliteration: 'Bismillah. Allahumma inni a\'udhu bika minal-khubuthi wal-khaba\'ith',
      translation:
          'In the name of Allah. O Allah, I seek refuge in You from evil and evil ones (male and female devils).',
    ),
    DuaEntry(
      category: 'Home & travel',
      title: 'Leaving the bathroom',
      arabic: 'غُفْرَانَكَ',
      transliteration: 'Ghufranak',
      translation: 'I seek Your forgiveness.',
    ),

    // —— Mosque & salah ——
    DuaEntry(
      category: 'Mosque & salah',
      title: 'Entering the mosque',
      arabic:
          'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
      transliteration: 'Allahummaf-tah li abwaba rahmatik',
      translation: 'O Allah, open for me the doors of Your mercy.',
    ),
    DuaEntry(
      category: 'Mosque & salah',
      title: 'Leaving the mosque',
      arabic:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
      transliteration: 'Allahumma inni as\'aluka min fadlik',
      translation: 'O Allah, I ask You from Your bounty.',
    ),
    DuaEntry(
      category: 'Mosque & salah',
      title: 'After the adhan',
      arabic:
          'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ وَالصَّلَاةِ الْقَائِمَةِ آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ وَابْعَثْهُ مَقَامًا مَحْمُودًا الَّذِي وَعَدْتَهُ',
      transliteration:
          'Allahumma rabba hadhid-da\'watit-tammah… ati Muhammadanil-wasilata wal-fadilah…',
      translation:
          'O Allah, Lord of this perfect call and established prayer, grant Muhammad the wasilah and virtue, and raise him to the praised station You promised.',
    ),
    DuaEntry(
      category: 'Mosque & salah',
      title: 'Opening dua in prayer',
      arabic:
          'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَى جَدُّكَ وَلَا إِلَٰهَ غَيْرُكَ',
      transliteration:
          'Subhanaka Allahumma wa bihamdika wa tabarakas-muka wa ta\'ala jadduka wa la ilaha ghayruk',
      translation:
          'Glory and praise are Yours, O Allah. Blessed is Your name, exalted is Your majesty, and none has the right to be worshipped except You.',
    ),
    DuaEntry(
      category: 'Mosque & salah',
      title: 'Between the two prostrations',
      arabic:
          'رَبِّ اغْفِرْ لِي وَارْحَمْنِي وَاهْدِنِي وَارْزُقْنِي وَعَافِنِي',
      transliteration: 'Rabbighfir li warhamni wahdini warzuqni wa\'afini',
      translation: 'My Lord, forgive me, have mercy on me, guide me, provide for me, and grant me well-being.',
    ),
    DuaEntry(
      category: 'Mosque & salah',
      title: 'After salah — seeking forgiveness',
      arabic:
          'أَسْتَغْفِرُ اللَّهَ (ثَلَاثًا) اللَّهُمَّ أَنْتَ السَّلَامُ وَمِنْكَ السَّلَامُ تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
      transliteration:
          'Astaghfirullah (3×). Allahumma antas-salamu wa minkas-salamu tabarakta ya dhal-jalali wal-ikram',
      translation:
          'I seek Allah\'s forgiveness (three times). O Allah, You are Peace and from You is peace. Blessed are You, O Possessor of majesty and honour.',
    ),
    DuaEntry(
      category: 'Mosque & salah',
      title: 'Rabbana atina (Qur\'an)',
      arabic:
          'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
      transliteration: 'Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina adhaban-nar',
      translation:
          'Our Lord, give us good in this world and good in the Hereafter, and protect us from the Fire.',
    ),
    DuaEntry(
      category: 'Mosque & salah',
      title: 'After Fajr & Maghrib — protection',
      arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      transliteration:
          'La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamdu wa huwa ala kulli shay\'in qadir',
      translation:
          'None has the right to be worshipped except Allah alone… — recite ten times after these prayers.',
      reference: 'Muslim',
    ),
    DuaEntry(
      category: 'Mosque & salah',
      title: 'Before starting wudu',
      arabic: 'بِسْمِ اللَّهِ',
      transliteration: 'Bismillah',
      translation: 'In the name of Allah — say at the start of ablution.',
    ),
    DuaEntry(
      category: 'Mosque & salah',
      title: 'After completing wudu',
      arabic:
          'أَشْهَدُ أَنْ لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ',
      transliteration:
          'Ashhadu an la ilaha illallahu wahdahu la sharika lah, wa ashhadu anna Muhammadan abduhu wa rasuluh',
      translation:
          'I bear witness that none has the right to be worshipped except Allah alone, and Muhammad is His slave and Messenger.',
      reference: 'Eight gates of Paradise open — Muslim',
    ),

    // —— Protection ——
    DuaEntry(
      category: 'Protection',
      title: 'Protection from harm (morning/evening)',
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      transliteration:
          'Bismillahil-ladhi la yadurru ma\'asmihi shay\'un fil-ardi wa la fis-sama\'i wa huwas-sami\'ul-alim',
      translation:
          'In the name of Allah with whose name nothing on earth or in heaven can cause harm — He is the All-Hearing, All-Knowing.',
      reference: '3× morning & evening',
    ),
    DuaEntry(
      category: 'Protection',
      title: 'Refuge in Allah\'s perfect words',
      arabic:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      transliteration: 'A\'udhu bikalimatillahit-tammati min sharri ma khalaq',
      translation:
          'I seek refuge in the perfect words of Allah from the evil of what He created.',
      reference: '3× evening',
    ),
    DuaEntry(
      category: 'Protection',
      title: 'Hasbunallahu wa ni\'mal wakeel',
      arabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
      transliteration: 'Hasbunallahu wa ni\'mal wakeel',
      translation: 'Allah is sufficient for us, and He is the best Disposer of affairs.',
      reference: 'Qur\'an 3:173',
    ),
    DuaEntry(
      category: 'Protection',
      title: 'La hawla wa la quwwata',
      arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      transliteration: 'La hawla wa la quwwata illa billah',
      translation: 'There is no might nor power except with Allah.',
      reference: 'A treasure of Paradise',
    ),
    DuaEntry(
      category: 'Protection',
      title: 'Protection from anxiety',
      arabic:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ وَالْعَجْزِ وَالْكَسَلِ وَالْبُخْلِ وَالْجُبْنِ وَضَلَعِ الدَّيْنِ وَغَلَبَةِ الرِّجَالِ',
      transliteration:
          'Allahumma inni a\'udhu bika minal-hammi wal-hazan… wa ghalabatir-rijal',
      translation:
          'O Allah, I seek refuge in You from worry, grief, incapacity, laziness, miserliness, cowardice, debt, and being overpowered by men.',
    ),
    DuaEntry(
      category: 'Protection',
      title: 'When afraid or at night',
      arabic:
          'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّةِ مِنْ غَضَبِهِ وَعِقَابِهِ وَشَرِّ عِبَادِهِ',
      transliteration:
          'A\'udhu bikalimatillahit-tammati min ghadabihi wa iqabihi wa sharri ibadihi',
      translation:
          'I seek refuge in the perfect words of Allah from His anger, punishment, and the evil of His servants.',
    ),

    // —— Forgiveness ——
    DuaEntry(
      category: 'Forgiveness',
      title: 'Simple istighfar',
      arabic: 'أَسْتَغْفِرُ اللَّهَ',
      transliteration: 'Astaghfirullah',
      translation: 'I seek forgiveness from Allah.',
    ),
    DuaEntry(
      category: 'Forgiveness',
      title: 'Astaghfirullah al-Azeem',
      arabic: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ',
      transliteration:
          'Astaghfirullahal-azim alladhi la ilaha illa huwal-hayyul-qayyumu wa atubu ilayh',
      translation:
          'I seek forgiveness from Allah the Magnificent, there is no god but He, the Ever-Living, the Sustainer, and I repent to Him.',
    ),
    DuaEntry(
      category: 'Forgiveness',
      title: 'Allahumma anta rabbi (short)',
      arabic:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنْتَ خَلَقْتَنِي وَأَنَا عَبْدُكَ … فَاغْفِرْ لِي ذُنُوبِي كُلَّهَا',
      transliteration: 'Allahumma anta rabbi… faghfir li dhunubi kullaha',
      translation:
          'O Allah, You are my Lord, none has the right to be worshipped but You — forgive all my sins.',
    ),
    DuaEntry(
      category: 'Forgiveness',
      title: 'Rabbighfir warham',
      arabic: 'رَبِّ اغْفِرْ لِي وَارْحَمْنِي إِنَّكَ أَنْتَ الْغَفُورُ الرَّحِيمُ',
      transliteration: 'Rabbighfir li warhamni innaka antal-ghafurur-rahim',
      translation: 'My Lord, forgive me and have mercy on me. You are the Forgiving, the Merciful.',
    ),
    DuaEntry(
      category: 'Forgiveness',
      title: 'Forgiveness for parents',
      arabic: 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
      transliteration: 'Rabbir-hamhuma kama rabbayani saghira',
      translation: 'My Lord, have mercy on them as they raised me when I was small.',
      reference: 'Qur\'an 17:24',
    ),

    // —— Distress & worry ——
    DuaEntry(
      category: 'Distress & worry',
      title: 'Dua of Yunus (in distress)',
      arabic: 'لَا إِلَٰهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
      transliteration: 'La ilaha illa anta subhanaka inni kuntu minaz-zalimin',
      translation:
          'There is no deity except You; glory be to You. Indeed, I have been of the wrongdoers.',
      reference: 'Qur\'an 21:87 — never fails',
    ),
    DuaEntry(
      category: 'Distress & worry',
      title: 'Upon calamity',
      arabic: 'إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ',
      transliteration: 'Inna lillahi wa inna ilayhi raji\'un',
      translation: 'Indeed we belong to Allah, and indeed to Him we will return.',
      reference: 'Qur\'an 2:156',
    ),
    DuaEntry(
      category: 'Distress & worry',
      title: 'When in difficulty',
      arabic:
          'لَا إِلَٰهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ · اللَّهُمَّ رَحْمَتَكَ أَرْجُو فَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ',
      transliteration:
          'La ilaha illa anta… · Allahumma rahmataka arju fala takilni ila nafsi tarfata ayn',
      translation:
          'None has the right to be worshipped but You… O Allah, I hope for Your mercy — do not leave me to myself even for the blink of an eye.',
    ),
    DuaEntry(
      category: 'Distress & worry',
      title: 'Relief from debt',
      arabic:
          'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
      transliteration:
          'Allahummak-fini bihalalika an haramika wa aghnini bifadlika amman siwak',
      translation:
          'O Allah, suffice me with what is lawful against what is unlawful, and enrich me by Your bounty from all besides You.',
    ),
    DuaEntry(
      category: 'Distress & worry',
      title: 'When afraid of people',
      arabic:
          'اللَّهُمَّ اكْفِنِيهِمْ بِمَا شِئْتَ',
      transliteration: 'Allahummak-finiihim bima shi\'ta',
      translation: 'O Allah, protect me from them however You will.',
    ),
    DuaEntry(
      category: 'Distress & worry',
      title: 'Lay your affairs with Allah',
      arabic:
          'حَسْبِيَ اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
      transliteration:
          'Hasbiyallahu la ilaha illa huwa alayhi tawakkaltu wa huwa rabbul-arshil-azim',
      translation:
          'Allah is sufficient for me. None has the right to be worshipped except Him. I rely on Him — He is the Lord of the Mighty Throne.',
      reference: '7× — Qur\'an 9:129',
    ),

    // —— Gratitude ——
    DuaEntry(
      category: 'Gratitude',
      title: 'Alhamdulillah',
      arabic: 'الْحَمْدُ لِلَّهِ',
      transliteration: 'Alhamdulillah',
      translation: 'All praise is for Allah.',
    ),
    DuaEntry(
      category: 'Gratitude',
      title: 'Praise upon hearing good news',
      arabic: 'الْحَمْدُ لِلَّهِ الَّذِي بِنِعْمَتِهِ تَتِمُّ الصَّالِحَاتُ',
      transliteration: 'Alhamdulillahil-ladhi bini\'matihi tatimmus-salihat',
      translation: 'Praise be to Allah by whose favour good deeds are completed.',
    ),
    DuaEntry(
      category: 'Gratitude',
      title: 'Morning praise of blessings',
      arabic:
          'اللَّهُمَّ مَا أَصْبَحَ بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لَا شَرِيكَ لَكَ فَلَكَ الْحَمْدُ وَلَكَ الشُّكْرُ',
      transliteration:
          'Allahumma ma asbaha bi min ni\'matin… falakal-hamdu wa lakash-shukr',
      translation:
          'O Allah, whatever blessing I or any of Your creation have this morning is from You alone — for You is praise and thanks.',
    ),
    DuaEntry(
      category: 'Gratitude',
      title: 'Subhanallah wa bihamdihi',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      transliteration: 'Subhanallahi wa bihamdihi',
      translation:
          'Glory be to Allah and praise Him — a palm tree is planted in Paradise for whoever says it.',
      reference: '100× daily',
    ),
    DuaEntry(
      category: 'Gratitude',
      title: 'Subhanallahil-Azim',
      arabic: 'سُبْحَانَ اللَّهِ الْعَظِيمِ وَبِحَمْدِهِ',
      transliteration: 'Subhanallahil-azimi wa bihamdihi',
      translation:
          'Glory be to Allah the Magnificent and praise Him — two words light on the tongue, heavy on the scales.',
    ),

    // —— Sleep ——
    DuaEntry(
      category: 'Sleep',
      title: 'Before sleeping',
      arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      transliteration: 'Bismika Allahumma amutu wa ahya',
      translation: 'In Your name, O Allah, I die and I live.',
    ),
    DuaEntry(
      category: 'Sleep',
      title: 'When waking up',
      arabic:
          'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
      transliteration:
          'Alhamdu lillahil-ladhi ahyana ba\'da ma amatana wa ilayhin-nushur',
      translation:
          'Praise be to Allah who gave us life after causing us to die, and to Him is the resurrection.',
    ),
    DuaEntry(
      category: 'Sleep',
      title: 'Before sleep — trust in Allah',
      arabic:
          'اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ وَفَوَّضْتُ أَمْرِي إِلَيْكَ وَأَلْجَأْتُ ظَهْرِي إِلَيْكَ',
      transliteration:
          'Allahumma aslamtu nafsi ilayka wa fawwadtu amri ilayka wa alja\'tu zahri ilayka',
      translation:
          'O Allah, I submit my soul to You, entrust my affair to You, and turn my back to You in reliance.',
    ),
    DuaEntry(
      category: 'Sleep',
      title: 'Cannot sleep — remembrance',
      arabic:
          'اللَّهُمَّ غَارَتِ النُّجُومُ وَهَدَأَتِ الْعُيُونُ وَأَنْتَ حَيٌّ قَيُّومٌ لَا تَأْخُذُكَ سِنَةٌ وَلَا نَوْمٌ',
      transliteration:
          'Allahumma gharatin-nujumu wa hada\'atil-uyun… la ta\'khudhuka sinatun wa la nawm',
      translation:
          'O Allah, the stars have set and eyes rest — You are Ever-Living, never overtaken by sleep.',
    ),
    DuaEntry(
      category: 'Sleep',
      title: 'After bad dream',
      arabic:
          'أَعُوذُ بِاللَّهِ مِنَ الشَّيْطَانِ الرَّجِيمِ · وَلَا يَضُرُّكَ · انْفُثْ عَلَى يَسَارِكَ ثَلَاثًا',
      transliteration:
          'A\'udhu billahi minash-shaytanir-rajim — spit lightly to your left three times and change position',
      translation:
          'Seek refuge in Allah from Satan, spit lightly left three times, and do not mention the dream.',
      reference: 'Bukhari & Muslim',
    ),

    // —— Rizq & work ——
    DuaEntry(
      category: 'Rizq & work',
      title: 'Asking for beneficial knowledge',
      arabic:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا وَرِزْقًا طَيِّبًا وَعَمَلًا مُتَقَبَّلًا',
      transliteration:
          'Allahumma inni as\'aluka ilman nafi\'an wa rizqan tayyiban wa amalan mutaqabbalan',
      translation:
          'O Allah, I ask You for beneficial knowledge, wholesome provision, and accepted deeds.',
      reference: 'After Fajr — Ibn Majah',
    ),
    DuaEntry(
      category: 'Rizq & work',
      title: 'When worried about provision',
      arabic:
          'اللَّهُمَّ اكْفِنِي بِحَلَالِكَ عَنْ حَرَامِكَ وَأَغْنِنِي بِفَضْلِكَ عَمَّنْ سِوَاكَ',
      transliteration:
          'Allahummak-fini bihalalika an haramika wa aghnini bifadlika amman siwak',
      translation:
          'O Allah, suffice me with lawful provision, keep me from the unlawful, and enrich me by Your bounty.',
    ),
    DuaEntry(
      category: 'Rizq & work',
      title: 'Before work or study',
      arabic: 'اللَّهُمَّ بَارِكْ لِي فِيمَا رَزَقْتَنِي',
      transliteration: 'Allahumma barik li fima razaqtani',
      translation: 'O Allah, bless me in what You have provided me.',
    ),
    DuaEntry(
      category: 'Rizq & work',
      title: 'Istikhara (guidance)',
      arabic:
          'اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ … ثُمَّ رَضِّنِي بِهِ',
      transliteration:
          'Allahumma inni astakhiruka bi\'ilmika wa astaqdiruka bi-qudratik… thumma raddini bih',
      translation:
          'O Allah, I seek Your guidance by Your knowledge and ability by Your power… then make me pleased with it.',
      reference: 'Pray two rak\'ah then recite fully — Bukhari',
    ),
    DuaEntry(
      category: 'Rizq & work',
      title: 'Paying off debt',
      arabic:
          'اللَّهُمَّ اكْفِنِي دَيْنِي وَاغْنِنِي مِنْ فَقْرِي',
      transliteration: 'Allahummak-fini dayni waghnini min faqri',
      translation: 'O Allah, relieve me of my debt and free me from poverty.',
    ),

    // —— Health ——
    DuaEntry(
      category: 'Health',
      title: 'Visiting the sick',
      arabic:
          'لَا بَأْسَ طَهُورٌ إِنْ شَاءَ اللَّهُ',
      transliteration: 'La ba\'sa tahurun in sha Allah',
      translation: 'No harm, (it will be) purification, if Allah wills.',
    ),
    DuaEntry(
      category: 'Health',
      title: 'Dua for the sick',
      arabic:
          'اللَّهُمَّ رَبَّ النَّاسِ أَذْهِبِ الْبَأْسَ اشْفِ أَنْتَ الشَّافِي لَا شِفَاءَ إِلَّا شِفَاؤُكَ شِفَاءً لَا يُغَادِرُ سَقَمًا',
      transliteration:
          'Allahumma rabban-nas, adhhibil-ba\'sa, ishfi antash-shafi, la shifa\'a illa shifa\'uka…',
      translation:
          'O Allah, Lord of mankind, remove the harm and heal — You are the Healer; there is no healing except Yours, a healing that leaves no illness.',
      reference: 'Bukhari & Muslim',
    ),
    DuaEntry(
      category: 'Health',
      title: 'For pain (place hand on it)',
      arabic:
          'بِسْمِ اللَّهِ · أَعُوذُ بِعِزَّةِ اللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ · (سَبْعَ مَرَّاتٍ)',
      transliteration:
          'Bismillah, a\'udhu bi\'izzatillahi wa qudratihi min sharri ma ajidu wa uhadhir (7×)',
      translation:
          'In the name of Allah. I seek refuge in Allah\'s might and power from the evil of what I feel and fear — say seven times.',
    ),
    DuaEntry(
      category: 'Health',
      title: 'Well-being',
      arabic:
          'اللَّهُمَّ عَافِنِي فِي بَدَنِي · اللَّهُمَّ عَافِنِي فِي سَمْعِي · اللَّهُمَّ عَافِنِي فِي بَصَرِي',
      transliteration:
          'Allahumma afini fi badani, Allahumma afini fi sam\'i, Allahumma afini fi basari',
      translation:
          'O Allah, grant me well-being in my body, hearing, and sight — there is no god but You.',
    ),

    // —— Family ——
    DuaEntry(
      category: 'Family',
      title: 'For righteous children',
      arabic: 'رَبِّ هَبْ لِي مِنْ لَدُنْكَ ذُرِّيَّةً طَيِّبَةً إِنَّكَ سَمِيعُ الدُّعَاءِ',
      transliteration: 'Rabbi hab li min ladunka dhurriyyatan tayyibatan innaka sami\'ud-dua',
      translation: 'My Lord, grant me from Yourself righteous offspring. You are the Hearer of supplication.',
      reference: 'Qur\'an 3:38',
    ),
    DuaEntry(
      category: 'Family',
      title: 'For spouse and children',
      arabic:
          'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
      transliteration:
          'Rabbana hab lana min azwajina wa dhurriyyatina qurrata a\'yunin waj\'alna lil-muttaqina imama',
      translation:
          'Our Lord, grant us comfort from our spouses and offspring, and make us leaders for the righteous.',
      reference: 'Qur\'an 25:74',
    ),
    DuaEntry(
      category: 'Family',
      title: 'Wedding / newlyweds',
      arabic:
          'بَارَكَ اللَّهُ لَكَ وَبَارَكَ عَلَيْكَ وَجَمَعَ بَيْنَكُمَا فِي خَيْرٍ',
      transliteration: 'Barakallahu laka wa baraka alayka wa jama\'a baynakuma fi khayr',
      translation: 'May Allah bless you, shower blessings upon you, and unite you in goodness.',
    ),
    DuaEntry(
      category: 'Family',
      title: 'For parents (mercy)',
      arabic: 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
      transliteration: 'Rabbir-hamhuma kama rabbayani saghira',
      translation: 'My Lord, have mercy on them as they brought me up when I was young.',
    ),
    DuaEntry(
      category: 'Family',
      title: 'When you see someone you love',
      arabic:
          'اللَّهُمَّ بَارِكْ لَهُ فِيمَا أَعْطَيْتَهُ وَاحْفَظْهُ فِيمَا أَبْقَيْتَهُ',
      transliteration:
          'Allahumma barik lah fima a\'taytahu wahfazhu fima abqaytahu',
      translation: 'O Allah, bless him in what You gave him and protect him in what remains.',
    ),

    // —— Special occasions ——
    DuaEntry(
      category: 'Special occasions',
      title: 'Seeing the new moon',
      arabic:
          'اللَّهُمَّ أَهْلِلْهُ عَلَيْنَا بِالْيُمْنِ وَالْإِيمَانِ وَالسَّلَامَةِ وَالْإِسْلَامِ',
      transliteration:
          'Allahumma ahillahu alayna bil-yumni wal-iman was-salamati wal-islam',
      translation:
          'O Allah, bring it over us with blessing, faith, safety, and Islam.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'When it rains',
      arabic: 'اللَّهُمَّ صَيِّبًا نَافِعًا',
      transliteration: 'Allahumma sayyiban nafi\'an',
      translation: 'O Allah, (send) beneficial rain.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'After heavy rain',
      arabic:
          'مُطِرْنَا بِفَضْلِ اللَّهِ وَرَحْمَتِهِ',
      transliteration: 'Mutirna bifadlillahi wa rahmatih',
      translation: 'We have been given rain by the grace and mercy of Allah.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'Wearing new clothes',
      arabic:
          'اللَّهُمَّ لَكَ الْحَمْدُ أَنْتَ كَسَوْتَنِيهِ أَسْأَلُكَ خَيْرَهُ وَخَيْرَ مَا صُنِعَ لَهُ',
      transliteration:
          'Allahumma lakal-hamdu anta kasawtanihi as\'aluka khayrahu wa khayra ma suni\'a lah',
      translation:
          'O Allah, for You is praise — You clothed me with it. I ask its good and the good for which it was made.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'Looking in the mirror',
      arabic:
          'اللَّهُمَّ أَنْتَ حَسَّنْتَ خَلْقِي فَحَسِّنْ خُلُقِي',
      transliteration: 'Allahumma anta hassanta khalqi fahassin khuluqi',
      translation: 'O Allah, as You made my form beautiful, make my character beautiful.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'When someone sneezes (reply)',
      arabic: 'يَرْحَمُكَ اللَّهُ',
      transliteration: 'Yarhamukallah',
      translation: 'May Allah have mercy on you — they say: Yahdikumullah wa yuslihu balakum.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'Congratulating on Eid',
      arabic: 'تَقَبَّلَ اللَّهُ مِنَّا وَمِنْكَ',
      transliteration: 'Taqabbalallahu minna wa minkum',
      translation: 'May Allah accept (good deeds) from us and from you.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'Laylatul Qadr',
      arabic:
          'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
      transliteration: 'Allahumma innaka afuwwun tuhibbul-afwa fa\'fu anni',
      translation: 'O Allah, You are Pardoning and love to pardon — so pardon me.',
      reference: 'Tirmidhi — last ten nights of Ramadan',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'For the deceased',
      arabic:
          'إِنَّا لِلَّهِ وَإِنَّا إِلَيْهِ رَاجِعُونَ · اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ',
      transliteration:
          'Inna lillahi wa inna ilayhi raji\'un. Allahummaghfir lahu warhamhu',
      translation:
          'To Allah we belong and to Him we return. O Allah, forgive him and have mercy on him.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'Upon hearing thunder',
      arabic:
          'سُبْحَانَ الَّذِي يُسَبِّحُ الرَّعْدُ بِحَمْدِهِ وَالْمَلَائِكَةُ مِنْ خِيفَتِهِ',
      transliteration:
          'Subhanal-ladhi yusabbihur-ra\'du bihamdihi wal-mala\'ikatu min khifatih',
      translation:
          'Glory to Him whom thunder glorifies with His praise, and the angels from fear of Him.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'Entering a new town',
      arabic:
          'اللَّهُمَّ رَبَّ السَّمَاوَاتِ السَّبْعِ وَمَا أَظْلَلْنَ … أَصْلِحْ أَهْلَ هَذِهِ الْقَرْيَةِ',
      transliteration:
          'Allahumma rabbas-samawatis-sab\'i… aslih ahla hadhihil-qaryah',
      translation:
          'O Allah, Lord of the seven heavens… improve the people of this town and bless their sustenance.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'Fear of shirk',
      arabic:
          'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أُشْرِكَ بِكَ وَأَنَا أَعْلَمُ وَأَسْتَغْفِرُكَ لِمَا لَا أَعْلَمُ',
      transliteration:
          'Allahumma inni a\'udhu bika an ushrika bika wa ana a\'lamu wa astaghfiruka lima la a\'lam',
      translation:
          'O Allah, I seek refuge in You from knowingly associating partners with You, and I seek forgiveness for what I do unknowingly.',
    ),
    DuaEntry(
      category: 'Special occasions',
      title: 'Windstorm',
      arabic:
          'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَهَا وَخَيْرَ مَا فِيهَا وَخَيْرَ مَا أُرْسِلَتْ بِهِ',
      transliteration:
          'Allahumma inni as\'aluka khayraha wa khayra ma fiha wa khayra ma ursilat bih',
      translation:
          'O Allah, I ask You for its good, the good within it, and the good it was sent with.',
    ),
  ];

  static List<DuaEntry> filter({
    String? category,
    String? query,
  }) {
    final q = query?.trim().toLowerCase();
    return duas.where((d) {
      if (category != null && category != 'All' && d.category != category) {
        return false;
      }
      if (q == null || q.isEmpty) return true;
      return d.title.toLowerCase().contains(q) ||
          d.category.toLowerCase().contains(q) ||
          d.translation.toLowerCase().contains(q) ||
          d.transliteration.toLowerCase().contains(q) ||
          d.arabic.contains(q);
    }).toList();
  }
}
