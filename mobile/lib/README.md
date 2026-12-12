# Kode Aplikasi

Seluruh kode Dart ada di folder ini. Saat aplikasi dibuka, Flutter menjalankan fungsi `main()` di `main.dart`, lalu halaman pertama ditampilkan.

```text
main.dart
  └── aplikasi/aplikasi.dart     menyiapkan tema dan daftar halaman
        └── fitur/pembuka/       splash, lalu onboarding
              └── fitur/akun/    halaman masuk
```

## Pembagian folder

- [`aplikasi/`](aplikasi/README.md) mengatur hal yang berlaku untuk seluruh aplikasi: tema, rute, dan lisensi font.
- [`inti/`](inti/README.md) berisi widget yang dipakai oleh lebih dari satu halaman.
- [`fitur/`](fitur/README.md) berisi halaman, dikelompokkan per fitur.

`main.dart` sengaja dibuat pendek. File ini hanya diubah jika ada hal yang harus disiapkan sebelum aplikasi tampil.

## Menentukan tempat kode baru

Misalnya Anda membuat halaman daftar analisis. Halamannya masuk ke `fitur/analisis/`. Jika kartu di halaman itu ternyata juga dipakai di Beranda, pindahkan kartunya ke `inti/`.
