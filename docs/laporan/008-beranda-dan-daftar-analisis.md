# Laporan 008: Beranda dan Daftar Analisis

Tanggal: 13 Desember 2026

Status: **Selesai dengan data contoh.** Belum terhubung ke backend dan belum dicoba di HP.

## Yang dikerjakan

Mobile Tahap 3 sesuai [rencana 007](007-rencana-beranda-dan-daftar-analisis.md), dengan keempat usulannya:

1. Beranda meringkas analisis **selesai** yang terbaru. Baris "2 analisis belum selesai" membuka tab Analisis.
2. Daftar Analisis memakai tombol titik tiga berisi **Hapus**, dengan pertanyaan konfirmasi. Kartunya tetap bisa ditekan untuk membuka detail.
3. Nama aplikasi ditampilkan di kartu: "Gojek • 1.250 ulasan • 20 Jun 2025".
4. Akun `gagal@contoh.com` dan label "Data contoh" ditambahkan.

Selain itu:

- Menu bawah dengan empat tab: Beranda, Analisis, Topik, dan Profil.
- Profil sementara berisi nama, email, dan tombol Keluar.
- Penanda sementara untuk unggah, detail analisis, dan topik.

Tidak ada package baru.

## Perubahan dari rencana

| Hal | Hasil |
|---|---|
| `inti/keadaan_halaman.dart` | Dibagi dua. `inti/pesan_keadaan.dart` menggambar pesannya, dan `analisis/tampilan/keadaan_muat.dart` memilih pesan yang tampil |
| Kartu, label, dan konten bawaan | Ditambah `inti/kartu_putih.dart`, `inti/label_kecil.dart`, dan `aplikasi/konten_bawaan.dart` |
| Logika memuat | Beranda dan Daftar Analisis memakai dasar yang sama, yaitu `pemuat_analisis.dart` |
| Jawaban yang datang terlambat | Diabaikan, agar analisis yang baru dihapus tidak muncul lagi |

## Persiapan konten dari server

Sesuai permintaan, nama, tagline, dan onboarding sekarang hanya ditulis di [`konten_bawaan.dart`](../../mobile/lib/aplikasi/konten_bawaan.dart). Splash, Masuk, Daftar, onboarding, dan Beranda mengambil teksnya dari sana. Pengambilan dari server **belum dikerjakan**.

Yang perlu dikerjakan nanti menurut PRD 7.7:

- Mengambil konten dari `GET /api/pengaturan`, lalu menyimpan salinannya di HP. `KontenBawaan` menjadi cadangan terakhir.
- Mengubah pemakaian nilai tetap `KontenBawaan` menjadi data yang bisa berganti saat aplikasi berjalan. Letaknya sudah diketahui, yaitu di lima halaman tersebut dan di `aplikasi.dart`.
- **Logo.** Saat ini digambar dengan kode di `inti/logo_aplikasi.dart`. Logo dari server berupa PNG, jadi file ini perlu bisa menampilkan gambar.
- **Onboarding.** Saat ini ilustrasinya dipilih dari tiga gambar bawaan. Tabel `onboarding` di PRD memakai `path_gambar`, jadi bentuk datanya perlu ditambah alamat gambar.
- **Tentang Aplikasi.** Teksnya belum ada. Saat halamannya dibuat, tulis isinya di `konten_bawaan.dart`.

Nama di menu HP, ikon aplikasi, dan layar awal Android tidak ikut berubah dari server. Hal ini sesuai PRD 7.7.

## Masalah yang ditemukan dan diperbaiki

| Masalah | Perbaikan |
|---|---|
| Pada huruf 2x, nama aplikasi di Beranda menyusut lebih kecil daripada label "Data contoh" | Label pindah ke bawah nama jika tidak muat |
| Dialog hapus berwarna abu-abu keunguan bawaan Material | Latar dialog dibuat putih di tema |

## File yang dibuat/diubah

Di dalam `mobile/lib/`:

| Lokasi | Baru | Diubah |
|---|---|---|
| `fitur/analisis/model/` | `analisis.dart`, `layanan_analisis.dart`, `layanan_analisis_contoh.dart` | |
| `fitur/analisis/presenter/` | `pemuat_analisis.dart`, `presenter_daftar_analisis.dart` | |
| `fitur/analisis/tampilan/` | `halaman_daftar_analisis.dart`, `kartu_analisis.dart`, `label_status.dart`, `keadaan_muat.dart`, `kontrak_analisis.dart` | |
| `fitur/beranda/` | `kartu_angka.dart` | Presenter, kontrak, dan halaman ditulis ulang |
| `fitur/profil/` | Presenter, kontrak, dan halaman | |
| `fitur/akun/` | | `layanan_akun_contoh.dart`, `halaman_masuk.dart`, `halaman_daftar.dart` |
| `fitur/pembuka/` | | `isi_onboarding.dart`, `halaman_splash.dart`, `halaman_onboarding.dart` |
| `inti/` | `format.dart`, `kartu_putih.dart`, `label_kecil.dart`, `pesan_keadaan.dart`, `halaman_sementara.dart` | `kotak_keterangan.dart` |
| `aplikasi/` | `kerangka_utama.dart`, `konten_bawaan.dart` | `aplikasi.dart`, `rute.dart`, `tema/tema.dart`, `tema/warna.dart` |
| `lib/` | | `main.dart` |

Di `mobile/test/` ada 6 file pengujian baru. `bantuan_uji.dart`, `alur_akun_test.dart`, dan `presenter_akun_test.dart` disesuaikan karena tombol Keluar pindah ke Profil.

README baru dibuat untuk `fitur/analisis/` dan `fitur/profil/` beserta subfoldernya. README lain yang isinya berubah ikut diperbarui. Untuk belajar, mulailah dari bagian "Urutan membaca kode" di [README fitur](../../mobile/lib/fitur/README.md).

## Cara menjalankan

```bash
cd mobile
flutter pub get
flutter run
```

Kata sandi semua akun contoh adalah `demo12345`.

| Yang dicoba | Caranya |
|---|---|
| Semua status dan hapus | Masuk dengan `demo@contoh.com`, buka tab Analisis |
| Beranda ikut berubah | Hapus Ulasan Gojek, lalu kembali ke Beranda. Ringkasannya menjadi Shopee |
| Gagal memuat | Masuk dengan `gagal@contoh.com`, lalu tekan **Coba lagi** |
| Keadaan kosong | Daftarkan akun baru, lalu masuk |
| Keluar | Tab Profil, lalu **Keluar** |

## Hasil pengujian

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Tidak ada masalah |
| `flutter test -j 1` | 149 pengujian lulus, termasuk pengujian dari tahap sebelumnya |
| `flutter build apk --debug` | Berhasil |
| Perbandingan gambar dengan desain 07 dan 08 | Letak, ukuran, dan warna mirip. Bentuk ikon menu bawah berbeda karena memakai ikon bawaan Material |
| Layar 320 x 568, layar mendatar, huruf sampai 2x, dan keyboard terbuka | Semua halaman dapat dipakai |

Pengujian juga diperiksa dengan merusak salinan kode secara sengaja di 16 tempat, misalnya menghapus tanpa konfirmasi, menghapus analisis milik akun lain, memakai jawaban lama, dan selalu menampilkan label "Data contoh". Semuanya terdeteksi.

Pada satu percobaan, pengujian dihentikan sistem karena memori komputer tidak cukup. Pilihan `-j 1` menjalankannya satu per satu dan mengatasi masalah itu.

## Kendala

- Belum dicoba di HP atau emulator.
- Analisis yang dihapus muncul lagi setelah aplikasi dibuka ulang, dan status menunggu tidak pernah berubah. Keduanya karena belum ada backend.
- Perlindungan data milik pengguna lain baru ditiru di layanan contoh. Backend tetap harus memeriksa pemilik data pada setiap permintaan.
- Aplikasi tidak boleh dirilis dengan layanan contoh.

Yang perlu dilengkapi di PRD:

- Tabel `analisis` belum punya kolom tanggal, padahal tanggal tampil di desain 07 dan 08.
- `GET /api/pengaturan` tidak memakai awalan `/api/v1` seperti alamat lainnya. Tentukan mana yang dipakai sebelum backend dibuat.
- PRD masih menulis MySQL, sedangkan keputusannya MariaDB.

## Langkah berikutnya

1. Coba di HP dengan langkah di atas.
2. Commit jika sudah sesuai.
3. Mobile Tahap 4: Detail Analisis (ringkasan, sentimen, dan topik) sesuai desain 09 sampai 11, masih dengan data contoh.
