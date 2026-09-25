# HabitKu Mobile App 🌿
> *"Kebiasaan kecil, perubahan besar"*

[![Flutter](https://img.shields.io/badge/Flutter-3.19+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![State Management](https://img.shields.io/badge/Riverpod-2.5+-blue?style=for-the-badge&logo=flutter)](https://riverpod.dev)
[![Database](https://img.shields.io/badge/Database-Isar%20NoSQL-green?style=for-the-badge)](https://isar.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2F%20Feature--First-orange?style=for-the-badge)](#-struktur-direktori-clean-architecture)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](./LICENSE)

---

### 📦 Unduh Aplikasi (Android Demo)
Ingin mencoba langsung aplikasinya di perangkat Android Anda?  
👉 **[Download HabitKu-Release.apk (v1.0.0)](https://github.com/EvanzaK/habitku/releases/latest)**

---

Aplikasi pelacak kebiasaan harian (*daily habit tracker*) berbasis **Flutter** dengan pendekatan **Organic Serenity & Mindful Wellness**, dirancang 100% **Offline-First** tanpa login wajib, dan mengadopsi estetika menenangkan anti-AI-slop sesuai pedoman desain terkunci.


## 📱 5 Layar Utama Sesuai Prototipe & Desain

1. **Beranda (Dashboard Utama)**
   - Header Bar: Logo Daun HabitKu, Lonceng Notifikasi lokal, dan Foto Profil pengguna.
   - Sapaan Ramah Kontekstual & Widget Cuaca Semi-Transparan (*"Semarang, 28°C • Cerah berawan"*).
   - Kalender Mingguan Horizontal (7-Day Strip) dengan kapsul hijau tua untuk hari aktif terpilih.
   - Kartu Hero *"Energi Kamu Hari Ini"* dengan **CustomPaint Donut Gauge 92x92dp (68%)**, teks bebas tabrakan, status streak 3 hari, dan footer kutipan mutiara.
   - Daftar Ritual Kebiasaan Harian dengan tombol centang 1-tap interaktif, counter numerik, dan timer.

2. **Statistik (Analitik Konsistensi)**
   - Ringkasan Performa: 84% Tingkat Penyelesaian, 14 Hari Streak Terpanjang, 142 Total Ritual Selesai.
   - Matriks Heatmap Konsistensi 35 Hari berbasis intensitas hijau emerald.
   - Distribusi Kategori Kebiasaan (Spiritual, Hidrasi, Gerak Aktif, Literasi, Relaksasi).
   - Rak Lencana Pencapaian (*Langkah Pertama*, *Pendekar Konsisten*, *Pemberontak Bad Habit*).

3. **Kebiasaan (Kelola Kebiasaan & Multi-Tipe)**
   - Filter Kategori Horizontal (*Semua, Spiritual, Fisik, Literasi, Hidrasi*).
   - Kartu Kebiasaan dengan palet trio pastel, jenis multi-tipe (Checklist, Numerik, Timer, Break Bad Habit).
   - Modal Form Tambah Kebiasaan Baru dengan seleksi tipe, kategori, dan target.

4. **Catatan (Refleksi & Jurnal Harian)**
   - Kartu Hero *"Refleksi Hari Ini"* dengan gradien zamrud mendalam dan pertanyaan pemantik kesadaran.
   - Editor Jurnal Modal untuk menulis refleksi harian, insight buku, maupun evaluasi malam.
   - Riwayat Catatan Terpaut Kebiasaan dengan tag warna pastel dan format waktu lokal.

5. **Profil (Pengaturan & Cadangan Offline)**
   - Informasi Profil Pengguna Lokal (Elena Marwah, Level 4 • 840/1000 XP).
   - Sakelar Jadwal Pengingat Harian (Morning Briefing 07:00 & Evening Review 21:30).
   - Manajemen Cadangan Offline 100%: Ekspor Data ke file JSON dan Impor Pemulihan Cadangan.

---

## 🎨 Palet Warna Resmi (Design System)

| Token | Hex | Keterangan |
| :--- | :--- | :--- |
| `canvasBg` | `#FAFBF9` | Kanvas porselen hangat ramah mata |
| `emeraldDark` | `#144D42` | Hijau zamrud tua (identitas utama & tombol aksi) |
| `heroBgStart` / `heroBgEnd` | `#12483E` / `#0D372F` | Gradien kartu hero |
| `mintAccent` | `#6EE7B7` | Aksen mint untuk donut chart & progres |
| `checkGreen` | `#2D9F6F` | Tombol centang selesai & indikator aktif |
| `borderLight` | `#E5ECE8` | Garis batas tipis 1px hairline |
| `textPrimary` | `#132238` | Teks utama berbobot tinggi |
| `textSecondary` | `#5C7184` | Sub-teks dan metadata waktu |

---

## 📂 Struktur Direktori (Clean Architecture)

```
habitku/
├── lib/
│   ├── app.dart                          # Root MaterialApp & AppTheme
│   ├── main.dart                         # Entry point aplikasi
│   ├── core/
│   │   ├── constants/app_constants.dart
│   │   ├── database/initial_seed_data.dart
│   │   ├── notifications/reminder_scheduler.dart
│   │   ├── theme/
│   │   │   ├── app_theme.dart
│   │   │   ├── habitku_colors.dart
│   │   │   └── habitku_text_styles.dart
│   │   ├── utils/
│   │   │   ├── date_formatter.dart
│   │   │   └── streak_calculator.dart
│   │   └── widgets/
│   │       ├── habitku_bottom_nav.dart
│   │       └── habitku_button.dart
│   └── features/
│       ├── main_navigation_screen.dart   # Shell 5 tab interaktif
│       ├── dashboard/                    # TAB 1: Beranda
│       ├── statistics/                   # TAB 2: Statistik
│       ├── habits/                       # TAB 3: Kebiasaan
│       ├── journal/                      # TAB 4: Catatan & Refleksi
│       └── profile/                      # TAB 5: Profil & Cadangan
└── test/
    ├── streak_calculator_test.dart
    ├── energy_calculator_test.dart
    └── backup_serialization_test.dart
```

---

## 🚀 Cara Menjalankan Aplikasi

1. **Unduh Dependencies:**
   ```bash
   flutter pub get
   ```

2. **Jalankan Unit Tests:**
   ```bash
   flutter test
   ```

3. **Jalankan Aplikasi (Android/iOS/Web):**
   ```bash
   flutter run
   ```
