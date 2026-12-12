# Kode Aplikasi

Seluruh kode Dart ada di folder ini. Saat aplikasi dibuka, Flutter menjalankan fungsi `main()` di `main.dart`, lalu halaman pertama ditampilkan.

```text
main.dart
  └── aplikasi/aplikasi.dart     menyiapkan tema dan daftar halaman
        └── fitur/pembuka/       splash, lalu onboarding
              └── fitur/akun/    masuk, daftar, lupa kata sandi
                    └── fitur/beranda/   halaman setelah masuk (sementara)
```

## Pembagian folder

- [`aplikasi/`](aplikasi/README.md) mengatur hal yang berlaku untuk seluruh aplikasi: tema, rute, dan lisensi font.
- [`inti/`](inti/README.md) berisi widget yang dipakai oleh lebih dari satu halaman.
- [`fitur/`](fitur/README.md) berisi halaman, dikelompokkan per fitur.

`main.dart` sengaja dibuat pendek. Di sini dipilih penyimpanan dan layanan yang dipakai aplikasi. Saat backend siap, baris berikut diganti dengan layanan REST API:

```dart
layananAkun: LayananAkunContoh(),
```

## Menentukan tempat kode baru

Misalnya Anda membuat halaman daftar analisis. Halamannya masuk ke `fitur/analisis/`. Jika kartu di halaman itu ternyata juga dipakai di Beranda, pindahkan kartunya ke `inti/`.
