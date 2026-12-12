import 'models/islamic_content_models.dart';
import 'thaharah_and_daily_surahs_data.dart';

const String _hs = 'asset:///assets/audio/human/';

/// Menu Tambahan: Sholat Tahajud, Dhuha, Witir, Rawatib, Istikharah, Taubat, Hajat, & Sholat Jenazah.
/// Seluruh tulisan Latin menggunakan standar Kemenag RI / pesantren Indonesia.
List<SunnahPrayerGuide> buildSunnahAndJenazahGuides({
  JenazahGender jenazahGender = JenazahGender.lakiLaki,
  PrayerRole role = PrayerRole.munfarid,
  RecitationItem? alFatihahRecitation,
}) {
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

  return [
    SunnahPrayerGuide(
      id: 'sunnah_tahajud',
      name: 'Sholat Tahajud',
      arabicName: 'صَلَاةُ التَّهَجُّدِ',
      rulingLabel: 'Sunnah Mu\'akkad',
      rakaatSummary: 'Minimal 2 rakaat (tanpa batas maksimal, 2 rakaat 1 salam)',
      bestTime: 'Setelah bangun tidur malam, paling utama sepertiga malam terakhir',
      overview:
          'Dalam Mazhab Syafi\'i, syarat Tahajud adalah dikerjakan setelah sholat Isya dan sesudah tidur (walau sebentar). Ditutup dengan Sholat Witir.',
      steps: [
        PrayerStepGuide(
          stepNumber: 1,
          title: 'Niat Sholat Tahajud',
          rukunLabel: 'Niat (2 Rakaat Salam)',
          instruction:
              'Kerjakan 2 rakaat demi 2 rakaat dengan tata cara rukun yang sama seperti Sholat Subuh (tanpa Qunut).',
          recitation: RecitationItem(
            id: 'sunnah_niat_tahajud_${role.name}',
            title: 'Niat Sholat Tahajud',
            subtitle: '2 Rakaat • Sunnah Mu\'akkad',
            category: 'sunnah',
            segments: [
              RecitationSegment(
                index: 1,
                startMs: 0,
                endMs: 4500,
                arabic: 'اُصَلِّيْ سُنَّةَ التَّهَجُّدِ رَكْعَتَيْنِ $roleArabicلِلّٰهِ تَعَالٰى',
                latin: 'Ushallī sunnatat-tahajjudi rak\'ataini ${roleLatin}lillāhi ta\'ālā.',
                meaning: 'Aku niat sholat sunnah Tahajud dua rakaat ${roleMeaning}karena Allah Ta\'ala.',
                audioUrl: '${_hs}niat_tahajud$roleSuffix.mp3',
              ),
            ],
          ),
        ),
        const PrayerStepGuide(
          stepNumber: 2,
          title: 'Doa Setelah Sholat Tahajud',
          rukunLabel: 'Doa Shahih HR. Bukhari & Muslim',
          instruction:
              'Setelah salam, perbanyak istighfar lalu membaca doa ma\'tsur Rasulullah SAW setelah Tahajud.',
          recitation: RecitationItem(
            id: 'sunnah_doa_tahajud',
            title: 'Doa Setelah Sholat Tahajud',
            subtitle: 'HR. Bukhari & Muslim',
            category: 'sunnah',
            segments: [
              RecitationSegment(
                index: 1,
                startMs: 0,
                endMs: 7800,
                arabic: 'اَللّٰهُمَّ لَكَ الْحَمْدُ اَنْتَ نُوْرُ السَّمٰوٰتِ وَالْاَرْضِ وَمَنْ فِيْهِنَّ',
                latin: 'Allāhumma lakal-hamdu anta nūrus-samāwāti wal-ardhi wa man fīhinn.',
                meaning: 'Ya Allah, segala puji bagi-Mu, Engkaulah Cahaya langit dan bumi serta segala isinya.',
                audioUrl: '${_hs}doa_tahajud_1.mp3',
              ),
              RecitationSegment(
                index: 2,
                startMs: 7800,
                endMs: 15200,
                arabic: 'وَلَكَ الْحَمْدُ اَنْتَ قَيِّمُ السَّمٰوٰتِ وَالْاَرْضِ وَمَنْ فِيْهِنَّ',
                latin: 'Wa lakal-hamdu anta qayyimus-samāwāti wal-ardhi wa man fīhinn.',
                meaning: 'Segala puji bagi-Mu, Engkaulah Penegak langit dan bumi serta segala isinya.',
                audioUrl: '${_hs}doa_tahajud_2.mp3',
              ),
              RecitationSegment(
                index: 3,
                startMs: 15200,
                endMs: 29200,
                arabic: 'فَاغْفِرْ لِيْ مَا قَدَّمْتُ وَمَآ اَخَّرْتُ وَمَآ اَسْرَرْتُ وَمَآ اَعْلَنْتُ، اَنْتَ الْمُقَدِّمُ وَاَنْتَ الْمُؤَخِّرُ، لَآ اِلٰهَ اِلَّآ اَنْتَ',
                latin: 'Faghfir lī mā qaddamtu wa mā akhkhartu wa mā asrartu wa mā a\'lant, antal-muqaddimu wa antal-mu\'akhkhir, lā ilāha illā ant.',
                meaning: 'Maka ampunilah dosaku yang terdahulu maupun yang kemudian, yang tersembunyi maupun yang tampak. Engkaulah Yang Maha Mendahulukan dan Maha Mengakhirkan, tiada tuhan selain Engkau.',
                audioUrl: '${_hs}doa_tahajud_3.mp3',
              ),
            ],
          ),
        ),
      ],
    ),
    const SunnahPrayerGuide(
      id: 'sunnah_dhuha',
      name: 'Sholat Dhuha',
      arabicName: 'صَلَاةُ الضُّحٰى',
      rulingLabel: 'Sunnah Mu\'akkad',
      rakaatSummary: 'Minimal 2 rakaat, utama 4–8 rakaat (maksimal 12 rakaat)',
      bestTime: '15–20 menit setelah Matahari Terbit (Syuruq) hingga menjelang Zawal',
      overview:
          'Sholat sunnah di waktu pagi ketika matahari naik sepenggalah. Dalam Mazhab Syafi\'i, rakaat 1 dianjurkan membaca Asy-Syams/Al-Kafirun dan rakaat 2 membaca Ad-Dhuha/Al-Ikhlas.',
      steps: [
        PrayerStepGuide(
          stepNumber: 1,
          title: 'Niat Sholat Dhuha',
          rukunLabel: 'Niat (2 Rakaat Salam)',
          instruction: 'Kerjakan 2 rakaat per salam dengan bacaan sirr (pelan).',
          recitation: RecitationItem(
            id: 'sunnah_niat_dhuha',
            title: 'Niat Sholat Dhuha',
            subtitle: '2 Rakaat • Sunnah Mu\'akkad',
            category: 'sunnah',
            segments: [
              RecitationSegment(
                index: 1,
                startMs: 0,
                endMs: 3440,
                arabic: 'اُصَلِّيْ سُنَّةَ الضُّحٰى رَكْعَتَيْنِ لِلّٰهِ تَعَالٰى',
                latin: 'Ushallī sunnatadh-dhuhā rak\'ataini lillāhi ta\'ālā.',
                meaning: 'Aku niat sholat sunnah Dhuha dua rakaat karena Allah Ta\'ala.',
                audioUrl: '${_hs}niat_dhuha.mp3',
              ),
            ],
          ),
        ),
        PrayerStepGuide(
          stepNumber: 2,
          title: 'Doa Setelah Sholat Dhuha',
          rukunLabel: 'Doa Memohon Keberkahan Rezeki',
          instruction: 'Dibaca setelah selesai salam Sholat Dhuha.',
          recitation: RecitationItem(
            id: 'sunnah_doa_dhuha',
            title: 'Doa Sholat Dhuha Lengkap',
            subtitle: 'Rujukan Ulama Syafi\'iyyah',
            category: 'sunnah',
            segments: [
              RecitationSegment(
                index: 1,
                startMs: 0,
                endMs: 12800,
                arabic: 'اَللّٰهُمَّ اِنَّ الضُّحَآءَ ضُحَآؤُكَ، وَالْبَهَآءَ بَهَآؤُكَ، وَالْجَمَالَ جَمَالُكَ، وَالْقُوَّةَ قُوَّتُكَ، وَالْقُدْرَةَ قُدْرَتُكَ، وَالْعِصْمَةَ عِصْمَتُكَ',
                latin: 'Allāhumma innadh-dhuhā\'a dhuhā\'uka, wal-bahā\'a bahā\'uka, wal-jamāla jamāluka, wal-quwwata quwwatuka, wal-qudrata qudratuka, wal-\'ishmata \'ishmatuk.',
                meaning: 'Ya Allah, sesungguhnya waktu Dhuha adalah milik-Mu, keagungan adalah keagungan-Mu, keindahan adalah keindahan-Mu, kekuatan adalah kekuatan-Mu, kekuasaan adalah kekuasaan-Mu, dan perlindungan adalah perlindungan-Mu.',
                audioUrl: '${_hs}doa_dhuha_1.mp3',
              ),
              RecitationSegment(
                index: 2,
                startMs: 12800,
                endMs: 26700,
                arabic: 'اَللّٰهُمَّ اِنْ كَانَ رِزْقِيْ فِى السَّمَآءِ فَاَنْزِلْهُ، وَاِنْ كَانَ فِى الْاَرْضِ فَاَخْرِجْهُ، وَاِنْ كَانَ مُعْسِرًا فَيَسِّرْهُ، وَاِنْ كَانَ حَرَامًا فَطَهِّرْهُ، وَاِنْ كَانَ بَعِيْدًا فَقَرِّبْهُ',
                latin: 'Allāhumma in kāna rizqī fis-samā\'i fa anzilhu, wa in kāna fil-ardhi fa akhrijhu, wa in kāna mu\'siran fa yassirhu, wa in kāna harāman fa thahhirhu, wa in kāna ba\'īdan fa qarribhu.',
                meaning: 'Ya Allah, jika rezekiku berada di langit maka turunkanlah, jika di dalam bumi maka keluarkanlah, jika sulit maka mudahkanlah, jika haram maka sucikanlah, dan jika jauh maka dekatkanlah.',
                audioUrl: '${_hs}doa_dhuha_2.mp3',
              ),
              RecitationSegment(
                index: 3,
                startMs: 26700,
                endMs: 35300,
                arabic: 'بِحَقِّ ضُحَآئِكَ وَبَهَآئِكَ وَجَمَالِكَ وَقُوَّتِكَ وَقُدْرَتِكَ، اٰتِنِيْ مَآ اٰتَيْتَ عِبَادَكَ الصَّالِحِيْنَ',
                latin: 'Bihaqqi dhuhā\'ika wa bahā\'ika wa jamālika wa quwwatika wa qudratika, ātinī mā ātaita \'ibādakash-shālihīn.',
                meaning: 'Dengan hak waktu Dhuha-Mu, keagungan-Mu, keindahan-Mu, kekuatan-Mu, dan kekuasaan-Mu, limpahkanlah kepadaku segala yang telah Engkau berikan kepada hamba-hamba-Mu yang shalih.',
                audioUrl: '${_hs}doa_dhuha_3.mp3',
              ),
            ],
          ),
        ),
      ],
    ),
    _buildJenazahGuide(
      jenazahGender,
      role: role,
      alFatihahRecitation: alFatihahRecitation,
    ),
    SunnahPrayerGuide(
      id: 'sunnah_witir',
      name: 'Sholat Witir',
      arabicName: 'صَلَاةُ الْوِتْرِ',
      rulingLabel: 'Sunnah Mu\'akkad',
      rakaatSummary: 'Ganjil: minimal 1 rakaat, sempurna paling rendah 3 rakaat (2 + 1)',
      bestTime: 'Setelah Sholat Isya hingga terbit fajar Subuh (penutup sholat malam)',
      overview:
          'Dalam Mazhab Syafi\'i, cara paling utama untuk 3 rakaat adalah dipisah (2 rakaat salam, lalu 1 rakaat salam). Pada rakaat terakhir membaca Al-Ikhlas, Al-Falaq, dan An-Nas.',
      steps: [
        PrayerStepGuide(
          stepNumber: 1,
          title: 'Niat Sholat Witir (2 Rakaat & 1 Rakaat)',
          rukunLabel: 'Niat',
          instruction:
              'Jika mengerjakan 3 rakaat dengan cara 2+1 salam, gunakan niat 2 rakaat dahulu, lalu ditutup niat 1 rakaat Witir.',
          recitation: RecitationItem(
            id: 'sunnah_niat_witir_${role.name}',
            title: 'Niat Sholat Witir',
            subtitle: '2 Rakaat + 1 Rakaat Penutup',
            category: 'sunnah',
            segments: [
              RecitationSegment(
                index: 1,
                startMs: 0,
                endMs: 4600,
                arabic: 'اُصَلِّيْ سُنَّةً مِنَ الْوِتْرِ رَكْعَتَيْنِ $roleArabicلِلّٰهِ تَعَالٰى',
                latin: 'Ushallī sunnatam minal-witri rak\'ataini ${roleLatin}lillāhi ta\'ālā.',
                meaning: 'Aku niat sholat sunnah bagian dari Witir dua rakaat ${roleMeaning}karena Allah Ta\'ala.',
                audioUrl: '${_hs}niat_witir_2$roleSuffix.mp3',
              ),
              RecitationSegment(
                index: 2,
                startMs: 4600,
                endMs: 8800,
                arabic: 'اُصَلِّيْ سُنَّةَ الْوِتْرِ رَكْعَةً $roleArabicلِلّٰهِ تَعَالٰى',
                latin: 'Ushallī sunnatal-witri rak\'atan ${roleLatin}lillāhi ta\'ālā.',
                meaning: 'Aku niat sholat sunnah Witir satu rakaat ${roleMeaning}karena Allah Ta\'ala.',
                audioUrl: '${_hs}niat_witir_1$roleSuffix.mp3',
              ),
            ],
          ),
        ),
        const PrayerStepGuide(
          stepNumber: 2,
          title: 'Dzikir Setelah Salam Sholat Witir',
          rukunLabel: 'Sunnah HR. Abu Dawud & Nasa\'i',
          instruction:
              'Dibaca 3× setelah salam Witir, dengan memanjangkan dan mengeraskan suara pada bacaan yang ketiga.',
          recitation: RecitationItem(
            id: 'sunnah_dzikir_witir',
            title: 'Dzikir Ba\'da Witir',
            subtitle: 'Dibaca 3×',
            category: 'sunnah',
            segments: [
              RecitationSegment(
                index: 1,
                startMs: 0,
                endMs: 4200,
                arabic: 'سُبْحَانَ الْمَلِكِ الْقُدُّوْسِ',
                latin: 'Subhānal-malikil-quddūs. (3×)',
                meaning: 'Maha Suci Allah, Raja Yang Maha Kudus.',
                audioUrl: '${_hs}dzikir_witir.mp3',
              ),
            ],
          ),
        ),
      ],
    ),
    const SunnahPrayerGuide(
      id: 'sunnah_rawatib',
      name: 'Sholat Sunnah Rawatib',
      arabicName: 'السُّنَنُ الرَّوَاتِبُ',
      rulingLabel: 'Sunnah Mu\'akkad (10 Rakaat)',
      rakaatSummary: '2 Qabliyah Subuh • 2 Qabliyah & 2 Ba\'diyah Dzuhur • 2 Ba\'diyah Maghrib • 2 Ba\'diyah Isya',
      bestTime: 'Mengiringi (sebelum/sesudah) Sholat Fardhu 5 Waktu',
      overview:
          'Dalam Mazhab Syafi\'i terdapat 10 rakaat Rawatib Mu\'akkad (sangat dianjurkan) dan tambahan Ghairu Mu\'akkad (+2 Qabliyah/Ba\'diyah Dzuhur, 4 Qabliyah Ashar, 2 Qabliyah Maghrib, 2 Qabliyah Isya).',
      steps: [
        PrayerStepGuide(
          stepNumber: 1,
          title: 'Niat Rawatib Qabliyah & Ba\'diyah',
          rukunLabel: '2 Rakaat Salam',
          instruction:
              'Dua rakaat Qabliyah Subuh lebih baik daripada dunia dan seluruh isinya (HR. Muslim).',
          recitation: RecitationItem(
            id: 'sunnah_niat_rawatib',
            title: 'Niat Rawatib Qabliyah & Ba\'diyah',
            subtitle: '2 Rakaat • Mazhab Syafi\'i',
            category: 'sunnah',
            segments: [
              RecitationSegment(
                index: 1,
                startMs: 0,
                endMs: 4280,
                arabic: 'اُصَلِّيْ سُنَّةَ الصُّبْحِ رَكْعَتَيْنِ قَبْلِيَّةً لِلّٰهِ تَعَالٰى',
                latin: 'Ushallī sunnatash-shubhi rak\'ataini qabliyyatan lillāhi ta\'ālā.',
                meaning: 'Aku niat sholat sunnah Qabliyah Subuh dua rakaat karena Allah Ta\'ala.',
                audioUrl: '${_hs}niat_rawatib_subuh.mp3',
              ),
              RecitationSegment(
                index: 2,
                startMs: 4280,
                endMs: 8720,
                arabic: 'اُصَلِّيْ سُنَّةَ الْمَغْرِبِ رَكْعَتَيْنِ بَعْدِيَّةً لِلّٰهِ تَعَالٰى',
                latin: 'Ushallī sunnatal-maghribi rak\'ataini ba\'diyyatan lillāhi ta\'ālā.',
                meaning: 'Aku niat sholat sunnah Ba\'diyah Maghrib dua rakaat karena Allah Ta\'ala. (Ganti nama sholat untuk Dzuhur / Isya).',
                audioUrl: '${_hs}niat_rawatib_maghrib.mp3',
              ),
            ],
          ),
        ),
      ],
    ),
    const SunnahPrayerGuide(
      id: 'sunnah_istikharah_taubat_hajat',
      name: 'Sholat Istikharah, Taubat & Hajat',
      arabicName: 'الْاِسْتِخَارَةُ وَالتَّوْبَةُ وَالْحَاجَةُ',
      rulingLabel: 'Sunnah (Kebutuhan Khusus)',
      rakaatSummary: '2 Rakaat per sholat (di luar waktu larangan sholat)',
      bestTime: 'Kapan saja selain waktu terlarang (utama pada sepertiga malam)',
      overview:
          'Tiga sholat sunnah penting: Istikharah (memohon petunjuk pilihan terbaik), Taubat (memohon ampun sungguh-sungguh atas dosa), dan Hajat (memohon dikabulkannya keperluan penting).',
      steps: [
        PrayerStepGuide(
          stepNumber: 1,
          title: 'Niat Sholat Istikharah, Taubat & Hajat',
          rukunLabel: 'Niat (2 Rakaat)',
          instruction: 'Pilih niat sesuai tujuan sholat sunnah 2 rakaat yang akan dikerjakan.',
          recitation: RecitationItem(
            id: 'sunnah_niat_khusus',
            title: 'Niat Istikharah, Taubat & Hajat',
            subtitle: '2 Rakaat • Sunnah',
            category: 'sunnah',
            segments: [
              RecitationSegment(
                index: 1,
                startMs: 0,
                endMs: 3860,
                arabic: 'اُصَلِّيْ سُنَّةَ الْاِسْتِخَارَةِ رَكْعَتَيْنِ لِلّٰهِ تَعَالٰى',
                latin: 'Ushallī sunnatal-istikhārati rak\'ataini lillāhi ta\'ālā.',
                meaning: 'Aku niat sholat sunnah Istikharah dua rakaat karena Allah Ta\'ala.',
                audioUrl: '${_hs}niat_istikharah.mp3',
              ),
              RecitationSegment(
                index: 2,
                startMs: 3860,
                endMs: 7520,
                arabic: 'اُصَلِّيْ سُنَّةَ التَّوْبَةِ رَكْعَتَيْنِ لِلّٰهِ تَعَالٰى',
                latin: 'Ushallī sunnatat-taubati rak\'ataini lillāhi ta\'ālā.',
                meaning: 'Aku niat sholat sunnah Taubat dua rakaat karena Allah Ta\'ala.',
                audioUrl: '${_hs}niat_taubat.mp3',
              ),
              RecitationSegment(
                index: 3,
                startMs: 7520,
                endMs: 11220,
                arabic: 'اُصَلِّيْ سُنَّةَ الْحَاجَةِ رَكْعَتَيْنِ لِلّٰهِ تَعَالٰى',
                latin: 'Ushallī sunnatal-hājati rak\'ataini lillāhi ta\'ālā.',
                meaning: 'Aku niat sholat sunnah Hajat dua rakaat karena Allah Ta\'ala.',
                audioUrl: '${_hs}niat_hajat.mp3',
              ),
            ],
          ),
        ),
        PrayerStepGuide(
          stepNumber: 2,
          title: 'Inti Doa Istikharah (HR. Bukhari)',
          rukunLabel: 'Dibaca Setelah Salam',
          instruction: 'Sebutkan urusan/pilihan Anda saat membaca doa ini dengan tulus berserah kepada Allah.',
          recitation: RecitationItem(
            id: 'sunnah_doa_istikharah',
            title: 'Doa Sholat Istikharah',
            subtitle: 'HR. Bukhari',
            category: 'sunnah',
            segments: [
              RecitationSegment(
                index: 1,
                startMs: 0,
                endMs: 10200,
                arabic: 'اَللّٰهُمَّ اِنِّيْٓ اَسْتَخِيْرُكَ بِعِلْمِكَ وَاَسْتَقْدِرُكَ بِقُدْرَتِكَ وَاَسْأَلُكَ مِنْ فَضْلِكَ الْعَظِيْمِ',
                latin: 'Allāhumma innī astakhīruka bi\'ilmika wa astaqdiruka biqudratika wa as\'aluka min fadhlikal-\'azhīm.',
                meaning: 'Ya Allah, sesungguhnya aku memohon pilihan yang tepat kepada-Mu dengan ilmu-Mu, memohon kekuatan dengan kekuasaan-Mu, dan memohon sebagian dari karunia-Mu Yang Maha Agung.',
                audioUrl: '${_hs}doa_istikharah_1.mp3',
              ),
              RecitationSegment(
                index: 2,
                startMs: 10200,
                endMs: 19400,
                arabic: 'فَاِنَّكَ تَقْدِرُ وَلَآ اَقْدِرُ وَتَعْلَمُ وَلَآ اَعْلَمُ وَاَنْتَ عَلَّامُ الْغُيُوْبِ',
                latin: 'Fa innaka taqdiru wa lā aqdiru, wa ta\'lamu wa lā a\'lamu, wa anta \'allāmul-ghuyūb.',
                meaning: 'Sesungguhnya Engkau Mahakuasa sedangkan aku tidak berkuasa, Engkau Maha Mengetahui sedangkan aku tidak mengetahui, dan Engkau Maha Mengetahui segala yang gaib.',
                audioUrl: '${_hs}doa_istikharah_2.mp3',
              ),
              RecitationSegment(
                index: 3,
                startMs: 19400,
                endMs: 24800,
                arabic: 'وَاقْدُرْ لِيَ الْخَيْرَ حَيْثُ كَانَ ثُمَّ اَرْضِنِيْ بِهٖ',
                latin: 'Waqdur liyal-khaira haitsu kāna tsumma ardhinī bih.',
                meaning: 'Dan tetapkanlah kebaikan bagiku di mana saja berada, kemudian jadikanlah hatiku ridha dengannya.',
                audioUrl: '${_hs}doa_istikharah_3.mp3',
              ),
            ],
          ),
        ),
      ],
    ),
  ];
}

SunnahPrayerGuide _buildJenazahGuide(
  JenazahGender gender, {
  PrayerRole role = PrayerRole.munfarid,
  RecitationItem? alFatihahRecitation,
}) {
  final isMale = gender == JenazahGender.lakiLaki;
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
  final posisiImam = isMale
      ? 'Untuk jenazah LAKI-LAKI, imam/orang yang mensholati berdiri sejajar dengan KEPALA jenazah.'
      : 'Untuk jenazah PEREMPUAN, imam/orang yang mensholati berdiri sejajar dengan PINGGANG/TENGAH jenazah.';

  return SunnahPrayerGuide(
    id: 'fardhu_kifayah_jenazah',
    name: 'Sholat Jenazah',
    arabicName: 'صَلَاةُ الْجَنَازَةِ',
    rulingLabel: 'Fardhu Kifayah (4 Takbir)',
    rakaatSummary: '4 Takbir sambil berdiri (TANPA ruku\', i\'tidal, dan sujud)',
    bestTime: 'Setelah jenazah dimandikan & dikafani sebelum dimakamkan',
    overview:
        'Sholat Jenazah terdiri dari 7 rukun dalam Mazhab Syafi\'i: Niat, Berdiri bagi yang mampu, 4 Takbir, Al-Fatihah, Shalawat Nabi, Doa untuk Jenazah, dan Salam. $posisiImam',
    isJenazah: true,
    steps: [
      PrayerStepGuide(
        stepNumber: 1,
        title: isMale
            ? 'Niat Sholat Jenazah (Laki-laki)'
            : 'Niat Sholat Jenazah (Perempuan)',
        rukunLabel: 'Rukun 1 • Posisi & Niat',
        instruction: '$posisiImam Hadirkan niat bersamaan Takbir ke-1.',
        recitation: RecitationItem(
          id: isMale
              ? 'jenazah_niat_laki_${role.name}'
              : 'jenazah_niat_perempuan_${role.name}',
          title: isMale
              ? 'Niat Sholat Jenazah Laki-laki'
              : 'Niat Sholat Jenazah Perempuan',
          subtitle: '4 Takbir • Fardhu Kifayah',
          category: 'sunnah',
          segments: [
            RecitationSegment(
              index: 1,
              startMs: 0,
              endMs: 6700,
              arabic: isMale
                  ? 'اُصَلِّيْ عَلٰى هٰذَا الْمَيِّتِ اَرْبَعَ تَكْبِيْرَاتٍ فَرْضَ الْكِفَايَةِ $roleArabicلِلّٰهِ تَعَالٰى'
                  : 'اُصَلِّيْ عَلٰى هٰذِهِ الْمَيِّتَةِ اَرْبَعَ تَكْبِيْرَاتٍ فَرْضَ الْكِفَايَةِ $roleArabicلِلّٰهِ تَعَالٰى',
              latin: isMale
                  ? 'Ushallī \'alā hādzal-mayyiti arba\'a takbīrātin fardhal-kifāyati ${roleLatin}lillāhi ta\'ālā.'
                  : 'Ushallī \'alā hādzihil-mayyitati arba\'a takbīrātin fardhal-kifāyati ${roleLatin}lillāhi ta\'ālā.',
              meaning: isMale
                  ? 'Aku niat mensholati jenazah laki-laki ini empat takbir fardhu kifayah ${roleMeaning}karena Allah Ta\'ala.'
                  : 'Aku niat mensholati jenazah perempuan ini empat takbir fardhu kifayah ${roleMeaning}karena Allah Ta\'ala.',
              audioUrl: isMale
                  ? '${_hs}jenazah_niat_laki$roleSuffix.mp3'
                  : '${_hs}jenazah_niat_perempuan$roleSuffix.mp3',
            ),
          ],
        ),
      ),
      PrayerStepGuide(
        stepNumber: 2,
        title: 'Takbir ke-1: Membaca Surah Al-Fatihah',
        rukunLabel: 'Takbir 1 • Rukun Wajib',
        instruction:
            'Ucapkan "Allāhu Akbar" sambil mengangkat tangan, bersedekap, lalu langsung membaca Surah Al-Fatihah lengkap (tanpa Doa Iftitah).',
        recitation: alFatihahRecitation ?? kSurahAlFatihah,
      ),
      const PrayerStepGuide(
        stepNumber: 3,
        title: 'Takbir ke-2: Membaca Shalawat Nabi',
        rukunLabel: 'Takbir 2 • Rukun Wajib',
        instruction:
            'Angkat kedua tangan mengucap "Allāhu Akbar", lalu membaca Shalawat Nabi (paling sempurna Shalawat Ibrahimiyah).',
        recitation: RecitationItem(
          id: 'jenazah_takbir_2',
          title: 'Shalawat Nabi (Takbir ke-2)',
          subtitle: 'Shalawat Ibrahimiyah',
          category: 'sholat',
          segments: [
            RecitationSegment(
              index: 1,
              startMs: 0,
              endMs: 12500,
              arabic: 'اَللّٰهُمَّ صَلِّ عَلٰى مُحَمَّدٍ وَعَلٰى اٰلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلٰى اِبْرَاهِيْمَ وَعَلٰى اٰلِ اِبْرَاهِيْمَ',
              latin: 'Allāhumma shalli \'alā Muhammadiw wa \'alā āli Muhammad, kamā shallaita \'alā Ibrāhīma wa \'alā āli Ibrāhīm.',
              meaning: 'Ya Allah, limpahkanlah rahmat kepada Nabi Muhammad beserta keluarganya sebagaimana Engkau melimpahkan rahmat kepada Nabi Ibrahim beserta keluarganya.',
              audioUrl: '${_hs}shalawat_1.mp3',
            ),
            RecitationSegment(
              index: 2,
              startMs: 12500,
              endMs: 29000,
              arabic: 'وَبَارِكْ عَلٰى مُحَمَّدٍ وَعَلٰى اٰلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلٰى اِبْرَاهِيْمَ وَعَلٰى اٰلِ اِبْرَاهِيْمَ، فِى الْعٰلَمِيْنَ اِنَّكَ حَمِيْدٌ مَجِيْدٌ',
              latin: 'Wa bārik \'alā Muhammadiw wa \'alā āli Muhammad, kamā bārakta \'alā Ibrāhīma wa \'alā āli Ibrāhīm, fil-\'ālamīna innaka hamīdum majīd.',
              meaning: 'Dan berkahilah Nabi Muhammad beserta keluarganya sebagaimana Engkau memberkahi Nabi Ibrahim beserta keluarganya di seluruh alam. Sesungguhnya Engkau Maha Terpuji lagi Maha Mulia.',
              audioUrl: '${_hs}shalawat_2.mp3',
            ),
          ],
        ),
      ),
      PrayerStepGuide(
        stepNumber: 4,
        title: isMale
            ? 'Takbir ke-3: Doa Khusus Jenazah (Laki-laki)'
            : 'Takbir ke-3: Doa Khusus Jenazah (Perempuan)',
        rukunLabel: 'Takbir 3 • Rukun Wajib',
        instruction:
            'Ucapkan "Allāhu Akbar" lalu panjatkan doa ampunan dan rahmat khusus bagi jenazah (HR. Muslim).',
        recitation: RecitationItem(
          id: isMale ? 'jenazah_takbir_3_laki' : 'jenazah_takbir_3_perempuan',
          title: 'Doa Jenazah Takbir ke-3',
          subtitle: isMale ? 'Dhamir Laki-laki (lahu)' : 'Dhamir Perempuan (lahā)',
          category: 'sunnah',
          segments: [
            RecitationSegment(
              index: 1,
              startMs: 0,
              endMs: 5600,
              arabic: isMale
                  ? 'اَللّٰهُمَّ اغْفِرْ لَهٗ وَارْحَمْهُ وَعَافِهٖ وَاعْفُ عَنْهُ'
                  : 'اَللّٰهُمَّ اغْفِرْ لَهَا وَارْحَمْهَا وَعَافِهَا وَاعْفُ عَنْهَا',
              latin: isMale
                  ? 'Allāhummaghfir lahū warhamhu wa \'āfihī wa\'fu \'anhu,'
                  : 'Allāhummaghfir lahā warhamhā wa \'āfihā wa\'fu \'anhā,',
              meaning: 'Ya Allah, ampunilah dia, rahmatilah dia, sejahterakanlah dia, dan maafkanlah kesalahannya,',
              audioUrl: isMale ? '${_hs}jenazah_3_s1.mp3' : '${_hs}jenazah_3_p_s1.mp3',
            ),
            RecitationSegment(
              index: 2,
              startMs: 5600,
              endMs: 15200,
              arabic: isMale
                  ? 'وَاَكْرِمْ نُزُلَهٗ وَوَسِّعْ مَدْخَلَهٗ وَاغْسِلْهُ بِالْمَآءِ وَالثَّلْجِ وَالْبَرَدِ'
                  : 'وَاَكْرِمْ نُزُلَهَا وَوَسِّعْ مَدْخَلَهَا وَاغْسِلْهَا بِالْمَآءِ وَالثَّلْجِ وَالْبَرَدِ',
              latin: isMale
                  ? 'wa akrim nuzulahū wa wassi\' madkhalahū waghsilhu bil-mā\'i wats-tsalji wal-barad.'
                  : 'wa akrim nuzulahā wa wassi\' madkhalahā waghsilhā bil-mā\'i wats-tsalji wal-barad.',
              meaning: 'muliakanlah tempat kembalinya, lapangkanlah kuburnya, dan bersihkanlah dia dengan air, salju, dan embun.',
              audioUrl: isMale ? '${_hs}jenazah_3_s2.mp3' : '${_hs}jenazah_3_p_s2.mp3',
            ),
          ],
        ),
      ),
      PrayerStepGuide(
        stepNumber: 5,
        title: 'Takbir ke-4: Doa Penutup & Salam',
        rukunLabel: 'Takbir 4 + Salam (Wajib)',
        instruction:
            'Ucapkan "Allāhu Akbar" untuk takbir keempat, baca doa singkat di bawah ini, lalu akhiri dengan Salam ke kanan dan ke kiri dalam posisi tetap berdiri.',
        recitation: RecitationItem(
          id: isMale ? 'jenazah_takbir_4_laki' : 'jenazah_takbir_4_perempuan',
          title: 'Doa Takbir ke-4 & Salam',
          subtitle: isMale ? 'Jenazah Laki-laki' : 'Jenazah Perempuan',
          category: 'sunnah',
          segments: [
            RecitationSegment(
              index: 1,
              startMs: 0,
              endMs: 6000,
              arabic: isMale
                  ? 'اَللّٰهُمَّ لَا تَحْرِمْنَآ اَجْرَهٗ وَلَا تُضِلَّنَا بَعْدَهٗ'
                  : 'اَللّٰهُمَّ لَا تَحْرِمْنَآ اَجْرَهَا وَلَا تُضِلَّنَا بَعْدَهَا',
              latin: isMale
                  ? 'Allāhumma lā tahrimnā ajrahū wa lā tudhillanā ba\'dah.'
                  : 'Allāhumma lā tahrimnā ajrahā wa lā tudhillanā ba\'dahā.',
              meaning: 'Ya Allah, janganlah Engkau halangi kami dari pahalanya dan janganlah Engkau sesatkan kami sepeninggalnya.',
              audioUrl: isMale ? '${_hs}jenazah_4.mp3' : '${_hs}jenazah_4_p.mp3',
            ),
            RecitationSegment(
              index: 2,
              startMs: 6000,
              endMs: 10200,
              arabic: 'اَلسَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ',
              latin: 'As-salāmu \'alaikum wa rahmatullāh. (Kanan, lalu Kiri)',
              meaning: 'Semoga keselamatan dan rahmat Allah tercurah atas kalian.',
              audioUrl: '${_hs}salam.mp3',
            ),
          ],
        ),
      ),
    ],
  );
}
