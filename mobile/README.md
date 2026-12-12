# mobile

## Folder ini apa?

Aplikasi Android ReviewInsight, dibuat dengan Flutter dan bahasa Dart.

## Untuk apa?

Pengguna memakai aplikasi ini untuk mengunggah kumpulan ulasan, lalu melihat sentimen dan topik keluhannya.

Saat ini isinya masih contoh bawaan Flutter yang menampilkan "Hello World!".

## Isi folder

| Nama | Kegunaan | Kapan diubah |
|---|---|---|
| `lib/` | Kode aplikasi. Hampir semua pekerjaan ada di sini | Setiap membuat fitur |
| `test/` | Kode pengujian otomatis | Setiap menambah atau mengubah fitur |
| `android/` | Pengaturan khusus Android | Jarang, misalnya mengganti nama atau izin |
| `pubspec.yaml` | Nama, versi, package, dan daftar aset | Saat menambah package, font, atau gambar |
| `pubspec.lock` | Versi pasti setiap package | Jangan diubah manual, dibuat oleh `flutter pub get` |
| `analysis_options.yaml` | Aturan pemeriksaan kode | Saat ingin mengubah aturan `flutter analyze` |
| `.gitignore` | Daftar file yang tidak masuk Git | Saat ada file lokal baru yang tidak boleh dibagikan |
| `.metadata` | Catatan Flutter tentang proyek ini | Jangan diubah manual |

### Folder yang dibuat otomatis

Folder berikut tidak masuk Git. Jangan menyimpan atau mengubah file di dalamnya, karena dapat dibuat ulang kapan saja.

| Nama | Kegunaan |
|---|---|
| `build/` | Hasil build, termasuk file APK |
| `.dart_tool/` | Catatan kerja Dart, misalnya lokasi package |

Di komputer Anda mungkin juga ada `.idea/` dan `reviewinsight.iml`. Keduanya pengaturan editor dan tidak masuk Git.

## Contoh singkat

Jalankan dari folder `mobile/`:

```bash
flutter pub get            # ambil package
flutter run                # jalankan di HP atau emulator
flutter analyze            # periksa kode
flutter build apk --debug  # buat APK percobaan
```

APK tersimpan di `build/app/outputs/flutter-apk/app-debug.apk`.
