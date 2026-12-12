# Laporan 006: Halaman Akun Mobile

Tanggal: 12 Desember 2026

Status: **Selesai dengan data contoh.** Belum terhubung ke backend dan belum dicoba di HP.

## Yang dikerjakan

Mobile Tahap 2 sesuai [rencana 005](005-rencana-akun-mobile.md):

- Halaman Masuk, Daftar, Lupa Kata Sandi, dan Atur Ulang Kata Sandi.
- Beranda sementara dengan tombol Keluar.
- Layanan contoh yang mengikuti aturan PRD 7.1. Kode berlaku 15 menit dan hanya sekali pakai.
- Tombol Google tampil sesuai desain dan memberi pesan "Masuk dengan Google belum tersedia."

Tidak ada package baru.

## Perubahan dari rencana

| Hal | Hasil |
|---|---|
| Isi otomatis kata sandi | Tidak dimatikan. Kolom memakai `autofillHints`, sehingga pengelola kata sandi di HP dapat bekerja. Aplikasi tetap tidak menulis kata sandi ke penyimpanan maupun log |
| Kotak "Mode contoh" | Hanya muncul jika layanan memakai antarmuka `PunyaModeContoh`. Layanan API tidak memakainya, sehingga kotak hilang otomatis |
| Konfirmasi kosong | Pesannya "Ulangi kata sandi Anda.", lebih jelas daripada "tidak sama" |

## Arti "Ingat saya"

Pada tahap ini "Ingat saya" hanya menyimpan email. Pengguna tetap mengetik kata sandi setiap membuka aplikasi.

**Artinya ditinjau lagi saat backend ada.** Yang perlu diputuskan adalah apakah pengguna tetap masuk setelah aplikasi ditutup, berapa lama sesinya, dan di mana token disimpan. Token sebaiknya tidak disimpan di `shared_preferences` karena isinya tidak dienkripsi.

## Masalah yang ditemukan dan diperbaiki

| Masalah | Perbaikan |
|---|---|
| Panah kembali ikut tergulir dan hilang di layar kecil | Panah dibuat tetap di atas |
| Saat keyboard terbuka, pesan kesalahan berada di luar layar sehingga tombol tampak tidak bereaksi | Halaman menggulir ke kolom salah yang pertama |
| Jawaban yang datang setelah pengguna menekan Kembali dapat menutup halaman lain | Halaman diperiksa dulu sebelum berpindah |
| Tombol terkunci jika terjadi kesalahan program | Tombol selalu dikembalikan ke keadaan normal |

## File yang dibuat/diubah

Di dalam `mobile/lib/`:

| Lokasi | Isi |
|---|---|
| `fitur/akun/model/` | 5 file: pengguna, layanan, layanan contoh, validasi, dan penyimpanan email |
| `fitur/akun/presenter/` | 5 file: satu dasar formulir dan satu untuk setiap halaman |
| `fitur/akun/tampilan/` | 8 file: 4 halaman, kontrak, kerangka, keadaan formulir, dan logo Google |
| `fitur/beranda/` | 3 file: presenter, kontrak, dan halaman sementara |
| `inti/` | Baru: `kolom_isian.dart` dan `kotak_keterangan.dart`. Diubah: `tombol_utama.dart` dan `logo_aplikasi.dart` |
| `aplikasi/` | Diubah: `aplikasi.dart`, `rute.dart`, `tema/tema.dart`, dan `tema/warna.dart` |
| `main.dart` | Memilih layanan contoh dan penyimpanan email |

Di `mobile/test/` ada 5 file pengujian baru. `bantuan_uji.dart` dan `alur_pembuka_test.dart` diubah.

README dibuat untuk `akun/model`, `akun/presenter`, `beranda`, dan kedua subfolder Beranda. README lain yang isinya berubah ikut diperbarui, termasuk README utama.

## Cara menjalankan

```bash
cd mobile
flutter pub get
flutter run
```

Masuk dengan `demo@contoh.com` dan `demo12345`. Langkah mencoba lupa kata sandi ada di [README fitur akun](../../mobile/lib/fitur/akun/README.md).

## Hasil pengujian

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Tidak ada masalah |
| `flutter test` | 91 pengujian lulus, termasuk 23 dari tahap sebelumnya |
| `flutter build apk --debug` | Berhasil |
| Perbandingan gambar dengan desain 05 dan 06 | Letak, ukuran, dan warna sangat mirip. Bentuk ikon sedikit berbeda karena memakai ikon bawaan Material |
| Layar 320 x 568, huruf sampai 2x, dan keyboard terbuka | Semua halaman dapat dipakai |

Pengujian juga diperiksa dengan merusak kode secara sengaja di 8 tempat, misalnya menyimpan kata sandi, menerima kode kedaluwarsa, dan selalu menampilkan mode contoh. Semuanya terdeteksi, lalu kodenya dikembalikan.

## Kendala

- Belum dicoba di HP atau emulator. Isi otomatis dari pengelola kata sandi baru terbukti dari petunjuk pada kolomnya, jadi masih perlu dicoba langsung di HP.
- Akun yang didaftarkan dan kata sandi yang diganti hilang ketika aplikasi ditutup.
- Aplikasi tidak boleh dirilis dengan layanan contoh, karena akun contohnya diketahui umum dan kode tampil di layar.
- Pembatasan percobaan masuk belum ada. Itu dikerjakan di backend.
- PRD 5.5.1 belum mencantumkan alamat API untuk akun.

## Langkah berikutnya

1. Coba di HP: daftar, masuk, lupa kata sandi, dan isi otomatis.
2. Commit jika sudah sesuai.
3. Mobile Tahap 3: Beranda dan daftar analisis sesuai desain 07 dan 08, masih dengan data contoh.
