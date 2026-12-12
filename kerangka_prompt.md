# MASTER PROMPT — APLIKASI ANDROID FLUTTER "BELAJAR SHOLAT" (SACRED LIQUID GLASS · MAZHAB SYAFI'I)

Bangun aplikasi Android **Belajar Sholat** berbasis **Flutter (Dart, Impeller Engine 60–120fps, offline-first)** dengan standar kualitas desain kelas produksi (**Sacred Liquid Glass — Light & Dark Theme**, bernuansa Islami autentik, **bebas AI slop**), fiqih bacaan dan tata cara sholat yang terverifikasi sesuai **Mazhab Syafi'i** (*Safinatun Najah*, *Fathul Qarib*, Pedoman Kemenag RI), serta arsitektur **Voice Over mandiri dengan sinkronisasi lirik real-time (Karaoke Sync)**.

---

## 1. ARSITEKTUR TEKNIS & STACK FLUTTER

- **Framework & Rendering:** Flutter 3.44+ (Dart 3.12+), Android ARM64/x86_64 dengan **Impeller Engine** aktif untuk transisi 60–120fps tanpa shader jank.
- **State Management & Persistensi Lokal:** Arsitektur modular berbasis fitur (`lib/core/`, `lib/features/`, `lib/data/`) menggunakan state management yang bersih (`ChangeNotifier`/`Provider` atau `Riverpod`) serta penyimpanan lokal offline-first (`shared_preferences` + dataset JSON terstruktur di `assets/data/`).
- **Package Utama:**
  - `google_fonts` / bundled font lokal: **Amiri** atau **Scheherazade New** (teks Arab berharakat lengkap dan jelas) + **Plus Jakarta Sans** (UI modern humanis).
  - `adhan` (kalkulasi astronomis jadwal sholat akurat: metode **Kemenag RI / Singapura** `Fajr 20°`, `Isha 18°`, `Madhab.shafi`).
  - `geolocator` & `geocoding` (deteksi lokasi GPS Kecamatan/Kota otomatis + fallback daftar kota Indonesia offline).
  - `hijri` (konversi & pembaca tanggal Hijriyah berdampingan dengan tanggal Masehi Indonesia).
  - `just_audio` & `file_picker` (pemutar Voice Over mandiri dengan `positionStream` presisi milidetik untuk Lyric Sync + fitur import file audio rekaman pengguna).
  - `flutter_local_notifications` & `timezone` (pengingat masuk waktu sholat & menjelang batas akhir waktu sholat yang memanggil **Nama Pengguna**).
  - `flutter_tts` (opsional, untuk fitur pembacaan suara panggilan nama pengguna saat pengingat sholat).
  - `vibration` + `HapticFeedback` bawaan Flutter (getaran taktil nyata untuk fitur Tasbih/Dzikir).
  - `lucide_icons_flutter` (ikon vektor garis seragam dengan ketebalan konsisten).

---

## 2. SISTEM DESAIN: "SACRED LIQUID GLASS" (LIGHT & DARK THEME + KUSTOMISASI)

### 2.1 Aturan Mutlak Anti-AI Slop
- **DILARANG** memakai palet ungu/indigo generik (`#6366F1`, `#8B5CF6`) atau gradien neon siber.
- **DILARANG** memakai emoji (`🕌`, `✨`, `📿`, `🤲`) sebagai ikon tombol, tab, atau header. Seluruh ikon wajib vektor garis presisi (`lucide_icons_flutter`) dan `CustomPainter` ornamen Islami.
- **DILARANG** memakai kartu datar putih/abu-abu seragam tanpa kedalaman optik.

### 2.2 Formula Permukaan Liquid Glass & Nuansa Islami
- **Lapisan Latar (Ambient Canvas):** Latar belakang gradien organik dilengkapi 2–3 *ambient light orbs* bergerak sangat lambat dan pola geometri Islam klasik (**Rub el Hizb / Bintang Segi Delapan** & garis lengkung **Mihrab**) pada opasitas halus `3%–5%` menggunakan `CustomPainter`, sehingga lapisan kaca di atasnya membiaskan cahaya secara hidup (*liquid refraction*).
- **Komponen `LiquidGlassCard` & `LiquidGlassNavBar`:**
  - `ClipRRect(borderRadius: BorderRadius.circular(24))` (atau `28` untuk kartu utama dan *floating pill navigation bar*).
  - `BackdropFilter(filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma))` dengan default `sigma: 22–26` (bisa diatur slider oleh pengguna).
  - Permukaan kaca semi-transparan berlapis gradien lembut + **1px Specular Rim Border** (gradien diagonal sudut `135°`: terang berkilau di tepi kiri-atas, meredup halus di tepi kanan-bawah) + *inner top sheen* tipis + bayangan kedalaman (*soft chromatic shadow*).

### 2.3 Token Warna Tema Terang — *Alabaster Pearl & Medina Emerald*
- **Canvas Background:** `#F6F4EE` → `#EAE5D7`
- **Ambient Orbs:** Zamrud Pucat `#C9E6D8` (opacity `0.55`) & Emas Pasir `#F0DFB8` (opacity `0.50`)
- **Glass Surface Fill:** `rgba(255, 255, 255, 0.58)` → `rgba(255, 255, 255, 0.36)`
- **Specular Border Rim:** `rgba(255, 255, 255, 0.90)` (kiri-atas) → `rgba(20, 83, 60, 0.14)` (kanan-bawah)
- **Teks Utama (Ink):** `#161B18` | **Teks Sekunder:** `#505C56`
- **Aksen Utama:** `#14533C` (*Medina Emerald*) | **Aksen Emas:** `#B68D40` (*Warm Brass Gold*)

### 2.4 Token Warna Tema Gelap — *Midnight Mihrab & Liquid Jade*
- **Canvas Background:** `#070F0D` → `#0D1C18`
- **Ambient Orbs:** Giok Malam `#123C2E` (opacity `0.65`) & Amber Mihrab `#3D2C14` (opacity `0.45`)
- **Glass Surface Fill:** `rgba(18, 35, 30, 0.54)` → `rgba(12, 24, 21, 0.36)`
- **Specular Border Rim:** `rgba(255, 255, 255, 0.22)` (kiri-atas) → `rgba(212, 175, 99, 0.10)` (kanan-bawah)
- **Teks Utama (Ink):** `#F4F1EA` (*Warm Ivory*) | **Teks Sekunder:** `#9BA8A1`
- **Aksen Utama:** `#34A87E` (*Luminous Jade*) | **Aksen Emas:** `#D4AF63` (*Desert Gold*)

### 2.5 Kustomisasi Tampilan Lengkap (di Menu Pengaturan)
1. **Mode Tema:** `Terang`, `Gelap`, atau `Otomatis Matahari` (otomatis Terang saat Matahari Terbit/Syuruq hingga Maghrib, lalu otomatis Gelap pada malam hari).
2. **4 Preset Warna Aksen Islami:**
   - *Medina Emerald* (Zamrud & Emas)
   - *Kaaba Gold* (Obsidian & Emas Klasik)
   - *Aqsa Sapphire* (Biru Safir Teduh & Perak)
   - *Desert Terracotta* (Pasir Hangat & Perunggu)
3. **Slider Intensitas Liquid Glass:** Mengatur tingkat blur (`12–34`) dan tingkat transparansi kaca (`35%–75%`) secara live.
4. **Slider Tipografi Bacaan:** Ukuran font Arab (`24pt–44pt`, `height: 2.1`, arah `RTL`) dan ukuran font Latin/Arti (`13pt–20pt`).
5. **Toggle Ilustrasi Gerakan Sholat:** `Tampilkan` / `Sembunyikan` ilustrasi gerakan di panduan sholat.

---

## 3. ONBOARDING & SISTEM PEMANGGIL NAMA PENGGUNA

- Pada pembukaan aplikasi pertama kali, tampilkan layar onboarding *Liquid Glass* elegan yang mewajibkan pengguna mengisi **Nama Panggilan** (misal: *"Ahmad"*, *"Aisyah"*, *"Budi"*) sebelum masuk ke Beranda, diikuti konfigurasi izin Lokasi Wilayah & preferensi Tema awal.
- Nama pengguna wajib tersimpan secara persisten, dapat diubah kapan saja di Pengaturan, dan digunakan secara aktif pada:
  1. **Sapaan Beranda Dinamis:** *"Assalamu'alaikum, [Nama]"* + sapaan sesuai waktu (Pagi/Siang/Sore/Malam).
  2. **Kartu Peringatan Batas Akhir Waktu:** Misal *"[Nama], matahari terbenam 25 menit lagi — yuk segera tunaikan Sholat Ashar."*
  3. **Notifikasi Pengingat Sholat Terjadwal:** Judul & isi notifikasi memanggil nama pengguna saat masuk waktu sholat dan 20 menit sebelum waktu sholat berakhir (disertai opsi pengucapan suara TTS memanggil nama pengguna).

---

## 4. STRUKTUR NAVIGASI UTAMA (FLOATING LIQUID GLASS PILL BAR)

Gunakan *Floating Liquid Glass Bottom Bar* dengan 5 tab utama yang ringkas:
1. **Beranda (Jadwal & Check-in):** Sapaan nama pengguna, Pembaca Tanggal Masehi & Hijriyah, Pelacak Wilayah + Kartu Jadwal Sholat Syafi'i (lengkap Jam Masuk & Jam Terakhir/Matahari Terbit-Terbenam), Checklist Check-in 5 Waktu & Poin Istiqomah.
2. **Sholat (Menu Utama):** Belajar Baca Doa & Tata Cara **Sholat 5 Waktu Lengkap** + Sub-tab **Sholat Sunnah & Sholat Jenazah**.
3. **Surah & Doa:** Kumpulan **Surah-Surah Harian**, **Thaharah (Doa Wudhu & Mandi Wajib)**, dan **Doa Harian** dengan pemutar Voice Over + Lyric Sync.
4. **Dzikir (Tasbih Haptic):** Wirid Ba'da Sholat (Mazhab Syafi'i), Dzikir Pagi & Petang, serta Tasbih Digital *Liquid Glass Bead* dengan getaran nyata.
5. **Pengaturan:** Profil Nama Panggilan, Lokasi Wilayah, Mode Tampilan Teks (Arab/Latin/Arti), Toggle Gambar Gerakan Sholat, Kustomisasi Liquid Glass & Tema, serta **Manajer Slot Voice Over Mandiri**.

---

## 5. SPESIFIKASI LENGKAP SETIAP MODUL FITUR

### 5.1 Pelacakan Wilayah, Jadwal Sholat Mazhab Syafi'i & Batas Akhir Waktu
- Mendeteksi koordinat GPS otomatis (menampilkan Kecamatan, Kota/Kabupaten) serta menyediakan pencarian kota Indonesia secara manual jika GPS mati/emulator tidak mengirim lokasi.
- Kalkulasi waktu menggunakan standar **Mazhab Syafi'i** (Ashar saat bayangan = `1x` tinggi benda + bayangan istiwa; sudut Fajar `20°`, Isya `18°` sesuai standar Kemenag RI).
- **Tampilkan Eksplisit Jam Masuk & Jam Terakhir (Batas Akhir) beserta Penanda Matahari:**
  - **Subuh:** Mulai Fajar Shadiq → **Batas Akhir: Matahari Terbit (*Syuruq*)**.
  - **Dzuhur:** Mulai tergelincir matahari (*Zawal*) → **Batas Akhir: Masuk Waktu Ashar**.
  - **Ashar:** Mulai Ashar Syafi'i → **Batas Akhir: Matahari Terbenam (*Ghurub* / Maghrib)** *(tampilkan label edukatif waktu makruh saat matahari menguning ±20 menit sebelum terbenam)*.
  - **Maghrib:** Mulai **Matahari Terbenam** → **Batas Akhir: Hilangnya mega merah (Masuk Isya)**.
  - **Isya:** Mulai masuk Isya → **Batas Akhir: Terbit Fajar Shadiq (Masuk Subuh)** *(tampilkan penanda waktu utama hingga Tengah Malam / Nishful Lail)*.
- Tampilkan bar progres cair (*liquid timeline*) yang menunjukkan sisa waktu menuju jam terakhir sholat yang sedang berjalan.

### 5.2 Sistem Check-in Sholat 5 Waktu, Pembaca Tanggal & Poin Istiqomah
- **Header Tanggal Ganda:** Menampilkan Hari & Tanggal Masehi (contoh: *Jumat, 11 Desember 2026*) berdampingan dengan Tanggal Hijriyah otomatis (contoh: *2 Rajab 1448 H*).
- **Check-in 5 Waktu:** Pengguna dapat menandai status tiap waktu (**Subuh, Dzuhur, Ashar, Maghrib, Isya**) apakah sudah dikerjakan atau belum pada hari tersebut.
- **Sistem Poin & Konsistensi:**
  - Setiap waktu sholat yang di-check-in menambah **+20 Poin**.
  - Jika kelima waktu sholat hari itu lengkap (`5/5`), otomatis mendapat **Bonus Perfect 5 Waktu (+50 Poin)** sehingga total `150 Poin/hari`, serta menambah **Streak Hari Istiqomah**.
  - Tampilkan total poin kumulatif, ringkasan 7 hari terakhir (*heatmap/bar kaca cair*), dan status kelengkapan harian (*"3/5 Sholat Hari Ini"* → *"Alhamdulillah, 5 Waktu Lengkap!"*).

### 5.3 Menu Utama: Belajar Baca Doa & Tata Cara Sholat 5 Waktu (Mazhab Syafi'i)
Sediakan panduan interaktif langkah demi langkah untuk **Subuh (2 rakaat + Qunut Subuh)**, **Dzuhur (4 rakaat)**, **Ashar (4 rakaat)**, **Maghrib (3 rakaat)**, dan **Isya (4 rakaat)**.
Pastikan seluruh lafadz Arab berharakat lengkap, transliterasi Latin akurat, dan terjemahan Bahasa Indonesia terpercaya sesuai **Fiqih Mazhab Syafi'i** (*Safinatun Najah* / *Fathul Qarib* / Kemenag RI):
1. **Niat Sholat:** Pilihan peran (**Sendiri/Munfarid**, **Makmum**, **Imam**) untuk setiap sholat fardhu, dengan penjelasan bahwa niat wajib dihadirkan di dalam hati bersamaan Takbiratul Ihram dan sunnah melafadzkannya (*Ushalli...*) sesaat sebelum takbir.
2. **Takbiratul Ihram:** Mengangkat kedua tangan sejajar bahu/ujung jari sejajar daun telinga sambil mengucap *Allahu Akbar*.
3. **Doa Iftitah:** *Allahu akbar kabiran walhamdulillahi katsiran wa subhanallahi bukratan wa ashila, inni wajjahtu wajhiya lilladzi fatharas samawati wal ardha hanifan musliman wa ma ana minal musyrikin...* (redaksi mu'tamad Syafi'iyyah).
4. **Ta'awudz & Surah Al-Fatihah:** Wajib menyertakan **Basmalah (`بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ`) sebagai ayat ke-1 Al-Fatihah** sesuai rukun Mazhab Syafi'i, diakhiri *Aamiin*.
5. **Surah Pendek Pilihan:** Pada rakaat ke-1 dan ke-2, pengguna dapat mengganti surah pendek yang dipelajari (misal Al-Ikhlas, Al-Falaq, An-Nas, Al-Kautsar, Al-'Ashr, Al-Kafirun).
6. **Ruku' & Thuma'ninah:** Membungkuk 90° punggung rata, tangan memegang lutut, membaca *Subhana rabbiyal 'azhimi wa bihamdih* (3x).
7. **I'tidal & Thuma'ninah:** Bangkit tegak membaca *Sami'allahu liman hamidah — Rabbana lakal hamdu mil'us samawati wa mil'ul ardhi wa mil'u ma syi'ta min syai'in ba'du*.
   - **Khusus Rakaat ke-2 Sholat Subuh:** Wajib menyediakan langkah **Doa Qunut Subuh** (*Allahummahdini fiman hadait, wa 'afini fiman 'afait...*) lengkap beserta penanda sunnah *ab'adh* Mazhab Syafi'i.
8. **Sujud Pertama & Thuma'ninah:** Menempelkan 7 anggota sujud (dahi terbuka, 2 telapak tangan, 2 lutut, ujung jari 2 kaki), membaca *Subhana rabbiyal a'la wa bihamdih* (3x).
9. **Duduk di Antara Dua Sujud (*Iftirasy*):** Membaca *Rabbighfirli warhamni wajburni warfa'ni warzuqni wahdini wa 'afini wa'fu 'anni*.
10. **Sujud Kedua** & catatan sunnah *duduk istirahah* sejenak sebelum berdiri ke rakaat berikutnya.
11. **Tasyahud (Tahiyat) Awal** *(pada rakaat ke-2 Dzuhur, Ashar, Maghrib, Isya — duduk Iftirasy)*: *At-tahiyyatul mubarakatush shalawatuth thayyibatu lillah...* hingga *Allahumma shalli 'ala sayyidina Muhammad*.
12. **Tasyahud (Tahiyat) Akhir** *(duduk Tawarruk)*: Bacaan tahiyat lengkap + **Shalawat Ibrahimiyah** + doa perlindungan dari siksa kubur, siksa neraka, fitnah hidup/mati, dan fitnah Dajjal.
13. **Salam Pertama (menoleh kanan) & Salam Kedua (menoleh kiri):** *Assalamu'alaikum wa rahmatullah*.

- **Ilustrasi Gerakan Sholat (Opsional via Pengaturan):**
  - Setiap gerakan memiliki ilustrasi vektor siluet arsitektural yang bersih & proporsional (Berdiri/Niat, Takbiratul Ihram, Bersedekap di bawah dada/atas pusar, Ruku', I'tidal/Qunut, Sujud, Duduk Iftirasy, Duduk Tawarruk, Salam) dibuat dengan `CustomPainter`/SVG presisi sehingga ringan, tajam di semua DPI, dan otomatis menyesuaikan warna Tema Terang/Gelap.
  - Dikendalikan oleh saklar **`Tampilkan Gambar Gerakan Sholat`** di Pengaturan (ON = tampil di kartu panduan; OFF = sembunyikan gambar agar fokus pada teks bacaan).

### 5.4 Menu Tambahan: Belajar Sholat Sunnah & Sholat Jenazah
Sediakan panduan lengkap (penjelasan hukum, waktu pelaksanaan, jumlah rakaat, niat, tata cara langkah demi langkah, dan doa sesudahnya sesuai Mazhab Syafi'i):
1. **Sholat Tahajud:** Waktu setelah tidur di sepertiga malam, minimal 2 rakaat + Doa Tahajud shahih (*Allahumma lakal hamdu anta qayyimus samawati wal ardhi...*).
2. **Sholat Dhuha:** Mulai matahari naik sepenggalah (±15–20 menit setelah Syuruq) hingga menjelang Zawal + Doa Dhuha (*Allahumma innadh dhuha'a dhuha'uka...*).
3. **Sholat Witir:** 1 rakaat atau 3 rakaat (2+1 salam) + doa sesudah Witir (*Subhanal malikil quddus* 3x).
4. **Sholat Sunnah Rawatib:** Daftar lengkap Qabliyah & Ba'diyah (*Mu'akkad* & *Ghairu Mu'akkad* dalam Mazhab Syafi'i) beserta niatnya.
5. **Sholat Istikharah, Sholat Taubat, & Sholat Hajat:** Niat, tata cara, dan doa khas masing-masing.
6. **Sholat Jenazah (Fardhu Kifayah — 4 Takbir Tanpa Ruku' & Sujud):**
   - Pilihan tipe jenazah (**Laki-laki** vs **Perempuan**) yang otomatis menyesuaikan lafadz niat, posisi berdiri imam (sejajar kepala untuk laki-laki / sejajar pinggang untuk perempuan), serta dhamir doa (*Allāhummaghfir **lahu*** vs ***lahā***).
   - **Takbir 1:** Surah Al-Fatihah.
   - **Takbir 2:** Shalawat Nabi (Shalawat Ibrahimiyah).
   - **Takbir 3:** Doa khusus untuk jenazah.
   - **Takbir 4:** Doa *Allahumma la tahrimna ajrahu/ha wa la taftinna ba'dahu/ha waghfir lana wa lahu/ha* + Salam.

### 5.5 Modul Thaharah (Wudhu & Mandi Wajib) + Surah-Surah & Doa Harian
- **Thaharah (Mazhab Syafi'i):**
  - **Niat Wudhu** (*Nawaitul wudhu'a liraf'il hadatsil ashghari fardhan lillahi ta'ala*), urutan 6 rukun wudhu, dan **Doa Selesai Wudhu** lengkap (*Asyhadu alla ilaha illallahu wahdahu la syarika lah... Allahummaj'alni minat tawwabina waj'alni minal mutathahhirin waj'alni min 'ibadikash shalihin*).
  - **Niat & Tata Cara Mandi Wajib (Junub):** *Nawaitul ghusla liraf'il hadatsil akbari fardhan lillahi ta'ala* beserta penjelasan 2 rukun mandi wajib Mazhab Syafi'i (niat bersamaan basuhan air pertama + meratakan air ke seluruh kulit dan rambut) serta sunnah-sunnahnya.
- **Surah-Surah Harian & Juz Amma Pilihan:**
  - *Al-Fatihah, Ayat Kursi (Al-Baqarah: 255), Al-Ikhlas, Al-Falaq, An-Nas, Al-Kafirun, Al-Kautsar, Al-Ma'un, Al-'Ashr, Al-Insyirah, Ad-Dhuha, Al-Mulk (pilihan/lengkap), Al-Kahfi (10 ayat awal)*.
- **Doa-Doa Harian:**
  - Doa sebelum tidur, bangun tidur, masuk & keluar kamar mandi, masuk & keluar masjid, doa kedua orang tua, doa kebaikan dunia akhirat (Sapu Jagat), dan doa sebelum/sesudah makan.

### 5.6 Mode Tampilan Teks, Pemisahan Voice Over Mandiri & Karaoke Lyric Sync
- **Mode Tampilan Bacaan (Pengaturan Global + Tombol Cepat di Layar Bacaan):**
  1. `Arab Saja`
  2. `Latin Saja`
  3. `Arab + Latin`
  4. `Arab + Latin + Arti`
  *(Jika pengguna memilih mode tanpa Arti, tetap sediakan tombol kecil **"Lihat Arti"** yang dapat diketuk kapan saja untuk membuka terjemahan bacaan/surah tersebut secara halus).*
- **Sistem Lyric Sync (Highlight Mengikuti Suara):**
  - Setiap surah, doa, dan bacaan rukun sholat disimpan sebagai array segmen ber-timestamp:
    ```json
    {
      "id": "surah_al_fatihah",
      "voFile": "assets/audio/vo/surah/vo_surah_001_al_fatihah.m4a",
      "segments": [
        {
          "index": 1,
          "startMs": 0,
          "endMs": 4200,
          "arabic": "بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ",
          "latin": "Bismillāhir-raḥmānir-raḥīm",
          "meaning": "Dengan nama Allah Yang Maha Pengasih, Maha Penyayang."
        }
      ]
    }
    ```
  - Saat pemutar Voice Over aktif:
    - Segmen **Arab** dan **Latin** yang cocok dengan posisi milidetik audio otomatis menyala (*Liquid Emerald/Gold Highlight*), sedikit diperbesar (`AnimatedScale 1.02`), dan bergulir otomatis ke posisi tengah layar (`Scrollable.ensureVisible`).
    - Pengguna dapat mengetuk segmen ayat/kalimat mana pun untuk langsung melompat (*seek*) ke detik bacaan tersebut.
    - Dilengkapi kontrol kecepatan putar (`0.75x`, `1.0x`, `1.25x`) dan mode **Ulangi Ayat (Loop)** untuk membantu menghafal.
    - **Mode Pratinjau Tanpa File Audio:** Jika file Voice Over pembuat belum dimasukkan ke slot aset, tombol Play menjalankan **Mode Simulasi Timer Lirik** (dengan badge info *"Slot VO Siap Diisi — Tap untuk Import Suara Anda"*) sehingga efek sorotan lirik tetap dapat diuji dan pengguna bisa langsung menempelkan file rekaman suaranya lewat *File Picker*.

### 5.7 Fitur Dzikir & Tasbih Digital dengan Getaran Nyata (Haptic)
- **Daftar Dzikir Terstruktur:**
  - **Wirid Ba'da Sholat Fardhu (Mazhab Syafi'i):** Istighfar (3x), *Allahumma antas salam...* (1x), Ayat Kursi (1x), *Subhanallah* (33x), *Alhamdulillah* (33x), *Allahu Akbar* (33x), Penggenap 100 *Laa ilaaha illallaahu wahdahu laa syariika lah...* (1x), dan Doa Ringkas Setelah Sholat.
  - **Dzikir Pagi & Petang** pilihan + **Mode Tasbih Bebas**.
- **Pengalaman Sentuh & Getaran Seperti Tasbih Asli:**
  - Permukaan ketuk utama berupa **Liquid Glass Bead Orb** besar dengan animasi riak cahaya melingkar (*radial glass ripple*) dan cincin progres hitungan.
  - Setiap ketukan memicu getaran taktil presisi (`Vibration.vibrate(duration: 18, amplitude: 90)` dengan fallback `HapticFeedback.lightImpact()`).
  - Saat mencapai target hitungan (`33`, `99`, atau `100`), memicu **pola getaran ganda tegas** (`[0, 45, 70, 90]`) + efek kilau emas + opsi otomatis lanjut ke dzikir berikutnya.
  - Sediakan saklar di layar Dzikir untuk mengatur intensitas getaran (**Halus / Sedang / Kuat / Senyap**).

---

## 6. STRUKTUR FOLDER KHUSUS VOICE OVER MANDIRI (CHECKLIST REKAMAN PEMBUAT)

Pisahkan seluruh slot audio Voice Over dalam direktori mandiri `assets/audio/vo/` dengan file peta `assets/audio/vo/vo_manifest.json` agar pemilik aplikasi cukup merekam dan menaruh file `.m4a` / `.mp3` sesuai nama file berikut tanpa menyentuh kode Dart:

| Kategori | Folder | Daftar ID File Voice Over Mandiri |
|---|---|---|
| **Bacaan Sholat 5 Waktu** | `assets/audio/vo/sholat/` | `vo_niat_subuh.m4a`, `vo_niat_dzuhur.m4a`, `vo_niat_ashar.m4a`, `vo_niat_maghrib.m4a`, `vo_niat_isya.m4a`, `vo_takbiratul_ihram.m4a`, `vo_doa_iftitah.m4a`, `vo_bacaan_ruku.m4a`, `vo_bacaan_itidal.m4a`, `vo_doa_qunut_subuh.m4a`, `vo_bacaan_sujud.m4a`, `vo_duduk_dua_sujud.m4a`, `vo_tasyahud_awal.m4a`, `vo_tasyahud_akhir.m4a`, `vo_salam.m4a` |
| **Surah-Surah Harian** | `assets/audio/vo/surah/` | `vo_surah_001_al_fatihah.m4a`, `vo_surah_ayat_kursi.m4a`, `vo_surah_112_al_ikhlas.m4a`, `vo_surah_113_al_falaq.m4a`, `vo_surah_114_an_nas.m4a`, `vo_surah_109_al_kafirun.m4a`, `vo_surah_108_al_kautsar.m4a`, `vo_surah_107_al_maun.m4a`, `vo_surah_103_al_ashr.m4a`, `vo_surah_094_al_insyirah.m4a`, `vo_surah_093_ad_dhuha.m4a`, `vo_surah_067_al_mulk.m4a`, `vo_surah_018_al_kahfi_1_10.m4a` |
| **Thaharah & Doa Harian** | `assets/audio/vo/thaharah/` | `vo_niat_wudhu.m4a`, `vo_doa_selesai_wudhu.m4a`, `vo_niat_mandi_wajib.m4a`, `vo_doa_sebelum_tidur.m4a`, `vo_doa_bangun_tidur.m4a`, `vo_doa_masuk_masjid.m4a`, `vo_doa_keluar_masjid.m4a`, `vo_doa_orang_tua.m4a`, `vo_doa_sapu_jagat.m4a` |
| **Sholat Sunnah & Jenazah** | `assets/audio/vo/sunnah/` | `vo_niat_tahajud.m4a`, `vo_doa_tahajud.m4a`, `vo_niat_dhuha.m4a`, `vo_doa_dhuha.m4a`, `vo_niat_witir.m4a`, `vo_niat_rawatib.m4a`, `vo_niat_istikharah.m4a`, `vo_doa_istikharah.m4a`, `vo_niat_jenazah_laki.m4a`, `vo_niat_jenazah_perempuan.m4a`, `vo_doa_jenazah_takbir3.m4a`, `vo_doa_jenazah_takbir4.m4a` |
| **Dzikir & Wirid** | `assets/audio/vo/dzikir/` | `vo_dzikir_istighfar.m4a`, `vo_dzikir_antas_salam.m4a`, `vo_dzikir_tasbih.m4a`, `vo_dzikir_tahmid.m4a`, `vo_dzikir_takbir.m4a`, `vo_dzikir_tahlil_100.m4a` |

---

## 7. STANDAR VERIFIKASI & DEPLOYMENT ANDROID

1. **Verifikasi Konten Fiqih:** Pastikan seluruh teks Arab (harakat fathah, kasrah, dhammah, tasydid, sukun, panjang mad), transliterasi Latin, dan arti terbebas dari salah ketik dan sesuai standar **Mazhab Syafi'i**.
2. **Verifikasi Kinerja & Visual:** Jalankan `flutter analyze` tanpa error, uji pergantian **Tema Terang & Tema Gelap**, uji slider Liquid Glass, uji 4 mode tampilan teks + toggle ilustrasi gerakan, uji check-in poin & tanggal Hijriyah, uji getaran Tasbih, dan uji Lyric Sync Player.
3. **Deploy ke Emulator Android (MuMuPlayer via ADB):** Build dan pasang aplikasi langsung ke perangkat ADB MuMuPlayer (`flutter run` / `flutter build apk` + `adb install -r`), lalu verifikasi tampilan secara visual langsung di layar emulator.
