# Kode Aplikasi

Seluruh kode Dart ada di folder ini. Saat aplikasi dibuka, Flutter menjalankan fungsi `main()` di `main.dart`, lalu halaman pertama ditampilkan.

```text
main.dart
  └── aplikasi/aplikasi.dart     menyiapkan tema dan daftar halaman
        └── fitur/pembuka/       splash, lalu onboarding
              └── fitur/akun/    masuk, daftar, lupa kata sandi
                    └── aplikasi/kerangka_utama.dart   menu bawah
                          ├── fitur/beranda/    ringkasan analisis terbaru
                          │     └── fitur/unggah/   Analisis Baru: Unggah Dataset, lalu Status Proses
                          │                         (juga dibuka dari Daftar Analisis)
                          ├── fitur/analisis/   daftar analisis
                          │     └── Detail Analisis, empat tab
                          │           ├── fitur/ulasan/  tab Ulasan, Detail Ulasan
                          │           └── fitur/topik/   Detail Topik
                          ├── fitur/topik/      topik dari analisis terbaru
                          └── fitur/profil/     data akun dan menu Profil
                                └── Edit Profil, Ubah Kata Sandi, Tentang Aplikasi, Keluar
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
...
pemilihBerkas: const PemilihBerkasSistem(),
```

Halaman tidak membuat layanannya sendiri, tetapi menerimanya dari sini. Saat backend siap, cukup kedua layanan ini yang diganti dengan layanan yang memanggil REST API dan GraphQL API. Cara yang sama dipakai pengujian untuk memasukkan layanan tiruan. `PemilihBerkasSistem` membuka pemilih file Android. Pengujian menggantinya dengan pemilih tiruan, karena pemilih file sungguhan tidak bisa dibuka di pengujian.

`penggunaAktif` adalah fungsi, bukan nilai. Layanan analisis memanggilnya setiap kali diminta data, sehingga jawabannya selalu sesuai dengan akun yang sedang masuk.

## Menentukan tempat kode baru

Contohnya halaman Daftar Ulasan. Halamannya masuk ke `fitur/ulasan/`. Kartu ulasan juga dipindahkan ke sana, ke `fitur/ulasan/tampilan/kartu_ulasan.dart`, karena memang milik urusan ulasan. Detail Topik tetap boleh memakainya dari sana. Kolom cari berbeda: kolom itu tidak berkaitan dengan jenis data apa pun dan dipakai dua fitur, jadi dipindahkan ke `inti/kolom_cari.dart`.

| Yang dibuat | Tempatnya |
|---|---|
| Halaman baru | `fitur/<nama>/tampilan/` |
| Aturan atau keputusan | `fitur/<nama>/presenter/` |
| Data dan cara mengambilnya | `fitur/<nama>/model/` |
| Widget yang dipakai beberapa fitur | `inti/` |
| Nama, tagline, atau teks onboarding | `aplikasi/konten_bawaan.dart` |
