<div align="center">
  <img src="docs/screenshots/sajda_icon.png" alt="Sajda App Icon" width="116" />

  <h1>Sajda — Tuntunan Sholat, Al-Qur'an 30 Juz &amp; Tasbih 3D</h1>

  <p>
    <strong>Aplikasi Belajar Sholat Lengkap Mazhab Syafi'i, Al-Qur'an 30 Juz Offline, Kalender Hijriah Indonesia, &amp; Tasbih 3D Interaktif</strong><br/>
    Dibangun dengan <b>Flutter</b> dan antarmuka <b>iOS 26 Liquid Glass</b> + <b>13 Tema Ilustrasi Islami 2K HHD</b> + <b>100% Audio Suara Manusia Asli (Nol AI TTS)</b>.
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-3.44+-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-3.12+-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Platform-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
    <img src="https://img.shields.io/badge/Fiqh-Mazhab%20Syafi'i-C9A24B?style=for-the-badge" alt="Mazhab Syafi'i" />
    <img src="https://img.shields.io/badge/Offline-30%20Juz%20%26%20Audio-10B981?style=for-the-badge" alt="Offline First" />
    <img src="https://img.shields.io/badge/License-MIT-64748B?style=for-the-badge" alt="MIT License" />
  </p>

  <p>
    <a href="https://github.com/wahyuda110/Sajda/releases/latest">
      <img src="https://img.shields.io/badge/Download%20APK-v1.0.0%20Release-2563EB?style=for-the-badge&logo=android&logoColor=white" alt="Download Release APK" />
    </a>
  </p>
</div>

---

## Preview Tangkapan Layar (Live Android)

Seluruh tangkapan layar berikut diambil langsung dari build **Release APK** yang berjalan mulus di Android:

<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/01_splash.png" alt="Animated Launch Splash" width="210" /><br/>
      <sub><b>1. Launch Splash Animasi</b><br/>Langsung masuk animasi Rub el-Hizb &amp; medali Siluet Masjid HD</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/02_beranda.png" alt="Beranda Jadwal Sholat" width="210" /><br/>
      <sub><b>2. Beranda &amp; Jadwal Syafi'i</b><br/>Hitung mundur waktu sholat, Terbit/Terbenam/1/3 Malam &amp; kutipan harian</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/03_sholat_menu.png" alt="Menu Tuntunan Sholat" width="210" /><br/>
      <sub><b>3. Menu Tuntunan Sholat</b><br/>Sholat 5 Waktu (ikon langit 3D) + Sholat Sunnah &amp; Jenazah</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/04_sholat_karaoke.png" alt="Karaoke Sync Bacaan Sholat" width="210" /><br/>
      <sub><b>4. Karaoke Lirik Per Kata</b><br/>Sorotan Arab RTL &amp; Latin LTR real-time mengikuti suara + auto-scroll</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/05_quran.png" alt="Al-Qur'an 30 Juz Offline" width="210" /><br/>
      <sub><b>5. Al-Qur'an 30 Juz Offline</b><br/>114 Surah, 6.236 Ayat, tanda batas bacaan (simpan/undo) &amp; Doa</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/06_kalender.png" alt="Kalender Hijriah Live" width="210" /><br/>
      <sub><b>6. Kalender Hijriah Live</b><br/>Kalender Islam berbahasa Indonesia tersinkron API &amp; Hari Besar</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/07_dzikir_3d.png" alt="Tasbih 3D Interaktif" width="210" /><br/>
      <sub><b>7. Dzikir &amp; Tasbih 3D HD</b><br/>Tali 3D bisa digeser/ketuk + haptic &amp; 6 pilihan bola biji 3D</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/08_setelan.png" alt="Setelan Offline & Tema" width="210" /><br/>
      <sub><b>8. Setelan, Offline &amp; Tema</b><br/>Unduh 30 Juz offline, 6 Adzan, 13 Tema 2K HHD &amp; kontrol kaca</sub>
    </td>
  </tr>
</table>

---

## Mengapa Sajda?

**Sajda** dirancang dari nol sebagai aplikasi ibadah harian yang **tenang, akurat secara fiqih (Mazhab Syafi'i), bebas suara robot AI, dan tampil rapi tanpa gaya generik**. Setiap komponen dibangun untuk pengalaman offline-first yang ringan, responsif di 60 FPS, dan langsung bisa dipakai bahkan tanpa koneksi internet.

---

## Fitur Lengkap & Penjelasan Mendalam

### 1. Beranda Pintar & Jadwal Sholat Mazhab Syafi'i
- **Pelacakan Wilayah Akurat:** Deteksi lokasi otomatis via GPS (`geolocator` + `geocoding`) atau pilih manual dari daftar kota di Indonesia.
- **Perhitungan Fiqih Syafi'i (`adhan`):** Menghitung waktu **Subuh, Syuruq (Terbit), Dzuhur, Ashar (bayangan 1× benda sesuai Mazhab Syafi'i), Maghrib (Terbenam), Isya, serta Sepertiga Malam Terakhir**.
- **Hitung Mundur Cerdas (Lintas Tengah Malam):** Menampilkan sisa waktu sholat aktif dan estimasi hitung mundur positif menuju waktu sholat berikutnya—termasuk transisi Isya → Subuh tanpa angka negatif.
- **Check-in Sholat 5 Waktu & Sistem Poin:** Catat status sholat harian per waktu dengan pembacaan tanggal Masehi + Hijriah dan akumulasi poin ibadah.
- **Kutipan Ayat & Kata Mutiara Harian Anti-Duplikat:** Berganti otomatis setiap hari dari katalog hikmah & ayat pilihan tanpa pengulangan berurutan.

### 2. Tuntunan Sholat Lengkap (Wajib 5 Waktu, Sunnah & Jenazah)
- **Navigasi Swipe (`PageView`) Halus:** Geser kiri/kanan antar rukun dan langkah sholat tanpa gangguan visual berlebih; kontrol tampilan Arab/Latin dipusatkan di Setelan sehingga layar bacaan fokus pada tombol **Putar Suara** dan **Lihat Arti**.
- **Pemilih Posisi Sholat (`Sendiri / Makmum / Imam`):** Otomatis menyesuaikan teks Arab, transliterasi Latin standar Kemenag RI, terjemahan, **dan audio voice over** (tersedia untuk Sholat 5 Waktu, Tahajud, Witir, dan Sholat Jenazah).
- **Detail Rukun Mazhab Syafi'i:**
  - Basmalah sebagai ayat ke-1 Surah Al-Fatihah.
  - **Doa Qunut Subuh** pada I'tidal rakaat ke-2 Sholat Subuh.
  - Pemilih **37 Surah Pendek (Juz 'Amma)** langsung di dalam langkah bacaan surah.
  - **Tasyahud Awal** (duduk Iftirasy hingga shalawat Nabi) dan **Tasyahud Akhir** (duduk Tawarruk lengkap dengan Shalawat Ibrahimiyah & doa perlindungan 4 perkara sebelum salam).
- **Menu Sholat Tambahan:** **Sholat Tahajud, Dhuha, Witir (2+1), Rawatib, Istikharah, Taubat, Hajat**, serta **Sholat Jenazah** (pilihan jenazah Laki-laki & Perempuan lengkap 4 takbir).

### 3. Audio 100% Suara Manusia Asli + Karaoke Lirik Per Kata Real-Time
- **Nol AI TTS / Robot:**
  - **Voice Over Manusia Asli (Offline di APK):** Niat Sendiri/Makmum/Imam, Takbiratul Ihram, Doa Iftitah, Ruku', **I'tidal & Thuma'ninah**, Sujud, Duduk di Antara Dua Sujud, **Tasyahud Awal (5 segmen)**, Salam, serta rangkaian doa Sholat Sunnah & Jenazah.
  - **Qari / Syaikh Studio Asli:** Al-Fatihah & 114 Surah Al-Qur'an (mendukung ganti Qari dinamis), Doa Qunut Subuh, Tasyahud Akhir, Shalawat Ibrahimiyah, dan Doa Sebelum Salam.
- **Pemutar Sekuensial Presisi + Sorotan Kata Demi Kata:**
  - Memutar audio satu per satu segmen dan menunggu `ProcessingState.completed` secara eksak agar sorotan tidak pernah melompat lebih cepat dari suara.
  - Menggunakan `AudioPlayer.positionStream` untuk menyorot **kata demi kata** baik pada teks **Arab (RTL)** maupun **Latin (LTR)**, dilengkapi garis progres tipis di kartu aktif serta **auto-scroll** halus yang mengikuti bacaan.

### 4. Al-Qur'an 30 Juz Offline, Thaharah & Doa Harian
- **Al-Qur'an Lengkap 30 Juz Offline:** 114 Surah / 6.236 Ayat lengkap dengan teks Arab Utsmani, transliterasi Latin bersih (`cleanWaqfLatin`), dan terjemahan Bahasa Indonesia tersimpan lokal di `assets/data/quran_complete_id.json`.
- **Tanda Batas Bacaan (Simpan & Undo):** Ketuk tombol tanda batas pada ayat untuk menyimpan progres terakhir dibaca; ketuk kembali pada ayat yang sama untuk membatalkan (*undo*).
- **Pilihan Qari Dinamis:** Ganti Qari favorit dari Setelan dan audio di Al-Qur'an maupun Al-Fatihah/Surah Pendek sholat otomatis mengikuti Qari terpilih.
- **Thaharah & Doa Harian:** Niat & doa selesai Wudhu, niat Mandi Wajib, serta kumpulan Doa Harian Hisnul Muslim (`assets/data/hisnul_muslim_duas_id.json`).

### 5. Kalender Islam Indonesia Live
- Menampilkan kalender Masehi dan Hijriah berbahasa Indonesia yang tersinkron langsung dengan API kalender Hijriah live, lengkap dengan penanda hari besar Islam, puasa sunnah Ayyamul Bidh, dan tombol lompat cepat ke **Hari Ini**.

### 6. Dzikir & Tasbih 3D HD Interaktif
- **Tali Tasbih 3D Perspektif:** 7 biji tasbih HD melengkung dengan efek kedalaman yang dapat **diketuk** atau **digeser ke bawah** layaknya tasbih asli, disertai umpan balik **getaran haptic** dan target hitungan (33×, 100×, dst.).
- **6 Pilihan Material Bola Tasbih 3D:** Ganti tampilan biji tasbih kapan saja antara **Zamrud, Kayu Kokka, Mutiara, Safir, Onyx, dan Ambar** (tersimpan otomatis di preferensi).

### 7. Pengingat Adzan & 6 Pilihan Suara Muadzin
- **6 Pilihan Adzan Asli dengan Preview Langsung:** Adzan Makkah, Madinah, Mishary Rashid Alafasy, Al-Aqsa, Mesir, dan Turki — tersedia baik di `assets/audio/adzan/` (preview instan) maupun `android/app/src/main/res/raw/` (notifikasi lokal Android).
- **Notifikasi Jadwal Sholat dengan Tombol Hentikan:** Dilengkapi tombol aksi **"Matikan Adzan Saat Ini"** agar pengguna dapat membungkam suara adzan langsung dari notifikasi.

### 8. Desain iOS 26 Liquid Glass, 13 Tema 2K HHD & Paket Offline Penuh
- **Authentic Liquid Glass UI:** Panel kaca frosted dengan dual-catchlight diagonal, kapsul navigasi mengambang (*Floating Capsule Dock*), ikon 3D studio beresolusi tinggi, dan `SacredScrollBehavior` tanpa efek overscroll stretch agar kaca tetap stabil saat di-scroll.
- **13 Tema Ilustrasi Islami 2K HHD (`1440×2560`):** Diperhalus dan dipertajam ke resolusi 2K (Ka'bah Siang, Fajar, Senja, Masjid Malam Hilal, Kafilah Senja, Lembah Kabut Malam, Masjid Purnama, Mandala Kaligrafi, Lentera Tahajud, Bintang Subuh, Mihrab Biru Purnama, Masjid Maghrib Hilal, Menara Fajar Sabit) dengan palet warna ikon otomatis selaras tema + **Mode Gelap & Terang**.
- **Pengunduh Paket Offline Penuh:** Unduh seluruh 6.236 audio ayat Qari 30 Juz, 91 audio doa Hisnul Muslim, dan data kalender 1 tahun ke penyimpanan lokal agar aplikasi berjalan 100% offline.

---

## Arsitektur & Struktur Proyek

```text
.
├── android/                           # Konfigurasi Android, Adaptive Icon Siluet Masjid, Adzan raw audio, Transparent Splash v31
├── assets/
│   ├── audio/
│   │   ├── adzan/                     # 6 suara Adzan Muadzin asli (Makkah, Madinah, Mishary, Al-Aqsa, Mesir, Turki)
│   │   └── human/                     # 80+ klip audio manusia asli (Voice Over sholat/niat/sunnah/jenazah + Qari studio)
│   ├── data/
│   │   ├── quran_complete_id.json     # Dataset Al-Qur'an 30 Juz lengkap (114 surah, 6.236 ayat, Arab + Latin + Terjemahan ID)
│   │   └── hisnul_muslim_duas_id.json # Kumpulan doa harian & dzikir Hisnul Muslim berbahasa Indonesia
│   └── images/
│       ├── brand/                     # Emblem Siluet Masjid HD (512x512) untuk splash medallion
│       ├── icons3d/                   # 18 ikon 3D studio transparan (navigasi, waktu sholat, utilitas)
│       ├── tasbih3d/                  # 6 tekstur bola tasbih 3D photorealistic (Zamrud..Ambar)
│       └── themes/                    # 13 latar ilustrasi Islami 2K HHD (1440x2560, JPEG 4:4:4 Q94)
├── docs/screenshots/                  # 8 tangkapan layar live Android + ikon untuk dokumentasi
├── lib/
│   ├── main.dart                      # Entry point, instant animated splash, SacredScrollBehavior & 5-tab shell
│   ├── core/
│   │   ├── services/                  # PrayerTimeService, QuranOfflineRepository, OfflineResourceService, Adzan/Haptic, Calendar API
│   │   ├── theme/                     # AppSettingsController (SharedPreferences) & SacredGlassTheme (13 palet dinamis)
│   │   ├── utils/                     # Konversi tanggal Hijriah & Latin normalizer (cleanWaqfLatin)
│   │   └── widgets/                   # LiquidGlassCard/Nav/Button, IslamicScenicBackdrop, SacredIcons, VoLyricPlayerCard
│   ├── data/                          # Data terstruktur Sholat 5 Waktu, Sunnah/Jenazah, Thaharah, Dzikir & Kutipan Harian
│   └── features/
│       ├── splash/                    # SajdaLaunchSplash (60 FPS animasi Rub el-Hizb + pemanasan aset)
│       ├── onboarding/                # Pengenalan awal & pengaturan nama panggilan
│       ├── home/                      # Beranda (Jadwal Syafi'i, countdown, check-in poin, kutipan harian)
│       ├── sholat/                    # Daftar & detail Sholat Wajib/Sunnah/Jenazah dengan swipe & pemilih posisi
│       ├── surah/                     # Al-Qur'an 30 Juz, Juz 'Amma, Tanda Batas, Thaharah & Doa Harian
│       ├── calendar/                  # Kalender Hijriah Indonesia Live
│       ├── dzikir/                    # Tasbih 3D HD interaktif dengan 6 pilihan material bola
│       └── settings/                  # Setelan terpadu (Profil, Unduh Offline, Adzan, Bacaan/Qari, 13 Tema & Kaca)
└── test/
    └── widget_test.dart               # 10 unit & widget test menyeluruh (jadwal, Al-Qur'an, aset audio, tema, splash, tasbih)
```

---

## Tech Stack & Dependensi Utama

| Komponen | Paket / Teknologi | Fungsi |
| :--- | :--- | :--- |
| Framework & Bahasa | **Flutter 3.44+ / Dart 3.12+** | UI 60 FPS Impeller (Vulkan/OpenGLES) |
| Perhitungan Jadwal Sholat | `adhan ^2.0.0+1` | Perhitungan waktu sholat akurat Mazhab Syafi'i |
| Lokasi & Wilayah | `geolocator ^14.2.0`, `geocoding ^5.1.0` | Deteksi koordinat GPS & nama kota/provinsi |
| Pemutar Audio | `just_audio ^0.10.6` | Pemutar audio manusia & Qari dengan `positionStream` karaoke |
| Notifikasi & Adzan | `flutter_local_notifications ^19.5.0`, `timezone ^0.10.1` | Penjadwalan pengingat Adzan lokal + tombol matikan |
| Penyimpanan & Offline | `shared_preferences ^2.5.6`, `path_provider ^2.1.5`, `http ^1.7.0` | Persistensi preferensi, check-in, bookmark & cache audio offline |
| Tipografi | `google_fonts ^8.2.1` | Font Arab & Latin modern yang tajam dan nyaman dibaca |

---

## Panduan Menjalankan, Menguji & Build APK

### Prasyarat
- Flutter SDK `>= 3.44.0` (Dart `>= 3.12.2`)
- Android SDK & JDK 17

### Menjalankan Secara Lokal
```bash
# 1. Clone repositori
git clone https://github.com/wahyuda110/Sajda.git
cd Sajda

# 2. Unduh dependensi Flutter
flutter pub get

# 3. Jalankan analisis statis & seluruh unit/widget test (10/10)
flutter analyze
flutter test

# 4. Jalankan di perangkat/emulator Android
flutter run
```

### Build Release APK
```bash
flutter build apk --release
# Output APK: build/app/outputs/flutter-apk/app-release.apk
```

---

## Lisensi

Proyek ini dirilis di bawah lisensi **MIT** — lihat berkas [LICENSE](LICENSE) untuk detail lengkapnya.
