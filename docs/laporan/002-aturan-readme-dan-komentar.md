# Laporan 002: Aturan README dan Komentar

Tanggal: 12 Desember 2026

Status: **Selesai.** Fondasi mobile (splash dan onboarding) belum dikerjakan karena rencananya masih menunggu persetujuan.

## Yang dikerjakan

- Menambahkan aturan README dan komentar ke `CLAUDE.md`. Dua aturan lama tentang komentar dan README dipindahkan ke bagian baru.
- Membuat README untuk pemula di `mobile/`, `lib/`, `android/`, dan `test/`.
- Memberi komentar pembuka pada file kode dan pengaturan mobile, serta komentar `///` pada class dan fungsi di `main.dart`.
- Mengganti komentar bahasa Inggris bawaan Flutter dengan bahasa Indonesia.

Tidak ada pengaturan, perilaku, atau package yang berubah.

## File yang dibuat/diubah

| File | Perubahan |
|---|---|
| `CLAUDE.md` | Aturan baru |
| `mobile/README.md` | Ditulis ulang |
| `mobile/lib/README.md`, `mobile/android/README.md`, `mobile/test/README.md` | Dibuat |
| `mobile/lib/main.dart` | Komentar |
| `mobile/pubspec.yaml`, `mobile/analysis_options.yaml`, `mobile/.gitignore` | Komentar |
| `mobile/android/`: `.gitignore`, `build.gradle.kts`, `settings.gradle.kts`, `gradle.properties`, `app/build.gradle.kts` | Komentar |
| `mobile/android/app/src/`: tiga `AndroidManifest.xml`, `MainActivity.kt`, dua `launch_background.xml`, dua `styles.xml` | Komentar |

File yang sengaja tidak diberi komentar: `pubspec.lock`, `.metadata`, dan `gradle-wrapper.properties`, karena dikelola alat dan dapat ditulis ulang.

README untuk `assets/` dan subfolder `lib/` belum dibuat karena foldernya belum ada.

## Cara menjalankan

Dari folder `mobile/`:

```bash
flutter pub get
flutter run
```

Aplikasi masih menampilkan "Hello World!".

## Hasil pengujian yang benar-benar dijalankan

| Perintah | Hasil |
|---|---|
| `flutter analyze` | `No issues found!` |
| `flutter test` | 1 uji lulus. Ujinya adalah contoh di `test/README.md`, dijalankan lewat file sementara yang sudah dihapus |
| `flutter build apk --debug` | Berhasil, `app-debug.apk` terbentuk |

Aplikasi belum dijalankan di HP atau emulator pada tahap ini.

## Kendala dan temuan

- Belum ada file uji permanen di `test/`.
- Manifest utama belum punya izin `INTERNET`; izin itu hanya ada pada mode debug dan profile. APK rilis tidak akan bisa menghubungi backend sampai izin ini ditambahkan. Dikerjakan saat integrasi API.
- APK rilis masih ditandatangani dengan kunci debug. Kunci rilis perlu dibuat sebelum APK dibagikan.

## Langkah berikutnya

1. Pemilik repo menyetujui atau mengoreksi rencana Mobile Tahap 1, termasuk package `shared_preferences`.
2. Mengerjakan tema, rute, widget bersama, Splash, dan Onboarding 1-3.
3. Membuat README untuk setiap subfolder `lib/` dan `assets/` yang baru, serta memperbarui README yang ada.
