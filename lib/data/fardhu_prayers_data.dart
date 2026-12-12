import 'models/islamic_content_models.dart';
import 'thaharah_and_daily_surahs_data.dart';

const String _h = 'asset:///assets/audio/human/';

const List<FardhuPrayerGuide> kFardhuPrayers = [
  FardhuPrayerGuide(
    key: 'subuh',
    name: 'Sholat Subuh',
    arabicName: 'صَلَاةُ الصُّبْحِ',
    rakaatCount: 2,
    timeWindowSummary: 'Terbit Fajar Shadiq hingga Matahari Terbit (Syuruq)',
    syafiiNote:
        'Mazhab Syafi\'i: 2 rakaat dengan bacaan jahr (nyaring). Disunnahkan membaca Doa Qunut pada I\'tidal rakaat ke-2 sebelum sujud.',
    hasQunutSubuh: true,
    hasTasyahudAwal: false,
  ),
  FardhuPrayerGuide(
    key: 'dzuhur',
    name: 'Sholat Dzuhur',
    arabicName: 'صَلَاةُ الظُّهْرِ',
    rakaatCount: 4,
    timeWindowSummary: 'Tergelincir Matahari (Zawal) hingga Masuk Ashar',
    syafiiNote:
        'Mazhab Syafi\'i: 4 rakaat dengan bacaan sirr (pelan). Memiliki Tasyahud Awal (duduk Iftirasy) di rakaat ke-2 dan Tasyahud Akhir (duduk Tawarruk) di rakaat ke-4.',
    hasQunutSubuh: false,
    hasTasyahudAwal: true,
  ),
  FardhuPrayerGuide(
    key: 'ashar',
    name: 'Sholat Ashar',
    arabicName: 'صَلَاةُ الْعَصْرِ',
    rakaatCount: 4,
    timeWindowSummary: 'Bayangan 1× Benda hingga Matahari Terbenam (Ghurub)',
    syafiiNote:
        'Mazhab Syafi\'i: Masuk saat panjang bayangan sama dengan 1× tinggi benda (+ bayangan istiwa). 4 rakaat sirr; hindari menunda hingga matahari menguning.',
    hasQunutSubuh: false,
    hasTasyahudAwal: true,
  ),
  FardhuPrayerGuide(
    key: 'maghrib',
    name: 'Sholat Maghrib',
    arabicName: 'صَلَاةُ الْمَغْرِبِ',
    rakaatCount: 3,
    timeWindowSummary: 'Matahari Terbenam hingga Hilang Mega Merah (Isya)',
    syafiiNote:
        'Mazhab Syafi\'i: 3 rakaat (rakaat 1–2 jahr, rakaat 3 sirr). Memiliki Tasyahud Awal di rakaat ke-2 dan Tasyahud Akhir di rakaat ke-3.',
    hasQunutSubuh: false,
    hasTasyahudAwal: true,
  ),
  FardhuPrayerGuide(
    key: 'isya',
    name: 'Sholat Isya',
    arabicName: 'صَلَاةُ الْعِشَاءِ',
    rakaatCount: 4,
    timeWindowSummary: 'Hilang Mega Merah hingga Terbit Fajar Subuh',
    syafiiNote:
        'Mazhab Syafi\'i: 4 rakaat (rakaat 1–2 jahr, rakaat 3–4 sirr). Waktu utama hingga pertengahan malam (Nishful Lail), batas akhir hingga fajar Subuh.',
    hasQunutSubuh: false,
    hasTasyahudAwal: true,
  ),
];

/// Membangun seluruh urutan langkah bacaan & tata cara Sholat 5 Waktu sesuai Mazhab Syafi'i
/// dengan transliterasi Latin standar Indonesia (Kemenag RI / pesantren).
List<PrayerStepGuide> buildFardhuPrayerSteps({
  required FardhuPrayerGuide prayer,
  required PrayerRole role,
  RecitationItem? selectedShortSurah,
  RecitationItem? alFatihahRecitation,
}) {
  final shortSurah = selectedShortSurah ?? kDailySurahs[2]; // Al-Ikhlas
  final alFatihah = alFatihahRecitation ?? kSurahAlFatihah;
  final niat = _buildNiatRecitation(prayer.key, role);

  final steps = <PrayerStepGuide>[
    PrayerStepGuide(
      stepNumber: 1,
      title: 'Niat ${prayer.name}',
      rukunLabel: 'Rukun Qalbi (Wajib)',
      instruction:
          'Berdiri tegak menghadap kiblat dengan pandangan ke tempat sujud. Lafadz niat disunnahkan diucap pelan sebelum takbir, sedangkan niat wajib dihadirkan di dalam hati tepat bersamaan Takbiratul Ihram.',
      recitation: niat,
    ),
    const PrayerStepGuide(
      stepNumber: 2,
      title: 'Takbiratul Ihram',
      rukunLabel: 'Rukun Qawli (Wajib)',
      instruction:
          'Angkat kedua tangan sejajar bahu dengan ujung jari sejajar daun telinga, telapak tangan menghadap kiblat, sambil mengucapkan "Allāhu Akbar" bersamaan dengan niat di hati.',
      recitation: RecitationItem(
        id: 'step_takbiratul_ihram',
        title: 'Takbiratul Ihram',
        subtitle: 'Pembuka Sholat',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 2800,
            arabic: 'اَللّٰهُ اَكْبَرُ',
            latin: 'Allāhu Akbar.',
            meaning: 'Allah Maha Besar.',
            audioUrl: '${_h}takbir.mp3',
          ),
        ],
      ),
    ),
    const PrayerStepGuide(
      stepNumber: 3,
      title: 'Doa Iftitah (Rakaat ke-1)',
      rukunLabel: 'Sunnah Hai\'at',
      instruction:
          'Bersedekap di bawah dada dan di atas pusar (tangan kanan memegang pergelangan tangan kiri, sedikit condong ke kiri — pendapat mu\'tamad Mazhab Syafi\'i), lalu membaca Doa Iftitah.',
      recitation: RecitationItem(
        id: 'step_doa_iftitah',
        title: 'Doa Iftitah (Mazhab Syafi\'i)',
        subtitle: 'HR. Muslim & Rujukan Syafi\'iyyah',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 5800,
            arabic: 'اَللّٰهُ اَكْبَرُ كَبِيْرًا وَالْحَمْدُ لِلّٰهِ كَثِيْرًا وَسُبْحَانَ اللّٰهِ بُكْرَةً وَاَصِيْلًا',
            latin: 'Allāhu akbar kabīrā, wal-hamdu lillāhi katsīrā, wa subhānallāhi bukrataw wa ashīlā.',
            meaning: 'Allah Maha Besar dengan sebesar-besarnya, segala puji bagi Allah dengan pujian yang banyak, dan Maha Suci Allah di waktu pagi dan petang.',
            audioUrl: '${_h}iftitah_s1.mp3',
          ),
          RecitationSegment(
            index: 2,
            startMs: 5800,
            endMs: 12800,
            arabic: 'وَجَّهْتُ وَجْهِيَ لِلَّذِيْ فَطَرَ السَّمٰوٰتِ وَالْاَرْضَ حَنِيْفًا مُسْلِمًا وَمَآ اَنَا مِنَ الْمُشْرِكِيْنَ',
            latin: 'Wajjahtu wajhiya lilladzī fatharas-samāwāti wal-ardha hanīfam muslimaw wa mā ana minal-musyrikīn.',
            meaning: 'Aku menghadapkan wajahku kepada Tuhan yang menciptakan langit dan bumi dengan lurus dan berserah diri, dan aku bukanlah termasuk orang-orang musyrik.',
            audioUrl: '${_h}iftitah_s2.mp3',
          ),
          RecitationSegment(
            index: 3,
            startMs: 12800,
            endMs: 19200,
            arabic: 'اِنَّ صَلَاتِيْ وَنُسُكِيْ وَمَحْيَايَ وَمَمَاتِيْ لِلّٰهِ رَبِّ الْعٰلَمِيْنَ',
            latin: 'Inna sholātī wa nusukī wa mahyāya wa mamātī lillāhi rabbil-\'ālamīn.',
            meaning: 'Sesungguhnya sholatku, ibadahku, hidupku, dan matiku hanyalah untuk Allah, Tuhan seluruh alam.',
            audioUrl: '${_h}iftitah_s3.mp3',
          ),
          RecitationSegment(
            index: 4,
            startMs: 19200,
            endMs: 24500,
            arabic: 'لَا شَرِيْكَ لَهٗ وَبِذٰلِكَ اُمِرْتُ وَاَنَا مِنَ الْمُسْلِمِيْنَ',
            latin: 'Lā syarīka lahū wa bidzālika umirtu wa ana minal-muslimīn.',
            meaning: 'Tiada sekutu bagi-Nya; demikian itulah yang diperintahkan kepadaku, dan aku termasuk golongan orang-orang yang berserah diri.',
            audioUrl: '${_h}iftitah_s4.mp3',
          ),
        ],
      ),
    ),
    PrayerStepGuide(
      stepNumber: 4,
      title: 'Membaca Surah Al-Fatihah',
      rukunLabel: 'Rukun Qawli (Wajib Tiap Rakaat)',
      instruction:
          'Awali dengan Ta\'awudz pelan, lalu baca Al-Fatihah dengan tartil. Dalam Mazhab Syafi\'i, Basmalah adalah ayat ke-1 Al-Fatihah yang wajib dibaca di setiap rakaat.',
      recitation: alFatihah,
    ),
    PrayerStepGuide(
      stepNumber: 5,
      title: 'Membaca Surah Pendek (Rakaat 1 & 2)',
      rukunLabel: 'Sunnah Hai\'at',
      instruction:
          'Setelah Al-Fatihah pada rakaat ke-1 dan ke-2, sunnah membaca surah atau ayat Al-Qur\'an. Anda dapat memilih surah pendek di bawah ini.',
      recitation: shortSurah,
      allowSurahPicker: true,
    ),
    const PrayerStepGuide(
      stepNumber: 6,
      title: 'Ruku\' & Thuma\'ninah',
      rukunLabel: 'Rukun Fi\'li (Wajib)',
      instruction:
          'Bertakbir sambil mengangkat tangan, lalu membungkuk 90° hingga punggung dan kepala lurus rata, telapak tangan menggenggam kedua lutut. Diam sejenak (thuma\'ninah) sambil membaca tasbih 3×.',
      recitation: RecitationItem(
        id: 'step_ruku',
        title: 'Bacaan Ruku\'',
        subtitle: 'Dibaca 3× • Mazhab Syafi\'i',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 4200,
            arabic: 'سُبْحَانَ رَبِّيَ الْعَظِيْمِ وَبِحَمْدِهٖ',
            latin: 'Subhāna rabbiyal-\'azhīmi wa bihamdih. (3×)',
            meaning: 'Maha Suci Tuhanku Yang Maha Agung dan segala puji bagi-Nya. (Dibaca 3 kali)',
            audioUrl: '${_h}ruku_syafii.mp3',
          ),
        ],
      ),
    ),
    const PrayerStepGuide(
      stepNumber: 7,
      title: 'I\'tidal & Thuma\'ninah',
      rukunLabel: 'Rukun Fi\'li (Wajib)',
      instruction:
          'Bangkit berdiri tegak kembali sambil mengangkat kedua tangan mengucap "Sami\'allāhu liman hamidah", lalu tenangkan tubuh (thuma\'ninah) dan baca doa I\'tidal.',
      recitation: RecitationItem(
        id: 'step_itidal_vo',
        title: 'Bacaan I\'tidal',
        subtitle: 'Bangkit dari Ruku\' • Voice Over Anda',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 2150,
            arabic: 'سَمِعَ اللّٰهُ لِمَنْ حَمِدَهٗ',
            latin: 'Sami\'allāhu liman hamidah.',
            meaning: 'Allah Maha Mendengar orang yang memuji-Nya.',
            audioUrl: '${_h}itidal_1.mp3',
          ),
          RecitationSegment(
            index: 2,
            startMs: 2150,
            endMs: 9090,
            arabic: 'رَبَّنَا لَكَ الْحَمْدُ مِلْءُ السَّمٰوٰتِ وَمِلْءُ الْاَرْضِ وَمِلْءُ مَا شِئْتَ مِنْ شَيْءٍ بَعْدُ',
            latin: 'Rabbanā lakal-hamdu mil\'us-samāwāti wa mil\'ul-ardhi wa mil\'u mā syi\'ta min syai\'in ba\'du.',
            meaning: 'Ya Tuhan kami, hanya bagi-Mu segala puji sepenuh langit, sepenuh bumi, dan sepenuh segala sesuatu yang Engkau kehendaki sesudah itu.',
            audioUrl: '${_h}itidal_2.mp3',
          ),
        ],
      ),
    ),
  ];

  if (prayer.hasQunutSubuh) {
    steps.add(
      const PrayerStepGuide(
        stepNumber: 8,
        title: 'Doa Qunut Subuh (I\'tidal Rakaat ke-2)',
        rukunLabel: 'Sunnah Ab\'adh (Mazhab Syafi\'i)',
        instruction:
            'Khusus pada I\'tidal rakaat ke-2 Sholat Subuh sebelum turun sujud, angkat kedua telapak tangan menghadap ke atas di depan dada lalu membaca Doa Qunut. Saat berjamaah sebagai imam, dhamir "nī" diganti menjadi jamak "nā".',
        recitation: RecitationItem(
          id: 'step_qunut_subuh',
          title: 'Doa Qunut Subuh (Audio Qari/Syaikh)',
          subtitle: 'Sunnah Ab\'adh • Mazhab Syafi\'i',
          category: 'sholat',
          segments: [
            RecitationSegment(
              index: 1,
              startMs: 0,
              endMs: 2200,
              arabic: 'اَللّٰهُمَّ اهْدِنِيْ فِيْمَنْ هَدَيْتَ',
              latin: 'Allāhummahdinī fīman hadait,',
              meaning: 'Ya Allah, berilah aku petunjuk sebagaimana orang-orang yang telah Engkau beri petunjuk,',
              audioUrl: '${_h}qunut_s1.mp3',
            ),
            RecitationSegment(
              index: 2,
              startMs: 2200,
              endMs: 5000,
              arabic: 'وَعَافِنِيْ فِيْمَنْ عَافَيْتَ',
              latin: 'wa \'āfinī fīman \'āfait,',
              meaning: 'dan berilah aku kesehatan serta keselamatan sebagaimana orang-orang yang telah Engkau beri keselamatan,',
              audioUrl: '${_h}qunut_s2.mp3',
            ),
            RecitationSegment(
              index: 3,
              startMs: 5000,
              endMs: 8000,
              arabic: 'وَتَوَلَّنِيْ فِيْمَنْ تَوَلَّيْتَ',
              latin: 'wa tawallanī fīman tawallait,',
              meaning: 'dan peliharalah aku sebagaimana orang-orang yang telah Engkau pelihara,',
              audioUrl: '${_h}qunut_s3.mp3',
            ),
            RecitationSegment(
              index: 4,
              startMs: 8000,
              endMs: 11000,
              arabic: 'وَبَارِكْ لِيْ فِيْمَآ اَعْطَيْتَ',
              latin: 'wa bārik lī fīmā a\'thait,',
              meaning: 'dan berkahilah bagiku segala yang telah Engkau karuniakan,',
              audioUrl: '${_h}qunut_s4.mp3',
            ),
            RecitationSegment(
              index: 5,
              startMs: 11000,
              endMs: 13500,
              arabic: 'وَقِنِيْ شَرَّ مَا قَضَيْتَ',
              latin: 'wa qinī syarra mā qadhait,',
              meaning: 'dan lindungilah aku dari keburukan apa yang telah Engkau tetapkan,',
              audioUrl: '${_h}qunut_s5.mp3',
            ),
            RecitationSegment(
              index: 6,
              startMs: 13500,
              endMs: 17000,
              arabic: 'فَاِنَّكَ تَقْضِيْ وَلَا يُقْضٰى عَلَيْكَ',
              latin: 'fa innaka taqdhī wa lā yuqdhā \'alaik,',
              meaning: 'karena sesungguhnya Engkaulah yang menetapkan hukum dan tiada sesuatu pun yang menghukumi-Mu,',
              audioUrl: '${_h}qunut_s6.mp3',
            ),
            RecitationSegment(
              index: 7,
              startMs: 17000,
              endMs: 19800,
              arabic: 'اِنَّهٗ لَا يَذِلُّ مَنْ وَّالَيْتَ',
              latin: 'innahū lā yadzillu maw wālait,',
              meaning: 'sesungguhnya tidak akan hina orang yang Engkau beri pertolongan,',
              audioUrl: '${_h}qunut_s7.mp3',
            ),
            RecitationSegment(
              index: 8,
              startMs: 19800,
              endMs: 22600,
              arabic: 'وَلَا يَعِزُّ مَنْ عَادَيْتَ',
              latin: 'wa lā ya\'izzu man \'ādait,',
              meaning: 'dan tidak akan mulia orang yang Engkau musuhi,',
              audioUrl: '${_h}qunut_s8.mp3',
            ),
            RecitationSegment(
              index: 9,
              startMs: 22600,
              endMs: 25800,
              arabic: 'تَبَارَكْتَ رَبَّنَا وَتَعَالَيْتَ',
              latin: 'tabārakta rabbanā wa ta\'ālait.',
              meaning: 'Maha Berkah Engkau wahai Tuhan kami dan Maha Tinggi Engkau.',
              audioUrl: '${_h}qunut_s9.mp3',
            ),
          ],
        ),
      ),
    );
  }

  int nextNum = steps.length + 1;

  steps.addAll([
    PrayerStepGuide(
      stepNumber: nextNum++,
      title: 'Sujud Pertama & Thuma\'ninah',
      rukunLabel: 'Rukun Fi\'li (Wajib)',
      instruction:
          'Turun sujud sambil mengucap "Allāhu Akbar" (lutut dahulu, lalu telapak tangan, lalu dahi terbuka & hidung). Pastikan 7 anggota sujud menempel mantap dan siku terangkat, lalu baca tasbih sujud 3×.',
      recitation: const RecitationItem(
        id: 'step_sujud',
        title: 'Bacaan Sujud',
        subtitle: 'Dibaca 3× • Mazhab Syafi\'i',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 4200,
            arabic: 'سُبْحَانَ رَبِّيَ الْاَعْلٰى وَبِحَمْدِهٖ',
            latin: 'Subhāna rabbiyal-a\'lā wa bihamdih. (3×)',
            meaning: 'Maha Suci Tuhanku Yang Maha Tinggi dan segala puji bagi-Nya. (Dibaca 3 kali)',
            audioUrl: '${_h}sujud_syafii.mp3',
          ),
        ],
      ),
    ),
    PrayerStepGuide(
      stepNumber: nextNum++,
      title: 'Duduk di Antara Dua Sujud (Iftirasy)',
      rukunLabel: 'Rukun Fi\'li (Wajib)',
      instruction:
          'Bangkit dari sujud pertama lalu duduk Iftirasy (menduduki telapak kaki kiri dan menegakkan telapak kaki kanan menghadap kiblat), kedua telapak tangan di atas paha, lalu baca doa dengan thuma\'ninah.',
      recitation: const RecitationItem(
        id: 'step_duduk_dua_sujud_vo',
        title: 'Doa Duduk di Antara Dua Sujud',
        subtitle: 'Duduk Iftirasy • 8 Permohonan • Voice Over Anda',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 3840,
            arabic: 'رَبِّ اغْفِرْ لِيْ وَارْحَمْنِيْ وَاجْبُرْنِيْ وَارْفَعْنِيْ',
            latin: 'Rabbighfirlī warhamnī wajburnī warfa\'nī,',
            meaning: 'Ya Tuhanku, ampunilah aku, rahmatilah aku, cukupilah kekuranganku, angkatlah derajatku,',
            audioUrl: '${_h}duduk_s1.mp3',
          ),
          RecitationSegment(
            index: 2,
            startMs: 3840,
            endMs: 7340,
            arabic: 'وَارْزُقْنِيْ وَاهْدِنِيْ وَعَافِنِيْ وَاعْفُ عَنِّيْ',
            latin: 'warzuqnī wahdinī wa \'āfinī wa\'fu \'annī.',
            meaning: 'berilah aku rezeki, berilah aku petunjuk, berilah aku kesehatan, dan maafkanlah kesalahanku.',
            audioUrl: '${_h}duduk_s2.mp3',
          ),
        ],
      ),
    ),
    PrayerStepGuide(
      stepNumber: nextNum++,
      title: 'Sujud Kedua (& Duduk Istirahah)',
      rukunLabel: 'Rukun Fi\'li (Wajib)',
      instruction:
          'Kembali sujud kedua dengan bacaan yang sama ("Subhāna rabbiyal-a\'lā wa bihamdih" 3×). Sebelum berdiri ke rakaat berikutnya, Mazhab Syafi\'i menganjurkan duduk istirahah sejenak.',
      recitation: const RecitationItem(
        id: 'step_sujud_kedua',
        title: 'Bacaan Sujud Kedua',
        subtitle: 'Dibaca 3× • Lanjut berdiri atau Tasyahud',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 4200,
            arabic: 'سُبْحَانَ رَبِّيَ الْاَعْلٰى وَبِحَمْدِهٖ',
            latin: 'Subhāna rabbiyal-a\'lā wa bihamdih. (3×)',
            meaning: 'Maha Suci Tuhanku Yang Maha Tinggi dan segala puji bagi-Nya. (Dibaca 3 kali)',
            audioUrl: '${_h}sujud_syafii.mp3',
          ),
        ],
      ),
    ),
  ]);

  if (prayer.hasTasyahudAwal) {
    steps.add(
      PrayerStepGuide(
        stepNumber: nextNum++,
        title: 'Tasyahud (Tahiyat) Awal — Rakaat ke-2',
        rukunLabel: 'Sunnah Ab\'adh (Mazhab Syafi\'i)',
        instruction:
            'Pada akhir rakaat ke-2, duduk Iftirasy. Jari telunjuk kanan diangkat menunjuk saat mengucap "Illallāh". Dalam Mazhab Syafi\'i, Tasyahud Awal disempurnakan hingga shalawat Nabi.',
        recitation: const RecitationItem(
          id: 'step_tasyahud_awal',
          title: 'Bacaan Tasyahud Awal',
          subtitle: 'Duduk Iftirasy • Rakaat ke-2 • Voice Over Anda',
          category: 'sholat',
          segments: [
            RecitationSegment(
              index: 1,
              startMs: 0,
              endMs: 3450,
              arabic: 'اَلتَّحِيَّاتُ لِلّٰهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ',
              latin: 'At-tahiyyātu lillāhi wash-shalawātu wath-thayyibāt.',
              meaning: 'Segala penghormatan, shalawat, dan kebaikan hanyalah milik Allah.',
              audioUrl: '${_h}tahiyyat_awal_s1.mp3',
            ),
            RecitationSegment(
              index: 2,
              startMs: 3450,
              endMs: 7610,
              arabic: 'اَلسَّلَامُ عَلَيْكَ اَيُّهَا النَّبِيُّ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهٗ',
              latin: 'As-salāmu \'alaika ayyuhan-nabiyyu wa rahmatullāhi wa barakātuh.',
              meaning: 'Semoga keselamatan, rahmat Allah, dan keberkahan-Nya tercurah atasmu wahai Nabi.',
              audioUrl: '${_h}tahiyyat_awal_s2.mp3',
            ),
            RecitationSegment(
              index: 3,
              startMs: 7610,
              endMs: 10990,
              arabic: 'اَلسَّلَامُ عَلَيْنَا وَعَلٰى عِبَادِ اللّٰهِ الصَّالِحِيْنَ',
              latin: 'As-salāmu \'alainā wa \'alā \'ibādillāhish-shālihīn.',
              meaning: 'Semoga keselamatan tercurah atas kami dan atas hamba-hamba Allah yang shalih.',
              audioUrl: '${_h}tahiyyat_awal_s3.mp3',
            ),
            RecitationSegment(
              index: 4,
              startMs: 10990,
              endMs: 16830,
              arabic: 'اَشْهَدُ اَنْ لَآ اِلٰهَ اِلَّا اللّٰهُ وَاَشْهَدُ اَنَّ مُحَمَّدًا عَبْدُهٗ وَرَسُوْلُهٗ',
              latin: 'Asyhadu allā ilāha illallāh, wa asyhadu anna Muhammadan \'abduhū wa rasūluh.',
              meaning: 'Aku bersaksi bahwa tiada tuhan selain Allah, dan aku bersaksi bahwa Nabi Muhammad adalah hamba dan utusan-Nya.',
              audioUrl: '${_h}tahiyyat_awal_s4.mp3',
            ),
            RecitationSegment(
              index: 5,
              startMs: 16830,
              endMs: 20880,
              arabic: 'اَللّٰهُمَّ صَلِّ عَلٰى مُحَمَّدٍ وَعَلٰى اٰلِ مُحَمَّدٍ',
              latin: 'Allāhumma shalli \'alā Muhammadiw wa \'alā āli Muhammad.',
              meaning: 'Ya Allah, limpahkanlah rahmat kepada Nabi Muhammad dan keluarga beliau.',
              audioUrl: '${_h}tahiyyat_awal_s5.mp3',
            ),
          ],
        ),
      ),
    );
  }

  steps.addAll([
    PrayerStepGuide(
      stepNumber: nextNum++,
      title: 'Tasyahud (Tahiyat) Akhir — Rakaat ke-${prayer.rakaatCount}',
      rukunLabel: 'Rukun Qawli & Fi\'li (Wajib)',
      instruction:
          'Pada rakaat terakhir (rakaat ke-${prayer.rakaatCount}), duduk Tawarruk (kaki kiri dimasukkan di bawah betis kanan, telapak kaki kanan ditegakkan). Baca Tahiyat lengkap, Shalawat Ibrahimiyah, lalu doa perlindungan 4 perkara sebelum salam.',
      recitation: const RecitationItem(
        id: 'step_tasyahud_akhir',
        title: 'Tasyahud Akhir, Shalawat & Doa (Audio Qari/Syaikh)',
        subtitle: 'Duduk Tawarruk • Mazhab Syafi\'i',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 4480,
            arabic: 'اَلتَّحِيَّاتُ لِلّٰهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ',
            latin: 'At-tahiyyātu lillāhi wash-shalawātu wath-thayyibāt.',
            meaning: 'Segala penghormatan, shalawat, dan kebaikan hanyalah milik Allah.',
            audioUrl: '${_h}tahiyyat_s1.mp3',
          ),
          RecitationSegment(
            index: 2,
            startMs: 4480,
            endMs: 14760,
            arabic: 'اَلسَّلَامُ عَلَيْكَ اَيُّهَا النَّبِيُّ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهٗ، اَلسَّلَامُ عَلَيْنَا وَعَلٰى عِبَادِ اللّٰهِ الصَّالِحِيْنَ',
            latin: 'As-salāmu \'alaika ayyuhan-nabiyyu wa rahmatullāhi wa barakātuh. As-salāmu \'alainā wa \'alā \'ibādillāhish-shālihīn.',
            meaning: 'Semoga keselamatan, rahmat, dan berkah Allah tercurah atasmu wahai Nabi; dan semoga keselamatan tercurah atas kami serta hamba-hamba Allah yang shalih.',
            audioUrl: '${_h}tahiyyat_akhir_s2.mp3',
          ),
          RecitationSegment(
            index: 3,
            startMs: 14760,
            endMs: 23180,
            arabic: 'اَشْهَدُ اَنْ لَآ اِلٰهَ اِلَّا اللّٰهُ وَاَشْهَدُ اَنَّ مُحَمَّدًا عَبْدُهٗ وَرَسُوْلُهٗ',
            latin: 'Asyhadu allā ilāha illallāh, wa asyhadu anna Muhammadan \'abduhū wa rasūluh.',
            meaning: 'Aku bersaksi tiada tuhan selain Allah, dan aku bersaksi bahwa Nabi Muhammad adalah hamba dan utusan-Nya.',
            audioUrl: '${_h}tahiyyat_s4.mp3',
          ),
          RecitationSegment(
            index: 4,
            startMs: 23180,
            endMs: 35260,
            arabic: 'اَللّٰهُمَّ صَلِّ عَلٰى مُحَمَّدٍ وَعَلٰى اٰلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلٰى اِبْرَاهِيْمَ وَعَلٰى اٰلِ اِبْرَاهِيْمَ، اِنَّكَ حَمِيْدٌ مَجِيْدٌ',
            latin: 'Allāhumma shalli \'alā Muhammadiw wa \'alā āli Muhammad, kamā shallaita \'alā Ibrāhīma wa \'alā āli Ibrāhīm, innaka hamīdum majīd.',
            meaning: 'Ya Allah, limpahkanlah rahmat kepada Nabi Muhammad dan keluarga beliau, sebagaimana Engkau melimpahkan rahmat kepada Nabi Ibrahim dan keluarga beliau. Sesungguhnya Engkau Maha Terpuji lagi Maha Mulia.',
            audioUrl: '${_h}shalawat_1.mp3',
          ),
          RecitationSegment(
            index: 5,
            startMs: 35260,
            endMs: 48340,
            arabic: 'اَللّٰهُمَّ بَارِكْ عَلٰى مُحَمَّدٍ وَعَلٰى اٰلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلٰى اِبْرَاهِيْمَ وَعَلٰى اٰلِ اِبْرَاهِيْمَ، اِنَّكَ حَمِيْدٌ مَجِيْدٌ',
            latin: 'Allāhumma bārik \'alā Muhammadiw wa \'alā āli Muhammad, kamā bārakta \'alā Ibrāhīma wa \'alā āli Ibrāhīm, innaka hamīdum majīd.',
            meaning: 'Ya Allah, berkahilah Nabi Muhammad beserta keluarga beliau, sebagaimana Engkau memberkahi Nabi Ibrahim beserta keluarga beliau. Sesungguhnya Engkau Maha Terpuji lagi Maha Mulia.',
            audioUrl: '${_h}shalawat_2.mp3',
          ),
          RecitationSegment(
            index: 6,
            startMs: 48340,
            endMs: 63540,
            arabic: 'اَللّٰهُمَّ اِنِّيْٓ اَعُوْذُ بِكَ مِنْ عَذَابِ الْقَبْرِ وَمِنْ عَذَابِ جَهَنَّمَ وَمِنْ فِتْنَةِ الْمَحْيَا وَالْمَمَاتِ وَمِنْ شَرِّ فِتْنَةِ الْمَسِيْحِ الدَّجَّالِ',
            latin: 'Allāhumma innī a\'ūdzu bika min \'adzābil-qabri, wa min \'adzābi jahannam, wa min fitnatil-mahyā wal-mamāti, wa min syarri fitnatil-masīhid-dajjāl.',
            meaning: 'Ya Allah, sesungguhnya aku berlindung kepada-Mu dari siksa kubur, dari siksa neraka Jahannam, dari fitnah kehidupan dan kematian, serta dari keburukan fitnah Al-Masih Ad-Dajjal.',
            audioUrl: '${_h}doa_sebelum_salam.mp3',
          ),
        ],
      ),
    ),
    PrayerStepGuide(
      stepNumber: nextNum++,
      title: 'Salam Pertama (Kanan) & Salam Kedua (Kiri)',
      rukunLabel: 'Rukun Qawli (Salam ke-1 Wajib)',
      instruction:
          'Menoleh ke kanan hingga pipi kanan tampak dari belakang sambil mengucap salam pertama (wajib), lalu menoleh ke kiri sambil mengucap salam kedua (sunnah). Sholat selesai dengan tertib.',
      recitation: const RecitationItem(
        id: 'step_salam',
        title: 'Bacaan Salam',
        subtitle: 'Penutup Sholat • Kanan lalu Kiri',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 4000,
            arabic: 'اَلسَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ',
            latin: 'As-salāmu \'alaikum wa rahmatullāh. (Kanan, lalu Kiri)',
            meaning: 'Semoga keselamatan dan rahmat Allah tercurah atas kalian.',
            audioUrl: '${_h}salam.mp3',
          ),
        ],
      ),
    ),
  ]);

  return steps;
}

RecitationItem _buildNiatRecitation(String prayerKey, PrayerRole role) {
  final String roleArabic;
  final String roleLatin;
  final String roleMeaning;
  final String roleSuffix;
  switch (role) {
    case PrayerRole.munfarid:
      roleArabic = '';
      roleLatin = '';
      roleMeaning = '';
      roleSuffix = '';
    case PrayerRole.makmum:
      roleArabic = 'مَأْمُوْمًا ';
      roleLatin = 'ma\'mūman ';
      roleMeaning = 'sebagai makmum ';
      roleSuffix = '_makmum';
    case PrayerRole.imam:
      roleArabic = 'اِمَامًا ';
      roleLatin = 'imāman ';
      roleMeaning = 'sebagai imam ';
      roleSuffix = '_imam';
  }

  switch (prayerKey) {
    case 'subuh':
      return RecitationItem(
        id: 'niat_subuh_${role.name}',
        title: 'Niat Sholat Subuh',
        subtitle: '2 Rakaat • Mazhab Syafi\'i',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 6000,
            arabic: 'اُصَلِّيْ فَرْضَ الصُّبْحِ رَكْعَتَيْنِ مُسْتَقْبِلَ الْقِبْلَةِ اَدَآءً $roleArabicلِلّٰهِ تَعَالٰى',
            latin: 'Ushallī fardhash-shubhi rak\'ataini mustaqbilal-qiblati adā\'an ${roleLatin}lillāhi ta\'ālā.',
            meaning: 'Aku niat sholat fardhu Subuh dua rakaat menghadap kiblat tepat waktu ${roleMeaning}karena Allah Ta\'ala.',
            audioUrl: '${_h}niat_subuh$roleSuffix.mp3',
          ),
        ],
      );
    case 'dzuhur':
      return RecitationItem(
        id: 'niat_dzuhur_${role.name}',
        title: 'Niat Sholat Dzuhur',
        subtitle: '4 Rakaat • Mazhab Syafi\'i',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 6300,
            arabic: 'اُصَلِّيْ فَرْضَ الظُّهْرِ اَرْبَعَ رَكَعَاتٍ مُسْتَقْبِلَ الْقِبْلَةِ اَدَآءً $roleArabicلِلّٰهِ تَعَالٰى',
            latin: 'Ushallī fardhazh-zhuhri arba\'a raka\'ātin mustaqbilal-qiblati adā\'an ${roleLatin}lillāhi ta\'ālā.',
            meaning: 'Aku niat sholat fardhu Dzuhur empat rakaat menghadap kiblat tepat waktu ${roleMeaning}karena Allah Ta\'ala.',
            audioUrl: '${_h}niat_dzuhur$roleSuffix.mp3',
          ),
        ],
      );
    case 'ashar':
      return RecitationItem(
        id: 'niat_ashar_${role.name}',
        title: 'Niat Sholat Ashar',
        subtitle: '4 Rakaat • Mazhab Syafi\'i',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 6300,
            arabic: 'اُصَلِّيْ فَرْضَ الْعَصْرِ اَرْبَعَ رَكَعَاتٍ مُسْتَقْبِلَ الْقِبْلَةِ اَدَآءً $roleArabicلِلّٰهِ تَعَالٰى',
            latin: 'Ushallī fardhal-\'ashri arba\'a raka\'ātin mustaqbilal-qiblati adā\'an ${roleLatin}lillāhi ta\'ālā.',
            meaning: 'Aku niat sholat fardhu Ashar empat rakaat menghadap kiblat tepat waktu ${roleMeaning}karena Allah Ta\'ala.',
            audioUrl: '${_h}niat_ashar$roleSuffix.mp3',
          ),
        ],
      );
    case 'maghrib':
      return RecitationItem(
        id: 'niat_maghrib_${role.name}',
        title: 'Niat Sholat Maghrib',
        subtitle: '3 Rakaat • Mazhab Syafi\'i',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 6400,
            arabic: 'اُصَلِّيْ فَرْضَ الْمَغْرِبِ ثَلَاثَ رَكَعَاتٍ مُسْتَقْبِلَ الْقِبْلَةِ اَدَآءً $roleArabicلِلّٰهِ تَعَالٰى',
            latin: 'Ushallī fardhal-maghribi tsalātsa raka\'ātin mustaqbilal-qiblati adā\'an ${roleLatin}lillāhi ta\'ālā.',
            meaning: 'Aku niat sholat fardhu Maghrib tiga rakaat menghadap kiblat tepat waktu ${roleMeaning}karena Allah Ta\'ala.',
            audioUrl: '${_h}niat_maghrib$roleSuffix.mp3',
          ),
        ],
      );
    default:
      return RecitationItem(
        id: 'niat_isya_${role.name}',
        title: 'Niat Sholat Isya',
        subtitle: '4 Rakaat • Mazhab Syafi\'i',
        category: 'sholat',
        segments: [
          RecitationSegment(
            index: 1,
            startMs: 0,
            endMs: 6400,
            arabic: 'اُصَلِّيْ فَرْضَ الْعِشَآءِ اَرْبَعَ رَكَعَاتٍ مُسْتَقْبِلَ الْقِبْلَةِ اَدَآءً $roleArabicلِلّٰهِ تَعَالٰى',
            latin: 'Ushallī fardhal-\'isyā\'i arba\'a raka\'ātin mustaqbilal-qiblati adā\'an ${roleLatin}lillāhi ta\'ālā.',
            meaning: 'Aku niat sholat fardhu Isya empat rakaat menghadap kiblat tepat waktu ${roleMeaning}karena Allah Ta\'ala.',
            audioUrl: '${_h}niat_isya$roleSuffix.mp3',
          ),
        ],
      );
  }
}
