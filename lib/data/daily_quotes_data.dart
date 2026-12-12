class DailyWisdomQuote {
  final String tag;
  final String quote;
  final String reflection;
  final String source;

  const DailyWisdomQuote({
    required this.tag,
    required this.quote,
    required this.reflection,
    required this.source,
  });

  /// Memilih petikan unik yang berganti setiap hari tanpa kembar (rotasi deterministik per tanggal).
  static DailyWisdomQuote forDate(DateTime date, {int offset = 0}) {
    final epochDay = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(2026, 1, 1))
        .inDays;
    final idx = (epochDay + offset) % kDailyWisdomQuotes.length;
    return kDailyWisdomQuotes[idx < 0 ? idx + kDailyWisdomQuotes.length : idx];
  }
}

const List<DailyWisdomQuote> kDailyWisdomQuotes = [
  DailyWisdomQuote(
    tag: 'PETIKAN AYAT HARI INI',
    quote: 'Jadikanlah sabar dan sholat sebagai penolongmu. Sesungguhnya yang demikian itu sungguh berat, kecuali bagi orang-orang yang khusyuk.',
    reflection: 'Saat hari terasa berat dan buntu, bentangkan sajadahmu — Allah selalu membuka jalan dari arah yang tak terduga.',
    source: 'QS. Al-Baqarah: 45',
  ),
  DailyWisdomQuote(
    tag: 'PENGINGAT SEMANGAT',
    quote: 'Sesungguhnya beserta kesulitan ada kemudahan. Sungguh, beserta kesulitan itu ada kemudahan.',
    reflection: 'Tidak ada ujian yang melebihi kapasitas hatimu. Tarik napas, tenangkan jiwa dalam sujud, lalu melangkah lagi.',
    source: 'QS. Al-Insyirah: 5–6',
  ),
  DailyWisdomQuote(
    tag: 'PENENANG HATI',
    quote: 'Ingatlah, hanya dengan mengingat Allah hati menjadi tenteram.',
    reflection: 'Di tengah hiruk-pikuk notifikasi dan target dunia, lima waktu sholat adalah ruang pulang terbaik bagi hatimu.',
    source: 'QS. Ar-Ra\'d: 28',
  ),
  DailyWisdomQuote(
    tag: 'MUTIARA SHOLAT',
    quote: 'Dirikanlah sholat untuk mengingat-Ku.',
    reflection: 'Sholat bukan beban tambahan di jadwalmu — sholatlah yang menata ulang seluruh jadwal dan keberkahan harimu.',
    source: 'QS. Thaha: 14',
  ),
  DailyWisdomQuote(
    tag: 'CAHAYA HARIAN',
    quote: 'Sesungguhnya sholat itu mencegah dari perbuatan keji dan mungkar.',
    reflection: 'Jaga kualitas sholatmu walau masih terus belajar; perlahan sholat itulah yang akan menjaga langkah hidupmu.',
    source: 'QS. Al-\'Ankabut: 45',
  ),
  DailyWisdomQuote(
    tag: 'DOA KETEGUHAN',
    quote: 'Ya Tuhanku, jadikanlah aku dan anak cucuku orang yang tetap melaksanakan sholat.',
    reflection: 'Istiqomah bukan soal sempurna sekaligus, melainkan kemauan untuk selalu kembali berdiri menghadap Allah setiap hari.',
    source: 'QS. Ibrahim: 40',
  ),
  DailyWisdomQuote(
    tag: 'KEDEKATAN SUJUD',
    quote: 'Keadaan paling dekat antara seorang hamba dengan Tuhannya adalah ketika ia sedang bersujud, maka perbanyaklah doa.',
    reflection: 'Bisikkan semua lelah dan harapanmu ke lantai sujud; langit selalu mendengar doa yang lirih dan jujur.',
    source: 'HR. Muslim',
  ),
  DailyWisdomQuote(
    tag: 'HARAPAN BARU',
    quote: 'Tuhanmu tidak meninggalkan engkau dan tidak pula membencimu.',
    reflection: 'Meski pernah lalai di masa lalu, pintu kasih sayang Allah tetap terbuka lebar hari ini. Mulailah kembali dengan tenang.',
    source: 'QS. Ad-Dhuha: 3',
  ),
  DailyWisdomQuote(
    tag: 'KEKUATAN JIWA',
    quote: 'Allah tidak membebani seseorang melainkan sesuai dengan kesanggupannya.',
    reflection: 'Jika hari ini ujianmu datang bertubi-tubi, itu tanda Allah tahu bahumu cukup kuat melaluinya bersama doa.',
    source: 'QS. Al-Baqarah: 286',
  ),
  DailyWisdomQuote(
    tag: 'PENGINGAT WAKTU',
    quote: 'Sungguh, sholat itu adalah kewajiban yang ditentukan waktunya atas orang-orang yang beriman.',
    reflection: 'Menunaikan sholat di awal waktu melatih kita memprioritaskan Pencipta di atas segala kesibukan fana.',
    source: 'QS. An-Nisa\': 103',
  ),
  DailyWisdomQuote(
    tag: 'AMALAN TERCINTA',
    quote: 'Amalan yang paling dicintai Allah adalah sholat tepat pada waktunya.',
    reflection: 'Bukan seberapa besar langkahmu sekaligus, tapi ketepatanmu menyambut panggilan-Nya lima kali sehari.',
    source: 'HR. Bukhari & Muslim',
  ),
  DailyWisdomQuote(
    tag: 'PELITA MALAM',
    quote: 'Pada sebagian malam lakukanlah sholat tahajud sebagai ibadah tambahan bagimu, mudah-mudahan Tuhanmu mengangkatmu ke tempat yang terpuji.',
    reflection: 'Dua rakaat tenang di sepertiga malam mampu meruntuhkan kecemasan yang tidak selesai dipikirkan seharian.',
    source: 'QS. Al-Isra\': 79',
  ),
  DailyWisdomQuote(
    tag: 'JANJI SYUKUR',
    quote: 'Sesungguhnya jika kamu bersyukur, niscaya Aku akan menambah nikmat kepadamu.',
    reflection: 'Masih diberi napas dan kesempatan belajar sholat hari ini saja sudah menjadi nikmat terbesar yang patut disyukuri.',
    source: 'QS. Ibrahim: 7',
  ),
  DailyWisdomQuote(
    tag: 'KELEMBUTAN HATI',
    quote: 'Dan apabila hamba-hamba-Ku bertanya kepadamu tentang Aku, maka sesungguhnya Aku dekat. Aku kabulkan permohonan orang yang berdoa apabila ia berdoa kepada-Ku.',
    reflection: 'Tak pernah ada jarak antara doamu dan rahmat Allah. Berdoalah dengan penuh keyakinan setelah setiap salam.',
    source: 'QS. Al-Baqarah: 186',
  ),
  DailyWisdomQuote(
    tag: 'SEMANGAT BELAJAR',
    quote: 'Barang siapa menempuh jalan untuk mencari ilmu, maka Allah akan mudahkan baginya jalan menuju surga.',
    reflection: 'Setiap huruf Arab dan rukun sholat yang kamu pelajari hari ini tercatat sebagai langkah mulia di sisi-Nya.',
    source: 'HR. Muslim',
  ),
  DailyWisdomQuote(
    tag: 'PENGHAPUS KHILAF',
    quote: 'Perumpamaan sholat lima waktu seperti sungai mengalir di depan pintu rumah seseorang, ia mandi di dalamnya lima kali sehari.',
    reflection: 'Setiap kali wudhu dan sholat ditegakkan dengan tulus, dosa-dosa kecil luruh dan hati kembali bersih.',
    source: 'HR. Bukhari & Muslim',
  ),
  DailyWisdomQuote(
    tag: 'KETENANGAN TAWAKAL',
    quote: 'Barang siapa bertawakal kepada Allah, niscaya Allah akan mencukupkan keperluannya.',
    reflection: 'Usaha terbaikmu tetap wajib berjalan, lalu serahkan hasil akhirnya kepada Allah agar batinmu merdeka dari cemas.',
    source: 'QS. Ath-Thalaq: 3',
  ),
  DailyWisdomQuote(
    tag: 'ISTIQOMAH KECIL',
    quote: 'Amalan yang paling dicintai Allah adalah yang terus-menerus dilakukan walaupun sedikit.',
    reflection: 'Lebih baik menjaga lima waktu dan dzikir ringan secara konsisten daripada semangat sesaat lalu berhenti.',
    source: 'HR. Bukhari & Muslim',
  ),
  DailyWisdomQuote(
    tag: 'CAHAYA SUBUH',
    quote: 'Dua rakaat fajar (Qabliyah Subuh) lebih baik daripada dunia dan segala isinya.',
    reflection: 'Mengalahkan kantuk di waktu Subuh adalah kemenangan pertama yang membawa keberkahan sepanjang hari.',
    source: 'HR. Muslim',
  ),
  DailyWisdomQuote(
    tag: 'RAHMAT TAK TERBATAS',
    quote: 'Janganlah kamu berputus asa dari rahmat Allah. Sesungguhnya Allah mengampuni dosa-dosa semuanya.',
    reflection: 'Sejauh apa pun pernah melangkah, satu kali kembali bersujud dengan tulus sudah cukup membuka lembaran baru.',
    source: 'QS. Az-Zumar: 53',
  ),
  DailyWisdomQuote(
    tag: 'KEUTAMAAN DZIKIR',
    quote: 'Dua kalimat yang ringan di lisan, berat di timbangan, dan dicintai Ar-Rahman: Subhanallahi wa bihamdihi, Subhanallahil-\'azhim.',
    reflection: 'Isi sela-sela waktu menunggu atau perjalananmu dengan tasbih — ringan diucap, agung nilainya di akhirat.',
    source: 'HR. Bukhari & Muslim',
  ),
  DailyWisdomQuote(
    tag: 'BERKAH WAKTU',
    quote: 'Demi masa. Sungguh manusia berada dalam kerugian, kecuali orang-orang yang beriman dan mengerjakan kebajikan serta saling menasihati dalam kebenaran dan kesabaran.',
    reflection: 'Waktu tidak pernah mundur; gunakan hari ini untuk amal yang akan membuatmu tersenyum saat melihat catatan amalmu.',
    source: 'QS. Al-\'Ashr: 1–3',
  ),
  DailyWisdomQuote(
    tag: 'PERLINDUNGAN ALLAH',
    quote: 'Cukuplah Allah menjadi Penolong kami dan Allah adalah sebaik-baik Pelindung.',
    reflection: 'Saat merasa sendirian menghadapi tantangan, ingatlah engkau selalu berada dalam penjagaan Dzat Yang Mahakuasa.',
    source: 'QS. Ali \'Imran: 173',
  ),
  DailyWisdomQuote(
    tag: 'KEBERUNTUNGAN MUKMIN',
    quote: 'Sungguh beruntung orang-orang yang beriman, yaitu orang yang khusyuk dalam sholatnya.',
    reflection: 'Mulailah melatih khusyuk dengan memperlambat bacaan dan memahami arti setiap kalimat yang terucap.',
    source: 'QS. Al-Mu\'minun: 1–2',
  ),
  DailyWisdomQuote(
    tag: 'JALAN KELUAR',
    quote: 'Barang siapa bertakwa kepada Allah, niscaya Dia akan membukakan jalan keluar baginya dan memberinya rezeki dari arah yang tiada disangka-sangka.',
    reflection: 'Perbaiki hubunganmu dengan Allah melalui sholat, maka Allah akan memperbaiki urusanmu dengan manusia dan rezeki.',
    source: 'QS. Ath-Thalaq: 2–3',
  ),
  DailyWisdomQuote(
    tag: 'KEBAIKAN BERBALAS',
    quote: 'Tidak ada balasan untuk kebaikan selain kebaikan pula.',
    reflection: 'Setiap kesabaran, senyuman, dan sujud tulus yang kau tanam hari ini pasti tumbuh menjadi kebaikan untukmu kelak.',
    source: 'QS. Ar-Rahman: 60',
  ),
  DailyWisdomQuote(
    tag: 'DOA KELAPANGAN',
    quote: 'Ya Tuhanku, lapangkanlah dadaku, dan mudahkanlah untukku urusanku.',
    reflection: 'Sebelum memulai pekerjaan berat hari ini, awali dengan doa Nabi Musa ini agar langkahmu ringan dan terarah.',
    source: 'QS. Thaha: 25–26',
  ),
  DailyWisdomQuote(
    tag: 'SAHABAT SHOLAT',
    quote: 'Sholat adalah cahaya, sedekah adalah bukti nyata, dan kesabaran adalah sinar yang menerangi.',
    reflection: 'Bila langkah hidup terasa gelap dan ragu, nyalakan kembali cahayanya dari sholat yang terjaga.',
    source: 'HR. Muslim',
  ),
  DailyWisdomQuote(
    tag: 'KASIH ORANG TUA',
    quote: 'Ya Tuhanku, sayangilah kedua orang tuaku sebagaimana mereka berdua telah mendidik aku di waktu kecil.',
    reflection: 'Jangan pernah lupa menyelipkan nama kedua orang tuamu di setiap doa selesai sholat hari ini.',
    source: 'QS. Al-Isra\': 24',
  ),
  DailyWisdomQuote(
    tag: 'MENJAGA SHOLAT ASHAR',
    quote: 'Peliharalah semua sholat dan sholat wustha (Ashar). Dan laksanakanlah sholat karena Allah dengan khusyuk.',
    reflection: 'Di sore hari saat badan mulai lelah bekerja, menjaga Sholat Ashar sebelum matahari menguning adalah bukti keteguhan iman.',
    source: 'QS. Al-Baqarah: 238',
  ),
  DailyWisdomQuote(
    tag: 'INGAT ALLAH',
    quote: 'Maka ingatlah kepada-Ku, Aku pun akan ingat kepadamu. Bersyukurlah kepada-Ku dan janganlah kamu ingkar.',
    reflection: 'Betapa mulianya seorang hamba yang namanya disebut oleh Allah di langit karena ia mengingat-Nya di bumi.',
    source: 'QS. Al-Baqarah: 152',
  ),
  DailyWisdomQuote(
    tag: 'NIAT YANG TULUS',
    quote: 'Sesungguhnya setiap amal tergantung pada niatnya, dan setiap orang akan mendapatkan sesuai dengan apa yang ia niatkan.',
    reflection: 'Luruskan niatmu sebelum takbiratul ihram: bukan sekadar menggugurkan kewajiban, melainkan rindu berjumpa Allah.',
    source: 'HR. Bukhari & Muslim',
  ),
  DailyWisdomQuote(
    tag: 'KEKUATAN ISTIGHFAR',
    quote: 'Mohonlah ampun kepada Tuhanmu, sesungguhnya Dia Maha Pengampun; niscaya Dia akan menurunkan hujan rahmat dan melimpahkan harta serta keturunan.',
    reflection: 'Istighfar bukan hanya penghapus salah, melainkan pembuka pintu ketenangan dan keberkahan rezeki.',
    source: 'QS. Nuh: 10–12',
  ),
  DailyWisdomQuote(
    tag: 'TEMAN SEJATI',
    quote: 'Janganlah engkau bersedih, sesungguhnya Allah bersama kita.',
    reflection: 'Kalimat yang menguatkan hati di gua Tsur ini tetap berlaku untukmu hari ini: Allah tidak pernah meninggalkanmu.',
    source: 'QS. At-Taubah: 40',
  ),
  DailyWisdomQuote(
    tag: 'PEMBUKA HIKMAH',
    quote: 'Katakanlah: Ya Tuhanku, tambahkanlah ilmu kepadaku.',
    reflection: 'Tidak ada kata terlambat untuk memperbagus bacaan dan tata cara sholat — Allah mencintai hamba yang terus belajar.',
    source: 'QS. Thaha: 114',
  ),
  DailyWisdomQuote(
    tag: 'KEMANISAN IMAN',
    quote: 'Dan dijadikan penyejuk mataku berada di dalam sholat.',
    reflection: 'Semoga setiap kali adzan berkumandang, hati kita berbisik lega: saatnya istirahat sejenak bersama Allah.',
    source: 'HR. An-Nasa\'i',
  ),
  DailyWisdomQuote(
    tag: 'DOA KETETAPAN HATI',
    quote: 'Ya Tuhan kami, janganlah Engkau condongkan hati kami kepada kesesatan setelah Engkau beri petunjuk kepada kami.',
    reflection: 'Hati manusia mudah berbolak-balik; mintalah keteguhan iman di setiap penghujung sholatmu.',
    source: 'QS. Ali \'Imran: 8',
  ),
  DailyWisdomQuote(
    tag: 'CAHAYA WUDHU',
    quote: 'Sesungguhnya umatku akan dipanggil pada hari kiamat dalam keadaan wajah, tangan, dan kakinya bercahaya karena bekas wudhu.',
    reflection: 'Sempurnakan setiap basuhan wudhumu dengan tenang — setiap tetesnya membawa kesucian lahir dan batin.',
    source: 'HR. Bukhari & Muslim',
  ),
  DailyWisdomQuote(
    tag: 'KESABARAN INDAH',
    quote: 'Sesungguhnya hanya orang-orang yang bersabarlah yang dicukupkan pahala mereka tanpa batas.',
    reflection: 'Tetap lembut, tetap jujur, dan tetap menjaga sholat di saat keadaan sulit — di sanalah letak pahala tanpa batas.',
    source: 'QS. Az-Zumar: 10',
  ),
  DailyWisdomQuote(
    tag: 'DOA SAPU JAGAT',
    quote: 'Ya Tuhan kami, berilah kami kebaikan di dunia dan kebaikan di akhirat, dan lindungilah kami dari azab neraka.',
    reflection: 'Ringkas namun mencakup seluruh kebahagiaan hidup — jadikan doa ini penutup indah hari-harimu.',
    source: 'QS. Al-Baqarah: 201',
  ),
];
