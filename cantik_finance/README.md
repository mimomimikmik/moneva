# 🌸 Keuangan Cantik

> Aplikasi catat keuangan yang cantik, lucu, dan mudah untuk perempuan Indonesia 💜

![Flutter](https://img.shields.io/badge/Flutter-3.47.5-blue?style=flat&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.13.4-blue?style=flat&logo=dart)
![Platform](https://img.shields.io/badge/Platform-Android-green?style=flat&logo=android)
![License](https://img.shields.io/badge/License-MIT-purple?style=flat)

---

## ✨ Tentang Aplikasi

**Keuangan Cantik** adalah aplikasi pencatat keuangan yang dirancang khusus untuk perempuan Indonesia. Dengan tampilan cantik bertema **Lavender Dream**, aplikasi ini membuat kegiatan mencatat keuangan jadi lebih menyenangkan!

### 🎯 Masalah yang Dipecahkan

- ❌ Catat keuangan terasa ribet & membosankan
- ❌ Aplikasi finance kebanyakan tampilannya "kaku" & maskulin
- ❌ Data keuangan tersimpan di cloud (kurang privasi)
- ❌ Tidak ada motivasi untuk konsisten mencatat

### 💡 Solusi dari Keuangan Cantik

- ✅ UI cantik & gemas dengan tema Lavender
- ✅ Fitur **Pet Virtual** untuk gamifikasi
- ✅ **100% Offline** — data di HP kamu sendiri
- ✅ **Achievement & Streak** biar konsisten
- ✅ **Voice Input** & **Scan Struk** untuk cepat catat

---

## 🎨 Screenshots

|             Home              |              Catat              |              Stats              |              Profil               |
| :---------------------------: | :-----------------------------: | :-----------------------------: | :-------------------------------: |
| ![Home](screenshots/home.png) | ![Catat](screenshots/catat.png) | ![Stats](screenshots/stats.png) | ![Profil](screenshots/profil.png) |

> 📸 _Screenshot akan ditambahkan setelah rilis pertama_

---

## 🚀 Fitur Utama

### 💰 Manajemen Transaksi

- [x] Catat pemasukan & pengeluaran
- [x] Backdate (catat transaksi lampau)
- [x] Future date (rencana pengeluaran)
- [x] Multi wallet (Cash, BCA, GoPay, OVO, Dana, ShopeePay)
- [x] 13+ kategori dengan emoji
- [x] Edit & hapus transaksi
- [x] Group by date

### 🔍 Filter & Search

- [x] Search real-time
- [x] Filter per tanggal (Hari Ini, Minggu Ini, Bulan Ini, Custom)
- [x] Filter per kategori & wallet
- [x] Filter per tipe & range nominal
- [x] Sort (Terbaru, Terlama, Nominal)

### 🐱 Gamifikasi

- [x] Pet virtual (Mochi 🐱)
- [x] XP & Level system
- [x] Streak harian
- [x] 15+ achievement/badge
- [x] Feed pet

### 📊 Statistik

- [x] Pie chart pengeluaran per kategori
- [x] Line chart tren 7 hari
- [x] Bar chart Top 5 kategori
- [x] Rincian kategori

### 🔒 Privasi

- [x] 100% Offline (Local database Hive)
- [x] Tanpa registrasi
- [x] Tanpa tracking
- [ ] PIN lock
- [ ] Biometric lock

### 🚧 Coming Soon

- [ ] 🎤 Voice Input ("Tadi makan 25 ribu pakai GoPay")
- [ ] 📸 Scan Struk (OCR)
- [ ] 📊 Export to PDF/Excel
- [ ] 🌙 Dark mode
- [ ] 👥 Split bill
- [ ] 📱 Widget homescreen

---

## 🛠️ Tech Stack

| Layer                | Technology                       |
| -------------------- | -------------------------------- |
| **Framework**        | Flutter 3.47.5                   |
| **Language**         | Dart 3.13.4                      |
| **State Management** | Provider                         |
| **Database**         | Hive (Local)                     |
| **Charts**           | fl_chart                         |
| **UI**               | Material 3 + CustomTkinter-style |
| **Font**             | Google Fonts (Quicksand, Nunito) |
| **Localization**     | intl (id_ID)                     |

---

## 📦 Instalasi

### Prerequisites

- Flutter SDK 3.47.5 atau lebih baru
- Android Studio / VS Code
- Git

### Clone Repository

```bash
git clone https://github.com/mimomimikmik/moneva.git
cd keuangan-cantik
```

### Install Dependencies

```bash
flutter pub get
```

### Run Aplikasi

```bash
# Cek device yang tersedia
flutter devices

# Run di Android
flutter run

# Run di Chrome (untuk testing)
flutter run -d chrome
```

### Build APK

```bash
# Debug APK
flutter build apk --debug

# Release APK (butuh signing)
flutter build apk --release

# Split per ABI (lebih kecil)
flutter build apk --split-per-abi
```

### File APK akan ada di:

```bash
build/app/outputs/flutter-apk/app-release.apk
```

### Struktur Project

```bash
lib/
├── main.dart                       # Entry point
├── theme/
│   └── app_theme.dart             # Colors, TextStyles, Theme
├── models/
│   ├── transaction.dart           # Model transaksi
│   └── achievement.dart           # Model achievement
├── data/
│   └── achievements_data.dart     # Daftar achievement
├── services/
│   └── database_service.dart      # Hive database service
├── screens/
│   ├── home_screen.dart           # Home + group by date
│   ├── add_screen.dart            # Catat/Edit transaksi
│   ├── stats_screen.dart          # Chart & statistik
│   ├── profile_screen.dart        # Profil & menu
│   ├── all_transactions_screen.dart  # List semua transaksi
│   ├── search_screen.dart         # Search
│   ├── filter_screen.dart         # Filter lanjutan
│   ├── transaction_detail_screen.dart # Bottom sheet detail
│   ├── pet_screen.dart            # Detail pet
│   └── achievements_screen.dart   # List achievement
└── widgets/
    ├── bottom_nav.dart            # Bottom navigation
    └── transaction_tile.dart      # Reusable transaction widget
```

### 🤝 Kontribusi

Kontribusi selalu welcome! Kalau kamu mau bantu:

- Fork repository ini
- Buat branch fitur baru (git checkout -b fitur/FiturKeren)
- Commit perubahan (git commit -m 'Tambah FiturKeren')
- Push ke branch (git push origin fitur/FiturKeren)
- Buat Pull Request

### 📄 License

Project ini dilisensikan di bawah MIT License — bebas dipakai, dimodifikasi, dan didistribusikan.

```bash
MIT License

Copyright (c) 2026 HM Production

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
```

## 👨‍💻 Author

HM Production

- 🌸 Dibuat dengan 💜 di Indonesia
- 📧 Email: momoninoperta@gmail.com
- 🐙 GitHub: @mimomimikmik

## 🙏 Terima Kasih

Terima kasih untuk:

- Flutter Team — framework luar biasa
- Hive — database lokal yang ringan
- fl_chart — chart yang cantik
- Google Fonts — font gratis yang indah

⭐ Kalau project ini bermanfaat, kasih bintang ya! ⭐

Dibuat dengan 💜 oleh HM Production
