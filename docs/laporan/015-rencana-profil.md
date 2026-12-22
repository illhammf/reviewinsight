# Laporan 015: Rencana Profil, Edit Profil, Ubah Kata Sandi, Tentang Aplikasi, dan Keluar

Tanggal: 22 Desember 2026

Status: **Menunggu persetujuan.** Belum ada kode yang ditulis.

## Yang dikerjakan

- Membaca PRD 1.6 bagian 4 (US-19, US-20, US-23), PB-24 sampai PB-30, 5.5.1, 6.1, 7.1, 7.6, 7.7, 8, 9, 10, dan 11.
- Melihat desain 14 (Profil), 08 (Daftar Analisis, sebagai pembanding tab lain), dan 21 (Lengkapi akun Google, untuk contoh kolom email yang tidak bisa diubah).
- Membaca kode fitur profil, model akun (`LayananAkun`, `LayananAkunContoh`, `Pengguna`, `validasi_akun`), presenter formulir akun, `KontenBawaan`, `KerangkaUtama`, rute, dan pengujian yang menekan Keluar.
- Menyusun rencana Mobile Tahap 7.

## Ketidakcocokan yang ditemukan

### PRD dengan desain

| No | Hal | PRD | Desain | Usulan |
|---|---|---|---|---|
| 1 | Edit Profil, Ubah Kata Sandi, Tentang Aplikasi | Ada di sitemap 6.1 | Tidak ada desainnya | Mengikuti gaya formulir akun yang sudah ada. Kolom email yang tidak bisa diubah meniru desain 21. Sketsanya di bawah |
| 2 | Panah kembali di Profil | Profil adalah salah satu menu bawah (6.1) | Desain 14 memberi panah kembali di kiri atas. Tab lain (desain 07 dan 08) tidak punya panah | Tanpa panah, karena tidak ada halaman sebelumnya. Tombol kembali di HP tetap membuka Beranda seperti sekarang |
| 3 | Keluar | Ditulis sebagai halaman di 6.1 | Satu baris merah di menu | Keluar adalah aksi, bukan halaman. Sebelum keluar ditampilkan pertanyaan konfirmasi (usulan 5) |

### Di dalam PRD

| No | Bagian | Masalah | Usulan |
|---|---|---|---|
| 4 | 7.1 | Tidak ada baris "Edit Profil", padahal ada di 6.1 dan PB-28. Tidak ada juga user story-nya | Tambah baris: input nama; wajib dan paling banyak 100 karakter; email tidak dapat diubah |
| 5 | 7.1 Daftar | Panjang nama tidak dibatasi | Paling banyak 100 karakter, sama dengan Edit Profil |
| 6 | 7.1 Ubah kata sandi | Input hanya "kata sandi lama dan baru". Belum disebut panjang minimal kata sandi baru, kolom konfirmasi, dan boleh tidaknya sama dengan yang lama | Baru minimal 8 karakter (sesuai permintaan Anda), ada konfirmasi, dan harus berbeda dari yang lama |
| 7 | 5.5.1 | `/api/v1/auth` hanya untuk daftar, masuk, dan atur ulang. Tidak ada endpoint ubah nama, ubah kata sandi, dan keluar | Usulan bentuknya di bagian "Usulan REST API" |
| 8 | 10 | "Token memiliki masa berlaku", tetapi belum diatur apa yang terjadi pada token saat keluar dan setelah kata sandi diubah | Keluar mencabut token yang sedang dipakai. Ubah kata sandi mencabut token lain milik pengguna itu, kecuali token di HP yang sedang dipakai |
| 9 | 10 | "Percobaan masuk dibatasi", tetapi tebakan kata sandi lama di Ubah Kata Sandi tidak disebut. HP yang tertinggal dalam keadaan masuk bisa dipakai menebak | Batas yang sama berlaku untuk Ubah Kata Sandi. Ini tugas backend |
| 10 | 7.7 dan 8 | Isi Tentang disimpan di satu kolom `pengaturan_aplikasi.tentang`, tetapi bentuk isinya belum ditentukan | Teks biasa, paragraf dipisah satu baris kosong. Tanpa format khusus, agar admin tidak perlu belajar format dan aplikasi tidak perlu package baru |
| 11 | 7.7 | Versi aplikasi tidak disebut di mana pun | Versi ditampilkan di Tentang, diambil dari `pubspec.yaml`. Versi bukan konten dinamis, karena menggambarkan APK yang terpasang |

### Kode hasil Tahap 6

| No | Hal | Masalah | Usulan |
|---|---|---|---|
| 12 | `halaman_profil.dart` | Judul "Profil Saya" (desain: "Profil"), lingkaran foto ungu (desain: abu-abu), Keluar di kartu sendiri, dan ada kalimat "dibuat pada tahap berikutnya" | Disamakan dengan desain 14, kecuali panah kembali |
| 13 | `KerangkaUtama` | Data `Pengguna` diambil dari argumen rute dan tidak pernah berubah. Setelah nama diubah, Beranda tetap menulis "Halo, nama lama!" | Disimpan sebagai keadaan di `KerangkaUtama` dan diganti saat Edit Profil berhasil |
| 14 | `LayananAkun` | Belum ada fungsi ubah nama dan ubah kata sandi, serta alasan gagal "kata sandi lama salah" | Ditambah, lihat "Antarmuka layanan" |
| 15 | `LayananAkunContoh` | Data `Pengguna` di dalam akun tidak bisa diganti | Dibuat bisa diganti. Data analisis contoh dikaitkan lewat **email** (`penggunaAktif()?.email`), jadi analisis tetap milik akun yang sama setelah nama diubah |
| 16 | `KontenBawaan` | Belum ada isi Tentang | Ditambah, lihat "Tentang Aplikasi" |
| 17 | Versi | Hanya tertulis di `pubspec.yaml` (`0.1.0+1`). Aplikasi tidak dapat membacanya tanpa package | Lihat usulan 9 |
| 18 | `pubspec.yaml` | `description` masih "A new Flutter project.", sisa templat | Diganti "Aplikasi Android ReviewInsight." |
| 19 | README yang terlewat di Tahap 6 | `mobile/README.md` masih menulis "Halaman unggah dan Status Proses masih berupa penanda". README utama bagian Tentang Project masih menulis aplikasi baru sampai Beranda dan Daftar Analisis | Kelalaian saya di Tahap 6. Diperbaiki di tahap ini |
| 20 | Onboarding 1 | Judulnya "Analisis Ulasan dengan AI", padahal hasil unggahan saat ini ditebak dari daftar kata | Tidak diubah, karena menggambarkan tujuan produk (desain 02). Kotak "Mode contoh" di Tentang menjelaskan keadaan sebenarnya (usulan 8) |

## Profil

Disamakan dengan desain 14.

```text
┌────────────────────────────────┐
│             Profil             │
│                                │
│            ( orang )           │  lingkaran abu-abu
│         Pengguna Demo          │
│        demo@contoh.com         │
│ ┌────────────────────────────┐ │
│ │ [orang]   Edit Profil      │ │
│ ├────────────────────────────┤ │
│ │ [gembok]  Ubah Kata Sandi  │ │
│ ├────────────────────────────┤ │
│ │ [i]       Tentang Aplikasi │ │
│ ├────────────────────────────┤ │
│ │ [keluar]  Keluar           │ │  merah
│ └────────────────────────────┘ │
├────────────────────────────────┤
│  Beranda  Analisis  Topik  Profil │
└────────────────────────────────┘
```

Setiap baris setinggi minimal 56 piksel dan dibacakan pembaca layar sebagai tombol. Nama dan email yang panjang turun baris, tidak terpotong.

## Edit Profil

```text
←
            Edit Profil
     Nama tampil di Beranda dan Profil.

  Nama lengkap
  [ Pengguna Demo                    ]

  Email
  [ demo@contoh.com                  ]   abu-abu, tidak bisa diisi
  Email dipakai untuk masuk dan menerima kode atur ulang
  kata sandi, sehingga tidak dapat diubah.

  [             Simpan               ]
```

### Hanya nama yang bisa diubah

Usulan saya: **hanya nama**. Alasannya:

- **Email adalah identitas untuk masuk.** PRD 7.1 memakai email untuk Masuk dan mewajibkannya unik. Kode atur ulang kata sandi juga dikirim ke email itu dan disimpan menurut email (tabel `kode_atur_ulang`).
- **Mengganti email butuh pembuktian.** Jika alamat baru salah ketik, pemilik akun tidak bisa masuk dan tidak bisa memulihkan kata sandi. Jika HP dipinjam orang lain, akun bisa dipindahkan ke email orang itu. Cara amannya adalah mengirim kode ke email baru sebelum diganti, dan alur itu tidak ada di PRD.
- **Akun Google.** Untuk akun Google, email berasal dari Google (7.1). Jika email diubah di aplikasi, email akun tidak lagi sama dengan email Google-nya.
- **Foto profil tidak ada di PRD.** Tabel `pengguna` tidak punya kolom foto, desain hanya memakai gambar orang umum, dan mengunggah foto butuh package pemilih gambar serta tempat penyimpanan di server.
- **Nama aman diubah.** Kolom `nama` sudah ada, hanya dipakai untuk sapaan di Beranda dan Profil, dan tidak dipakai untuk masuk atau memilih data.

Aturan nama:

- Wajib diisi. Spasi di awal dan akhir dibuang.
- Paling banyak 100 karakter, dihitung per karakter Unicode seperti nama analisis. Aturan yang sama dipasang di Daftar.
- Jika nama tidak berubah, tombol Simpan langsung kembali ke Profil tanpa mengirim apa pun.
- Setelah berhasil, halaman kembali ke Profil dengan pesan "Nama berhasil diubah." Profil dan Beranda langsung menampilkan nama baru.

## Ubah Kata Sandi

```text
←
          Ubah Kata Sandi
  Masukkan kata sandi lama, lalu buat kata sandi baru.

  Kata sandi lama
  [ ••••••••                    (mata) ]
  Kata sandi baru
  [                             (mata) ]
  Minimal 8 karakter.
  Konfirmasi kata sandi baru
  [                             (mata) ]

  [             Simpan               ]
```

Aturan:

| Kolom | Diperiksa di HP | Diperiksa server |
|---|---|---|
| Kata sandi lama | Wajib diisi | Harus benar. Jika salah: "Kata sandi lama salah." di bawah kolomnya |
| Kata sandi baru | Minimal 8 karakter, dan harus berbeda dari kata sandi lama | Minimal 8 karakter |
| Konfirmasi | Sama dengan kata sandi baru | Tidak dikirim |

Pesan "Kata sandi lama salah." boleh menunjuk kolomnya. Di halaman Masuk pesan sengaja dibuat samar ("Email atau kata sandi salah.") agar orang lain tidak bisa menebak email siapa yang terdaftar. Di sini pengguna sudah masuk dan emailnya sudah diketahui, jadi tidak ada yang bisa ditebak.

Setelah berhasil, pengguna tetap masuk dan kembali ke Profil dengan pesan "Kata sandi berhasil diubah." Halaman ini tidak memberi tautan "Lupa kata sandi?". Pengguna yang lupa kata sandi lamanya dapat keluar, lalu memakai Lupa Kata Sandi di halaman Masuk.

Kata sandi tetap tidak disimpan di HP dan tidak ditulis ke log. Presenter formulir yang sudah ada hanya mencatat jenis gangguan, bukan isinya. Kolom kata sandi memakai petunjuk isi otomatis `password` untuk yang lama dan `newPassword` untuk yang baru, sehingga pengelola kata sandi di HP dapat menawarkan pembaruan.

Akun Google tidak perlu perlakuan khusus. Menurut PRD 7.1, pengguna Google membuat kata sandi saat pertama masuk, jadi setiap akun punya kata sandi lama.

## Tentang Aplikasi

```text
←        Tentang Aplikasi

              [logo]
           ReviewInsight
       Analisis Ulasan Aplikasi
      Mobile Berbahasa Indonesia
          Versi 0.1.0 (1)

  ┌ Mode contoh ─────────────────────┐   hanya selama layanan contoh dipakai
  │ Aplikasi ini belum terhubung ke  │
  │ server. ...                      │
  └──────────────────────────────────┘

  (paragraf isi Tentang)

  Hasil prediksi AI dapat keliru. Teks asli setiap
  ulasan selalu dapat dibuka untuk diperiksa.

  [       Lisensi open source       ]
```

Halaman ini terdiri dari dua jenis isi:

- **Isi yang nanti diambil dari server** (PRD 7.7): nama, tagline, logo, dan isi Tentang. Untuk sekarang diambil dari `KontenBawaan`, dan tetap dipakai sebagai cadangan saat server tidak dapat dihubungi.
- **Isi tetap yang tidak diubah admin:** versi, catatan bahwa hasil AI dapat keliru (diwajibkan PRD 9, memakai widget `CatatanAi` yang sudah ada), dan tombol lisensi.

### Isi Tentang yang diusulkan

Setiap kalimat di bawah dapat dibuktikan dari kode, pengujian, atau README:

> ReviewInsight membantu Anda memahami kumpulan ulasan aplikasi mobile berbahasa Indonesia. Anda mengunggah file CSV berisi ulasan, lalu setiap ulasan diberi label sentimen positif, netral, atau negatif. Ulasan negatif dikelompokkan menjadi topik keluhan.
>
> File CSV wajib memiliki kolom ulasan. Kolom rating (angka 1 sampai 5) dan tanggal (YYYY-MM-DD) boleh disertakan. Ukuran file paling besar 5 MB dan paling banyak 5.000 baris.
>
> Persentase topik dihitung dari jumlah ulasan negatif, bukan dari seluruh ulasan.
>
> Ulasan tidak diambil otomatis dari Google Play Store. Analisis hanya ditujukan untuk ulasan berbahasa Indonesia.
>
> Dari file, hanya teks ulasan, rating, dan tanggal yang dibaca. Kolom lain, termasuk nama penulis ulasan, tidak disimpan. Kata sandi Anda tidak disimpan di HP. Email disimpan di HP hanya jika Anda memilih "Ingat saya".
>
> ReviewInsight dikembangkan oleh Ilham Firmansyah sebagai tugas akhir mata kuliah Pemrograman Mobile (CIE 511), Program Studi Teknik Informatika, Fakultas Ilmu Komputer, Universitas Esa Unggul.

| Kalimat | Buktinya |
|---|---|
| Kolom ulasan wajib, rating 1–5, tanggal YYYY-MM-DD, 5 MB, 5.000 baris | PRD 7.2 dan pengujian `pemeriksa_berkas_test.dart` |
| Persentase topik dari ulasan negatif | Aturan di CLAUDE.md, PRD 7.4, dan pengujian persentase |
| Tidak diambil dari Google Play, hanya bahasa Indonesia | PRD 5.3, judul PRD, dan bagian "Batasan Sistem" di README utama |
| Kolom lain dan nama penulis tidak disimpan | PRD 10 dan pengujian "kolom lain diabaikan dan tidak ikut disimpan" |
| Kata sandi tidak disimpan, email hanya jika "Ingat saya" | `penyimpanan_email.dart` hanya punya satu kunci, yaitu email, dan data `Pengguna` tidak punya kolom kata sandi |
| Pengembang dan mata kuliah | Bagian "Informasi Project" di README utama |

Yang **sengaja tidak dimuat**, karena belum bisa dibuktikan atau tidak perlu:

- Angka akurasi dan nama model, misalnya IndoBERT. Menurut PRD 9, model final baru ditetapkan setelah eksperimen.
- Klaim keamanan seperti "data aman" atau "terenkripsi HTTPS". Backend belum ada.
- Jumlah pengguna, unduhan, atau ulasan yang sudah dianalisis.
- NIM dan nama dosen pembimbing. Tidak dibutuhkan pengguna aplikasi, dan NIM adalah data pribadi.
- Tautan repository GitHub dan alamat kontak. Membuka tautan butuh package `url_launcher`, dan belum pasti repository-nya terbuka untuk umum.

### Kotak "Mode contoh"

Selama layanan contoh dipakai, Tentang menampilkan:

> **Mode contoh.** Aplikasi ini belum terhubung ke server. Akun dan analisis baru hanya tersimpan selama aplikasi terbuka. Sentimen dan topik dari file unggahan ditebak dari daftar kata, bukan oleh AI.

Kotak ini muncul jika layanan akun memakai penanda `PunyaModeContoh`, sama seperti kotak kode di Lupa Kata Sandi. Saat layanan REST API dipasang, kotak ini hilang sendiri. Kekurangannya: jika layanan akun sudah memakai API tetapi layanan analisis masih contoh, kotak ini sudah hilang. Menurut komentar di `main.dart`, keduanya diganti bersamaan.

### Versi dan lisensi

- **Versi** ditulis sebagai konstanta di `lib/aplikasi/versi_aplikasi.dart`, misalnya `0.1.0 (1)`. Satu pengujian membaca `pubspec.yaml` dan gagal jika keduanya berbeda, sehingga lupa mengganti salah satunya langsung ketahuan. Cara ini tidak memerlukan package `package_info_plus`.
- **Lisensi open source** memakai `showLicensePage` bawaan Flutter. Halaman ini otomatis memuat lisensi Flutter, `file_selector`, `shared_preferences`, dan font Inter yang sudah didaftarkan `lisensi_font.dart`.

## Keluar

```text
┌──────────────────────────────────┐
│ Keluar dari akun?                │
│                                  │
│ Untuk membuka analisis lagi,     │
│ Anda perlu masuk dengan email    │
│ dan kata sandi.                  │
│                                  │
│              Batal     Keluar    │
└──────────────────────────────────┘
```

- Keluar meminta konfirmasi dulu, dengan cara yang sama seperti Hapus analisis (`konfirmasiHapus`). Alasannya, baris Keluar berada tepat di bawah Tentang Aplikasi, dan salah tekan membuat pengguna harus mengetik kata sandi lagi.
- Setelah Keluar ditekan, langkahnya tetap seperti sekarang: sesi diakhiri, semua halaman ditutup, lalu halaman Masuk dibuka. Gangguan jaringan tidak menahan pengguna di dalam akun.
- Email "Ingat saya" **tidak** dihapus saat keluar, karena gunanya memang untuk mengisi email pada saat masuk berikutnya.

## Antarmuka layanan

Kedua fungsi baru tidak menerima email. Server mengenali pengguna dari tokennya, sama seperti fungsi analisis.

```dart
enum JenisGagalAkun {
  // ...yang sudah ada...

  /// Kata sandi lama yang dimasukkan di Ubah Kata Sandi salah.
  sandiLamaSalah,
}

abstract interface class LayananAkun {
  // ...fungsi yang sudah ada...

  /// Mengganti nama pengguna yang sedang masuk. Mengembalikan data terbaru.
  Future<Pengguna> ubahNama(String nama);

  /// Mengganti kata sandi pengguna yang sedang masuk.
  ///
  /// Melempar GagalAkun(sandiLamaSalah) jika [sandiLama] tidak cocok.
  Future<void> ubahSandi({
    required String sandiLama,
    required String sandiBaru,
  });
}
```

`KolomAkun` mendapat `sandiLama`, diletakkan sebelum `sandi`, agar halaman tetap menggulir ke kolom salah yang paling atas.

### Usulan REST API

Belum ada di PRD 5.5.1:

```text
PATCH /api/v1/profile              { "nama": "Ilham" }
  200  { "nama": "Ilham", "email": "ilham@contoh.com" }
  422  { "kolom": "nama", "pesan": "Nama lengkap paling banyak 100 karakter." }

PUT   /api/v1/profile/password     { "sandi_lama": "...", "sandi_baru": "..." }
  204  token lain milik pengguna ini dicabut
  422  { "kolom": "sandi_lama", "pesan": "Kata sandi lama salah." }
  429  terlalu banyak percobaan

POST  /api/v1/auth/logout
  204  token yang sedang dipakai dicabut
```

Kata sandi hanya dikirim lewat HTTPS dan tidak boleh ditulis ke log server.

## Susunan kode

```text
lib/fitur/profil/
  presenter/
    presenter_profil.dart              UBAH   konfirmasi sebelum keluar
    presenter_edit_profil.dart         BARU
    presenter_ubah_sandi.dart          BARU
  tampilan/
    kontrak_profil.dart                UBAH   perintah untuk ketiga halaman
    halaman_profil.dart                UBAH   sesuai desain 14
    menu_profil.dart                   BARU   kartu berisi empat baris
    halaman_edit_profil.dart           BARU
    halaman_ubah_sandi.dart            BARU
    halaman_tentang.dart               BARU
lib/fitur/akun/model/
  layanan_akun.dart                    UBAH   ubahNama(), ubahSandi(), sandiLamaSalah
  layanan_akun_contoh.dart             UBAH   pelaksana kedua fungsi itu
  validasi_akun.dart                   UBAH   batas nama, kolom sandiLama, sandi baru harus beda
lib/fitur/akun/presenter/
  presenter_formulir.dart              UBAH   pesan "Kata sandi lama salah."
lib/aplikasi/
  konten_bawaan.dart                   UBAH   isi Tentang
  versi_aplikasi.dart                  BARU   versi yang dicocokkan dengan pubspec.yaml
  rute.dart                            UBAH   editProfil, ubahSandi, tentang
  aplikasi.dart                        UBAH   ketiga rute baru
  kerangka_utama.dart                  UBAH   pengguna disimpan sebagai keadaan
pubspec.yaml                           UBAH   description saja, tanpa package baru
test/bantuan_uji.dart                  UBAH   LayananAkunPalsu mendapat dua fungsi baru
```

Ketiga halaman baru diletakkan di `fitur/profil/`, karena sitemap 6.1 mengelompokkannya di bawah Profil dan semuanya dibuka dari sana. Formulirnya memakai ulang dasar formulir dari `fitur/akun/` (pencegahan ketukan ganda, penanganan gangguan, dan penggulir ke kolom salah), sehingga tidak ditulis dua kali. Tentang tidak diberi presenter, karena isinya tetap dan tidak ada yang perlu diputuskan.

Folder `fitur/profil/model/` tetap tidak dibuat. Data pengguna dan layanannya masih milik fitur akun.

## Usulan yang perlu disetujui

1. **Edit Profil hanya mengubah nama.** Alasannya di bagian "Hanya nama yang bisa diubah". Email ditampilkan tetapi tidak bisa diisi.
2. **Batas nama 100 karakter**, berlaku juga untuk Daftar.
3. **Ubah Kata Sandi:** kata sandi lama wajib benar, kata sandi baru minimal 8 karakter dan berbeda dari yang lama, ada konfirmasi, pengguna tetap masuk setelah berhasil, dan tanpa tautan Lupa Kata Sandi.
4. **Pesan "Kata sandi lama salah."** ditampilkan di bawah kolomnya, tidak disamarkan seperti di Masuk.
5. **Keluar dengan konfirmasi.** Email "Ingat saya" tidak dihapus. Pilihan lain: langsung keluar tanpa pertanyaan seperti sekarang.
6. **Profil mengikuti desain 14**, kecuali panah kembali. Judulnya menjadi "Profil".
7. **Isi Tentang** seperti teks di atas, termasuk daftar yang sengaja tidak dimuat.
8. **Kotak "Mode contoh"** di Tentang selama layanan contoh dipakai. Pilihan lain: tidak ditampilkan.
9. **Versi** dari konstanta yang dijaga pengujian, dan **lisensi** dari `showLicensePage`. Tidak ada package baru.
10. **Usulan REST API dan aturan token** di atas, untuk Anda tambahkan ke PRD jika setuju.
11. **Halaman baru diletakkan di `fitur/profil/`.**
12. **README yang terlewat di Tahap 6** diperbaiki bersama tahap ini.

## Daftar pengujian

Ditulis sebelum kodenya.

**Validasi**

- Nama 100 karakter diterima dan 101 ditolak, termasuk nama dengan emoji yang dihitung satu karakter. Spasi di ujung tidak ikut dihitung. Daftar menolak nama 101 karakter.
- Kata sandi baru 7 karakter ditolak, 8 diterima, dan yang sama dengan kata sandi lama ditolak.

**Layanan contoh**

- Ubah nama: nama berganti, masuk lagi memakai nama baru, dan analisis tetap milik akun yang sama.
- Ubah kata sandi: kata sandi lama salah ditolak dan kata sandi tidak berubah. Jika benar, masuk dengan kata sandi baru berhasil dan dengan kata sandi lama gagal.

**Presenter**

- Edit Profil: nama kosong, terlalu panjang, tidak berubah (tidak mengirim apa pun), ketukan ganda, gangguan (isian tetap ada), dan berhasil (kembali membawa data baru).
- Ubah Kata Sandi: kata sandi lama kosong, baru terlalu pendek, baru sama dengan lama, konfirmasi berbeda, kata sandi lama salah, gangguan, berhasil, dan kata sandi tidak muncul di log.
- Profil: Keluar meminta konfirmasi, Batal tidak mengakhiri sesi, tetap keluar saat gangguan, dan ketukan ganda hanya keluar satu kali.

**Alur layar**

- Profil, Edit Profil, ganti nama, lalu kembali. Profil dan Beranda menampilkan nama baru.
- Ubah Kata Sandi, keluar, lalu masuk dengan kata sandi baru berhasil dan dengan kata sandi lama ditolak.
- Tentang menampilkan versi yang sama dengan `pubspec.yaml`, kotak Mode contoh tampil dengan layanan contoh dan tidak tampil dengan layanan tiruan pengujian, dan tombol lisensi membuka halaman lisensi.
- Semua halaman baru dapat dipakai di layar 320 x 568, layar mendatar, huruf 2x, dan saat keyboard terbuka.

Pengujian lama yang menekan Keluar disesuaikan agar juga menekan Keluar di dialog. Setelah itu dijalankan `flutter analyze`, `flutter test`, build APK, uji dengan merusak kode secara sengaja, dan pemeriksaan komentar serta tautan README.

## File yang dibuat/diubah

Pada tahap rencana ini hanya laporan ini yang dibuat.

Saat dikerjakan:

- **README diperbarui:** `lib/fitur/profil/` beserta `presenter/` dan `tampilan/`, `lib/fitur/akun/model/`, `lib/fitur/akun/presenter/`, `lib/fitur/`, `lib/aplikasi/`, `lib/`, `test/`, `mobile/`, dan README utama. Isinya menjelaskan mengapa email tidak bisa diubah, cara hasil Edit Profil dikirim balik ke Profil lewat `Navigator.pop`, cara versi dijaga pengujian, dan bentuk isi Tentang.
- **Laporan hasil:** `016-profil.md`.

## Cara menjalankan

Belum ada yang dapat dijalankan pada tahap rencana.

## Hasil pengujian

Belum ada pengujian. Yang sudah diperiksa:

- `git status` bersih pada commit `bbf5541`.
- Teks PRD 1.6 (36 halaman) dibaca dengan pypdf untuk mencari aturan profil, kata sandi, Tentang, dan token.
- Data analisis contoh dipilih menurut email pengguna, bukan nama, sehingga mengganti nama tidak memindahkan analisis.

## Kendala

- Tidak ada desain untuk Edit Profil, Ubah Kata Sandi, Tentang Aplikasi, dan dialog Keluar. Bentuknya mengikuti gaya halaman yang sudah ada.
- Layanan contoh tidak bisa membuktikan aturan backend seperti pencabutan token dan pembatasan percobaan. Aturan itu baru bisa diuji saat backend dibuat.
- Aplikasi belum punya penanganan sesi yang berakhir (jawaban 401 dari server). Hal ini berlaku untuk semua halaman, bukan hanya Profil, sehingga dicatat untuk tahap backend.
- Dua README tidak diperbarui di Tahap 6 (ketidakcocokan nomor 19).

## Langkah berikutnya

Menunggu persetujuan, terutama untuk kedua belas usulan di atas. Usulan 1, 5, 7, dan 8 paling mungkin ingin Anda ubah.
