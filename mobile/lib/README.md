# Kode Aplikasi

Seluruh kode Dart ada di folder ini. Saat aplikasi dibuka, Flutter menjalankan fungsi `main()` di `main.dart`, lalu halaman pertama ditampilkan.

```text
main.dart
  └── aplikasi/aplikasi.dart     menyiapkan tema dan daftar halaman
        └── fitur/pembuka/       splash, lalu onboarding
              └── fitur/akun/    masuk, daftar, lupa kata sandi
                    └── aplikasi/kerangka_utama.dart   menu bawah
                          ├── fitur/beranda/    ringkasan analisis terbaru
                          ├── fitur/analisis/   daftar analisis
                          ├── Topik             belum dibuat
                          └── fitur/profil/     data akun dan Keluar
```

## Pembagian folder

- [`aplikasi/`](aplikasi/README.md) mengatur hal yang berlaku untuk seluruh aplikasi: tema, rute, menu bawah, serta nama dan tagline aplikasi.
- [`inti/`](inti/README.md) berisi widget dan fungsi kecil yang dipakai oleh lebih dari satu halaman.
- [`fitur/`](fitur/README.md) berisi halaman, dikelompokkan per fitur.

## Memilih sumber data di main.dart

`main.dart` sengaja dibuat pendek. Di sini dipilih penyimpanan dan layanan yang dipakai aplikasi:

```dart
final layananAkun = LayananAkunContoh();
final layananAnalisis = LayananAnalisisContoh(
  penggunaAktif: () => layananAkun.penggunaAktif,
);
```

Halaman tidak membuat layanannya sendiri, tetapi menerimanya dari sini. Saat backend siap, cukup kedua baris ini yang diganti dengan layanan REST API. Cara yang sama dipakai pengujian untuk memasukkan layanan tiruan.

`penggunaAktif` adalah fungsi, bukan nilai. Layanan analisis memanggilnya setiap kali diminta data, sehingga jawabannya selalu sesuai dengan akun yang sedang masuk.

## Menentukan tempat kode baru

Misalnya Anda membuat halaman Topik. Halamannya masuk ke `fitur/topik/`. Jika grafik di halaman itu ternyata juga dipakai di Beranda, pindahkan grafiknya ke `inti/`.

| Yang dibuat | Tempatnya |
|---|---|
| Halaman baru | `fitur/<nama>/tampilan/` |
| Aturan atau keputusan | `fitur/<nama>/presenter/` |
| Data dan cara mengambilnya | `fitur/<nama>/model/` |
| Widget yang dipakai beberapa fitur | `inti/` |
| Nama, tagline, atau teks onboarding | `aplikasi/konten_bawaan.dart` |
