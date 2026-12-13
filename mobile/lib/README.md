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
                          │     └── Detail Analisis, empat tab
                          │           └── fitur/topik/   Detail Topik
                          ├── fitur/topik/      topik dari analisis terbaru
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

Halaman tidak membuat layanannya sendiri, tetapi menerimanya dari sini. Saat backend siap, cukup kedua baris ini yang diganti dengan layanan yang memanggil REST API dan GraphQL API. Cara yang sama dipakai pengujian untuk memasukkan layanan tiruan.

`penggunaAktif` adalah fungsi, bukan nilai. Layanan analisis memanggilnya setiap kali diminta data, sehingga jawabannya selalu sesuai dengan akun yang sedang masuk.

## Menentukan tempat kode baru

Misalnya Anda membuat halaman Daftar Ulasan. Halamannya masuk ke `fitur/ulasan/`. Kartu ulasan sudah ada di `fitur/analisis/tampilan/kartu_ulasan.dart` dan boleh dipakai dari sana. Jika nanti kartu itu juga dipakai di luar urusan analisis, misalnya di Beranda, pindahkan ke `inti/`.

| Yang dibuat | Tempatnya |
|---|---|
| Halaman baru | `fitur/<nama>/tampilan/` |
| Aturan atau keputusan | `fitur/<nama>/presenter/` |
| Data dan cara mengambilnya | `fitur/<nama>/model/` |
| Widget yang dipakai beberapa fitur | `inti/` |
| Nama, tagline, atau teks onboarding | `aplikasi/konten_bawaan.dart` |
