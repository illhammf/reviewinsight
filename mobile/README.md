# Aplikasi Mobile ReviewInsight

Aplikasi Android ini dibuat dengan Flutter dan bahasa Dart. Di sinilah pengguna nantinya mengunggah ulasan, lalu melihat sentimen dan topik keluhannya.

Yang sudah jadi adalah splash, onboarding, dan halaman akun: masuk, daftar, serta lupa kata sandi. Halaman akun masih memakai data contoh karena backend belum dibuat. Beranda masih berupa penanda tempat.

Untuk mencoba masuk, pakai email `demo@contoh.com` dan kata sandi `demo12345`.

## Menjalankan aplikasi

Sambungkan HP atau buka emulator, lalu jalankan dari folder `mobile/`:

```bash
flutter pub get   # mengambil package yang dibutuhkan
flutter run       # memasang dan membuka aplikasi
```

Selama `flutter run` aktif, tekan `r` untuk melihat perubahan kode tanpa membuka ulang aplikasi.

Onboarding hanya muncul sekali. Untuk mengulangnya, hapus data aplikasi. Email dari pilihan "Ingat saya" ikut terhapus:

```bash
adb shell pm clear com.illhammf.reviewinsight
```

## Memeriksa dan membuat APK

```bash
flutter analyze            # mencari kesalahan penulisan kode
flutter test               # menjalankan pengujian otomatis
flutter build apk --debug  # membuat APK percobaan
```

APK tersimpan di `build/app/outputs/flutter-apk/app-debug.apk`.

## Folder yang sering dibuka

- [`lib/`](lib/README.md) berisi kode aplikasi. Hampir semua pekerjaan dilakukan di sini.
- [`test/`](test/README.md) berisi pengujian otomatis. Diubah setiap fitur bertambah atau berubah.
- [`assets/`](assets/README.md) berisi font. Nantinya juga gambar, jika diperlukan.
- [`android/`](android/README.md) berisi pengaturan khusus Android. Jarang diubah.

## File pengaturan

| File | Penjelasan |
|---|---|
| `pubspec.yaml` | Nama, versi, package, dan font. Diubah saat menambah salah satunya, lalu jalankan `flutter pub get` |
| `pubspec.lock` | Versi pasti setiap package, agar semua komputer memakai versi yang sama. Diisi otomatis |
| `analysis_options.yaml` | Aturan yang dipakai `flutter analyze` |
| `.gitignore` | Daftar file yang tidak dikirim ke GitHub |
| `.metadata` | Catatan Flutter tentang project ini. Jangan diubah |

## Folder yang dibuat otomatis

`build/` berisi hasil build, termasuk APK. `.dart_tool/` berisi catatan kerja Dart, misalnya lokasi package. Keduanya tidak masuk Git dan bisa dibuat ulang kapan saja, jadi jangan menyimpan file di dalamnya.

Folder `.idea/` dan file `reviewinsight.iml` yang mungkin ada di komputer Anda adalah pengaturan editor.

## Package tambahan

| Package | Alasan dipakai |
|---|---|
| `shared_preferences` | Mengingat bahwa onboarding sudah dilihat dan menyimpan email untuk "Ingat saya". Kata sandi tidak disimpan |
