# Aplikasi Mobile ReviewInsight

Aplikasi Android ini dibuat dengan Flutter dan bahasa Dart. Di sinilah pengguna nantinya mengunggah ulasan, lalu melihat sentimen dan topik keluhannya.

Yang sudah jadi adalah splash, onboarding, halaman akun, Beranda, Daftar Analisis, Detail Analisis dengan keempat tabnya, Detail Topik, menu Topik, daftar ulasan, Ulasan Topik, Detail Ulasan, Unggah Dataset, Status Proses, serta Profil dengan Edit Profil, Ubah Kata Sandi, Tentang Aplikasi, dan Keluar. Semuanya masih memakai layanan contoh di HP karena backend belum dibuat. Akibatnya, akun baru, nama dan kata sandi yang diubah, serta analisis yang diunggah hilang saat aplikasi ditutup. Tombol masuk dengan Google sudah tampil, tetapi belum berfungsi.

Untuk mencoba masuk, pakai salah satu akun berikut. Kata sandinya `demo12345`.

| Email | Yang terlihat |
|---|---|
| `demo@contoh.com` | Tujuh analisis dengan semua status, termasuk ribuan ulasan contoh |
| `gagal@contoh.com` | Pemuatan pertama gagal, untuk mencoba tombol Coba lagi |

Akun yang Anda daftarkan sendiri memperlihatkan keadaan kosong.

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
| `pubspec.yaml` | Nama, versi, package, dan font. Diubah saat menambah salah satunya, lalu jalankan `flutter pub get`. Jika baris `version:` diubah, ubah juga `lib/aplikasi/versi_aplikasi.dart`, karena angka itulah yang tampil di Tentang Aplikasi. Pengujian `versi_aplikasi_test.dart` gagal jika keduanya berbeda |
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
| `file_selector` | Membuka pemilih file bawaan Android untuk memilih CSV di Unggah Dataset. Dibuat tim Flutter, dan tidak memerlukan izin membaca penyimpanan karena Android sendiri yang menampilkan file |
