# Laporan 016: Profil, Edit Profil, Ubah Kata Sandi, Tentang Aplikasi, dan Keluar

Tanggal: 22 Desember 2026

Status: **Selesai dan lolos pengujian otomatis. Belum dicoba di HP. Belum di-commit.**

## Yang dikerjakan

Mobile Tahap 7 dikerjakan sesuai rencana [015](015-rencana-profil.md), dengan enam penyesuaian dari persetujuan Anda:

| No | Penyesuaian | Pelaksanaannya | Pengujiannya |
|---|---|---|---|
| 1 | Kotak "Mode contoh" hanya muncul saat layanan contoh dipakai | Tentang menerima dua tanda, `akunContoh` dan `analisisContoh`. Nilainya diperiksa di `aplikasi.dart`: apakah layanan akun memakai penanda `PunyaModeContoh`, dan apakah layanan analisis memakai `PunyaDataContoh`. Setiap tanda menambah satu kalimat. Jika keduanya mati, kotak tidak tampil | Tiga pengujian di `alur_profil_test.dart`: dengan layanan contoh, dengan layanan tiruan API, dan campuran (akun API, analisis contoh) |
| 2 | Teks Tentang di satu tempat | Isi yang nanti diambil dari server ada di `KontenBawaan.tentang`. Teks yang tidak diubah admin ada di `TeksTetapTentang`. Keduanya di [`konten_bawaan.dart`](../../mobile/lib/aplikasi/konten_bawaan.dart) | Teks lengkap dan bukti tiap kalimat ada di bagian "Isi Tentang beserta buktinya" |
| 3 | Nama baru langsung terlihat | `KerangkaUtama` menyimpan data pengguna sebagai keadaan. Edit Profil mengembalikan data baru lewat `Navigator.pop`, lalu Profil memberi tahu `KerangkaUtama`, yang menggambar ulang Beranda dan Profil | "nama baru langsung tampil di Profil dan Beranda" dan "Profil melaporkan nama baru, Beranda langsung berubah" |
| 4 | Tetap masuk setelah kata sandi diubah | `LayananAkunContoh.ubahSandi()` hanya mengganti kata sandi, tanpa mengakhiri sesi | Pengujian layanan "pengguna tetap masuk setelah kata sandi diubah" dan pengujian layar "kata sandi lama salah ditandai, lalu berhasil dan tetap masuk" |
| 5 | Perbaikan README | `mobile/README.md` dan README utama tidak lagi menulis unggah sebagai penanda atau Profil yang baru berisi tombol Keluar | Diperiksa dengan membaca ulang |
| 6 | Akun Google dan kata sandi | Ditambahkan ke daftar ketidakcocokan sebagai nomor 21 | - |

Usulan endpoint hanya ditulis di laporan ini. PRD tidak diubah.

## Cara kerjanya

Bagian ini menjelaskan tiga cara yang dipakai di tahap ini. Ketiganya sudah dipakai di tahap sebelumnya, jadi tidak ada pola baru.

### Halaman mengembalikan hasil

Edit Profil dan Ubah Kata Sandi dibuka dengan `pushNamed`, lalu ditutup dengan `Navigator.pop` sambil membawa hasil. Halaman yang membukanya menunggu hasil itu dengan `await`:

```dart
// halaman_profil.dart
final baru = await Navigator.pushNamed(
  context,
  Rute.editProfil,
  arguments: widget.pengguna,
) as Pengguna?;
if (baru == null || !mounted) return; // batal, atau nama tidak berubah
widget.saatPenggunaBerubah(baru);
_tampilkanPesan('Nama berhasil diubah.');
```

Ini cara yang sama seperti Daftar dan Lupa Kata Sandi mengembalikan email ke halaman Masuk. Ubah Kata Sandi cukup mengembalikan `true`, karena tidak ada data baru yang perlu ditampilkan.

### Keadaan diangkat ke atas

Beranda dan Profil sama-sama menampilkan nama, tetapi letaknya di dua tab yang berbeda. Agar keduanya selalu sama, data pengguna disimpan oleh induk keduanya, yaitu `KerangkaUtama`:

```dart
// kerangka_utama.dart
late Pengguna _pengguna = widget.pengguna;
...
saatPenggunaBerubah: (baru) => setState(() => _pengguna = baru),
```

`setState` memberi tahu Flutter bahwa `_pengguna` berubah, sehingga kedua tab digambar ulang dengan nama baru. Cara ini dinamakan *lifting state up*. Tidak perlu package pengelola keadaan karena hanya satu nilai yang dibagi.

### Penanda layanan contoh

Layanan contoh memakai penanda kosong (`PunyaModeContoh`, `PunyaDataContoh`). Halaman cukup bertanya "apakah layanan ini contoh?" dengan `is`. Saat layanan REST API dipasang di `main.dart`, layanan itu tidak memakai penanda, sehingga kotak Mode contoh hilang sendiri tanpa ada kode yang perlu dihapus.

## Isi Tentang beserta buktinya

### Isi yang nanti diambil dari server (`KontenBawaan.tentang`)

> ReviewInsight membantu Anda memahami kumpulan ulasan aplikasi mobile berbahasa Indonesia. Anda mengunggah file CSV berisi ulasan, lalu setiap ulasan diberi label sentimen positif, netral, atau negatif. Ulasan negatif dikelompokkan menjadi topik keluhan jika jumlahnya minimal 20.
>
> File CSV wajib memiliki kolom ulasan. Kolom rating (angka 1 sampai 5) dan tanggal (YYYY-MM-DD) boleh disertakan. Ukuran file paling besar 5 MB dengan paling banyak 5.000 baris data.
>
> Persentase topik dihitung dari jumlah ulasan negatif, bukan dari seluruh ulasan.
>
> Ulasan tidak diambil otomatis dari Google Play Store. Analisis hanya ditujukan untuk ulasan berbahasa Indonesia.
>
> Dari file, hanya teks ulasan, rating, dan tanggal yang dipakai. Kolom lain, termasuk nama penulis ulasan, tidak disimpan. Aplikasi ini tidak menyimpan kata sandi Anda. Email disimpan di HP hanya jika Anda memilih "Ingat saya".
>
> ReviewInsight dikembangkan oleh Ilham Firmansyah sebagai tugas akhir mata kuliah Pemrograman Mobile (CIE 511), Program Studi Teknik Informatika, Fakultas Ilmu Komputer, Universitas Esa Unggul.

| No | Kalimat | Bukti |
|---|---|---|
| 1 | Membantu memahami ulasan aplikasi mobile berbahasa Indonesia | Judul PRD dan PRD 1.4 ("memahami kumpulan ulasan aplikasi berbahasa Indonesia") |
| 2 | Mengunggah CSV, lalu setiap ulasan diberi label positif, netral, atau negatif | PRD 7.2 dan 7.3. Di aplikasi: Unggah Dataset dan `unggahan_contoh_test.dart` |
| 3 | Ulasan negatif dikelompokkan jika minimal 20 | PRD 7.4 ("Jika ulasan negatif kurang dari 20, topik tidak dibentuk"). Di kode: `TopikKeluhan.batasMinimal = 20`. Pengujian: "topik tidak dibentuk jika ulasan negatif kurang dari 20" |
| 4 | Kolom ulasan wajib, rating 1 sampai 5, tanggal YYYY-MM-DD | Tabel kolom CSV di PRD 7.2 dan `pemeriksa_berkas_test.dart` |
| 5 | Paling besar 5 MB dengan paling banyak 5.000 baris data | PRD 7.2 (5.242.880 byte; baris dihitung tanpa judul). Pengujian: "tepat 5.242.880 byte diterima" dan "tepat 5.000 baris diterima" |
| 6 | Persentase topik dari ulasan negatif | PRD 7.4, aturan di CLAUDE.md, dan pengujian "tab Topik menghitung dari ulasan negatif" |
| 7 | Tidak diambil otomatis dari Google Play Store | PRD 5.3 ("MVP tidak mensyaratkan pengambilan ulasan otomatis ... dari Google Play Store") dan "Batasan Sistem" di README utama |
| 8 | Hanya untuk ulasan berbahasa Indonesia | Judul PRD dan "Batasan Sistem" di README utama |
| 9 | Dari file hanya teks, rating, dan tanggal yang dipakai; kolom lain dan nama penulis tidak disimpan | PRD 10 ("Nama penulis ulasan tidak disimpan"). Pengujian: "kolom lain diabaikan dan tidak ikut disimpan" |
| 10 | Aplikasi tidak menyimpan kata sandi | `Pengguna` hanya berisi nama dan email. Penyimpanan di HP hanya dipakai untuk status onboarding dan email "Ingat saya". Lihat catatan di bawah tabel |
| 11 | Email disimpan di HP hanya jika memilih "Ingat saya" | `penyimpanan_email.dart` hanya punya kunci `email_diingat`, dan pengujian `penyimpanan_email_test.dart` |
| 12 | Pengembang, mata kuliah, program studi, fakultas, universitas | Bagian "Informasi Project" di README utama |

Catatan untuk kalimat 10: selama mode contoh, tiruan server (`LayananAkunContoh`) memegang kata sandi akun di memori sampai aplikasi ditutup, sama seperti server sungguhan yang memegang akun. Kata sandi itu tidak ditulis ke penyimpanan HP. Kotak Mode contoh menyebut hal ini ("kata sandi yang diubah hanya tersimpan selama aplikasi terbuka").

### Kotak Mode contoh (`TeksTetapTentang`)

Kotak diawali "Mode contoh.", lalu diikuti kalimat sesuai layanan yang masih contoh:

| Muncul jika | Kalimat | Bukti |
|---|---|---|
| Layanan akun contoh | Akun baru, nama, dan kata sandi yang diubah hanya tersimpan selama aplikasi terbuka. | `LayananAkunContoh` menyimpan akun di `Map` biasa, tanpa penyimpanan |
| Layanan akun contoh | Kode atur ulang kata sandi tidak dikirim ke email, tetapi ditampilkan di layar. | Kotak kode di Lupa Kata Sandi (penanda `PunyaModeContoh`) dan pengujian "mode contoh tidak muncul saat memakai layanan API" |
| Layanan analisis contoh | Analisis yang tampil saat pertama masuk adalah data karangan. | Komentar pembuka `data_contoh.dart`: "karangan, bukan data atau penilaian sungguhan" |
| Layanan analisis contoh | Saat aplikasi dibuka ulang, analisis baru hilang dan analisis yang dihapus muncul lagi. | Komentar `LayananAnalisisContoh`: "Analisis yang dihapus muncul lagi setelah aplikasi dibuka ulang" dan unggahan "juga hilang" |
| Layanan analisis contoh | Sentimen dan topik dari file unggahan ditebak dari daftar kata, bukan oleh AI. | `pengolah_contoh.dart` menebak dari daftar kata |

### Catatan AI (tetap)

> Hasil prediksi AI dapat keliru. Teks asli setiap ulasan selalu dapat dibuka untuk diperiksa.

Kalimat pertama berasal dari widget `CatatanAi` yang sudah ada (PRD 9). Kalimat kedua benar karena kartu ulasan yang memotong teks panjang selalu bisa dibuka menjadi Detail Ulasan, yang menampilkan teksnya utuh (grup pengujian "detail ulasan" di `alur_ulasan_test.dart`).

### Perubahan kalimat dibanding rencana 015

| Rencana 015 | Sekarang | Alasan |
|---|---|---|
| "Ulasan negatif dikelompokkan menjadi topik keluhan." | ditambah "jika jumlahnya minimal 20" | Tanpa syarat ini, pengguna yang negatifnya 15 akan mengira ada yang rusak |
| "paling banyak 5.000 baris" | "5.000 baris data" | PRD 7.2 menghitung baris tanpa judul |
| "hanya ... yang dibaca" | "yang dipakai" | Pembaca CSV tetap membaca semua kolom untuk mencari kolom ulasan. Yang benar, kolom lain tidak dipakai |
| "Kata sandi Anda tidak disimpan di HP." | "Aplikasi ini tidak menyimpan kata sandi Anda." | Pengelola kata sandi bawaan Android bisa menyimpan kata sandi jika pengguna memilihnya. Yang dapat dibuktikan hanya bahwa ReviewInsight sendiri tidak menyimpannya |
| Satu kalimat Mode contoh tetap | Dua kelompok kalimat, satu per layanan | Penyesuaian 1. Jika hanya layanan akun yang sudah memakai API, kalimat analisis tetap muncul |

Yang **sengaja tidak dimuat** sama dengan rencana 015: angka akurasi dan nama model, klaim keamanan, jumlah pengguna, NIM dan nama dosen, serta tautan repository.

## Ketidakcocokan

Daftar dari rencana 015, dengan keadaannya sekarang:

| No | Hal | Keadaan |
|---|---|---|
| 1 | Edit Profil, Ubah Kata Sandi, dan Tentang tidak punya desain | Dibuat mengikuti gaya formulir akun. Email yang tidak bisa diubah meniru desain 21 |
| 2 | Panah kembali di desain 14 | Tidak dipakai, sama seperti tab lain |
| 3 | Keluar ditulis sebagai halaman di PRD 6.1 | Dibuat sebagai aksi dengan konfirmasi |
| 4 | PRD 7.1 tidak punya baris Edit Profil | **Masih terbuka.** Usulan baris ada di rencana 015 |
| 5 | PRD 7.1 tidak membatasi panjang nama | **Masih terbuka di PRD.** Aplikasi memakai batas 100 karakter, juga di Daftar |
| 6 | PRD 7.1 Ubah kata sandi kurang rinci | **Masih terbuka di PRD.** Aplikasi memakai: minimal 8 karakter, ada konfirmasi, harus berbeda dari yang lama |
| 7 | PRD 5.5.1 tidak punya endpoint profil, ubah kata sandi, dan keluar | **Masih terbuka.** Lihat "Usulan REST API" |
| 8 | Nasib token saat keluar dan ubah kata sandi | **Masih terbuka.** Lihat "Usulan REST API" |
| 9 | Batas tebakan kata sandi lama | **Masih terbuka.** Tugas backend |
| 10 | Bentuk isi `pengaturan_aplikasi.tentang` | Aplikasi memakai teks biasa, paragraf dipisah satu baris kosong. **Perlu dicatat di PRD 8** jika setuju |
| 11 | Versi aplikasi tidak disebut | Ditampilkan di Tentang dari `versi_aplikasi.dart` |
| 12 | `halaman_profil.dart` tidak sesuai desain 14 | Diperbaiki |
| 13 | Nama di Beranda tidak ikut berubah | Diperbaiki (penyesuaian 3) |
| 14 | `LayananAkun` belum punya ubah nama dan ubah kata sandi | Ditambah |
| 15 | `Pengguna` di layanan contoh tidak bisa diganti | Diperbaiki. Analisis tetap dikaitkan lewat email |
| 16 | `KontenBawaan` belum punya isi Tentang | Ditambah |
| 17 | Versi hanya di `pubspec.yaml` | Diperbaiki tanpa package baru |
| 18 | `description` di `pubspec.yaml` sisa templat | Diganti "Aplikasi Android ReviewInsight." |
| 19 | README yang terlewat di Tahap 6 | Diperbaiki (penyesuaian 5) |
| 20 | Onboarding 1 menyebut AI | Tidak diubah. Kotak Mode contoh menjelaskan keadaan sebenarnya |
| 21 | **Baru: akun Google dan kata sandi** | Lihat di bawah |

### Nomor 21: akun Google dan Ubah Kata Sandi

Tabel `pengguna` (PRD 8) punya `hash_sandi` dan `id_google`. PRD 7.1 menulis: pengguna Google baru "melengkapi nama dan membuat kata sandi", dan kriteria penerimaan nomor 2 di PRD 11 mengujinya. Jadi menurut PRD, akun Google seharusnya juga punya kata sandi. Yang belum jelas:

- PRD 8 tidak menyebut apakah `hash_sandi` boleh kosong.
- PRD tidak menyebut apa yang terjadi jika pengguna Google menutup aplikasi sebelum membuat kata sandi. Jika akunnya sudah dibuat dengan `hash_sandi` kosong, Ubah Kata Sandi tidak bisa dipakai karena tidak ada kata sandi lama yang bisa dicocokkan.

Usulan:

1. Baris `pengguna` untuk akun Google baru dibuat setelah nama dan kata sandi diisi, sehingga `hash_sandi` selalu terisi (boleh ditulis `NOT NULL`).
2. Jika baris terpaksa dibuat lebih dulu, backend menolak semua permintaan selain "buat kata sandi" sampai `hash_sandi` terisi. Aplikasi lalu membuka halaman Buat Kata Sandi.
3. Pengguna Google yang lupa kata sandinya memakai Lupa Kata Sandi seperti akun biasa. Emailnya sudah diperiksa Google, jadi kodenya pasti sampai ke pemilik akun.

Dengan begitu, Ubah Kata Sandi berlaku sama untuk semua akun, dan halaman ini tidak perlu diubah.

## Tambahan di luar rencana

| Tambahan | Alasan |
|---|---|
| `JenisGagalAkun.belumMasuk`, dengan pesan "Sesi Anda sudah berakhir. Silakan keluar, lalu masuk lagi." | Ubah nama dan ubah kata sandi butuh sesi. Tanpa jenis ini, sesi yang hilang akan tampil sebagai gangguan biasa, padahal mencoba lagi tidak akan berhasil |
| `KolomIsian.hanyaDibaca` | Untuk kolom email di Edit Profil. Kolom diberi latar abu-abu agar terlihat tidak bisa diisi, tetapi tetap bisa dibaca dan disalin |
| `menu_profil.dart` (`KartuMenu`, `BarisMenu`) | Empat baris menu di desain 14 dan baris Lisensi di Tentang memakai bentuk yang sama |
| Warna `latarFoto` dan `gambarFoto` | Diambil dari lingkaran foto abu-abu di desain 14 |
| `keluarDariAkun()` di `bantuan_uji.dart` | Empat pengujian lama yang menekan Keluar perlu menyesuaikan diri dengan kotak konfirmasi. Langkahnya dikumpulkan di satu fungsi |

Tentang "menu bawah" pada penyesuaian 3: menu bawah hanya berisi ikon dan tulisan Beranda, Analisis, Topik, dan Profil, tanpa nama pengguna. Nama tampil di sapaan Beranda dan di tab Profil. Keduanya diuji.

## Usulan REST API

Hanya di laporan ini, belum ada di PRD 5.5.1:

```text
PATCH /api/v1/profile              { "nama": "Ilham" }
  200  { "nama": "Ilham", "email": "ilham@contoh.com" }
  422  { "kolom": "nama", "pesan": "Nama lengkap paling banyak 100 karakter." }

PUT   /api/v1/profile/password     { "sandi_lama": "...", "sandi_baru": "..." }
  204  token lain milik pengguna ini dicabut; token di HP ini tetap berlaku
  422  { "kolom": "sandi_lama", "pesan": "Kata sandi lama salah." }
  429  terlalu banyak percobaan

POST  /api/v1/auth/logout
  204  token yang sedang dipakai dicabut
```

- Server mengenali pengguna dari token, jadi email tidak dikirim.
- Kata sandi hanya dikirim lewat HTTPS dan tidak boleh ditulis ke log server.
- Jawaban 401 (token tidak berlaku) di ketiga endpoint di atas dan di endpoint lain belum ditangani aplikasi. Lihat "Kendala".

## Masuk dengan Google, atur ulang lewat email, dan nomor HP

Anda meminta tiga hal tambahan: masuk dengan Google yang benar-benar memakai akun Google, atur ulang kata sandi yang kodenya masuk ke email, dan mungkin nomor HP. Ketiganya **belum dikerjakan** di tahap ini, karena semuanya butuh backend dan dua di antaranya butuh keputusan Anda. Berikut pertimbangannya.

### Masuk dengan Google

- Sudah ada di PRD (PB-26 dan 7.1), dan tombolnya sudah tampil. Yang belum ada adalah fungsinya.
- Butuh tiga hal di luar kode aplikasi:
  1. Package `google_sign_in`. Package baru perlu persetujuan Anda.
  2. *OAuth client* di Google Cloud Console, didaftarkan dengan nama package `com.illhammf.reviewinsight` dan sidik jari SHA-1 dari kunci yang dipakai membangun APK. Ini harus Anda buat sendiri dengan akun Google Anda.
  3. Backend yang memeriksa token dari Google. Aplikasi tidak boleh langsung percaya email yang dikirim HP, karena isinya bisa dipalsukan. Backend yang menanyakan ke Google apakah token itu asli, lalu mengambil email dari sana.
- Tentang "pastikan memang akun Gmail/Google": semua akun yang bisa dipilih di layar Google adalah akun Google. Tidak semuanya beralamat `@gmail.com`. Akun kampus atau kantor (Google Workspace) juga akun Google, misalnya `nama@student.esaunggul.ac.id` jika kampus memakai Google. Usulan saya: terima semua akun Google yang emailnya sudah diperiksa Google (`email_verified`), jangan membatasi ke `@gmail.com`. Membatasi ke `@gmail.com` akan menolak akun kampus tanpa menambah keamanan.

### Kode atur ulang lewat email

- Sudah ada di PRD 7.1: kode 6 digit, berlaku 15 menit, sekali pakai. Aturan itu sudah diuji di layanan contoh.
- Yang belum ada hanyalah pengiriman sungguhan. Dalam mode contoh, kode ditampilkan di layar. Saat backend dibuat, backend mengirim kode lewat SMTP, misalnya akun Gmail khusus aplikasi dengan *app password*. Kata sandi SMTP disimpan di `.env` backend dan hanya contohnya yang masuk ke `.env.example`.
- Halaman Lupa Kata Sandi dan Atur Ulang tidak perlu diubah. Kotak kode di layar hilang sendiri saat layanan API dipasang.

### Mengganti email

Tetap tidak disediakan, sesuai usulan 1 yang Anda setujui. Alasannya di rencana 015, bagian "Hanya nama yang bisa diubah".

### Nomor HP

- Tidak ada di PRD. Tabel `pengguna` tidak punya kolom nomor HP.
- Mengirim kode lewat SMS atau WhatsApp butuh layanan pihak ketiga yang **berbayar per pesan**, dan nomor HP termasuk data pribadi yang harus dilindungi.
- Jika tetap diinginkan, PRD perlu diubah dulu: kolom `pengguna.no_hp`, baris baru di 7.1, endpoint baru di 5.5.1, dan penyedia SMS beserta biayanya.
- Usulan saya: **tidak dipakai untuk MVP.** Email sudah cukup untuk memulihkan akun, dan akun Google sudah diperiksa oleh Google.

## File yang dibuat/diubah

Dibuat:

| File | Isi |
|---|---|
| `mobile/lib/aplikasi/versi_aplikasi.dart` | Versi aplikasi dan bentuk tampilnya, "0.1.0 (1)" |
| `mobile/lib/fitur/profil/presenter/presenter_edit_profil.dart` | Keputusan Edit Profil |
| `mobile/lib/fitur/profil/presenter/presenter_ubah_sandi.dart` | Keputusan Ubah Kata Sandi |
| `mobile/lib/fitur/profil/tampilan/menu_profil.dart` | Kartu dan baris menu |
| `mobile/lib/fitur/profil/tampilan/halaman_edit_profil.dart` | Halaman Edit Profil |
| `mobile/lib/fitur/profil/tampilan/halaman_ubah_sandi.dart` | Halaman Ubah Kata Sandi |
| `mobile/lib/fitur/profil/tampilan/halaman_tentang.dart` | Halaman Tentang Aplikasi |
| `mobile/test/presenter_edit_profil_test.dart` | Pengujian presenter Edit Profil |
| `mobile/test/presenter_ubah_sandi_test.dart` | Pengujian presenter Ubah Kata Sandi |
| `mobile/test/alur_profil_test.dart` | Pengujian layar Profil dan ketiga halaman baru |
| `mobile/test/versi_aplikasi_test.dart` | Versi sama dengan `pubspec.yaml` |
| `docs/laporan/016-profil.md` | Laporan ini |

Diubah:

| File | Perubahan |
|---|---|
| `mobile/lib/fitur/akun/model/validasi_akun.dart` | Batas nama 100 karakter, `KolomAkun.sandiLama`, `periksaSandiLama()`, `periksaSandiPengganti()` |
| `mobile/lib/fitur/akun/model/layanan_akun.dart` | `ubahNama()`, `ubahSandi()`, `sandiLamaSalah`, `belumMasuk` |
| `mobile/lib/fitur/akun/model/layanan_akun_contoh.dart` | Pelaksana kedua fungsi baru |
| `mobile/lib/fitur/akun/presenter/presenter_formulir.dart` | Pesan untuk dua alasan gagal baru |
| `mobile/lib/fitur/profil/tampilan/kontrak_profil.dart` | Kontrak tampilan ketiga halaman |
| `mobile/lib/fitur/profil/presenter/presenter_profil.dart` | Konfirmasi sebelum keluar |
| `mobile/lib/fitur/profil/tampilan/halaman_profil.dart` | Sesuai desain 14, menu, kotak konfirmasi Keluar |
| `mobile/lib/aplikasi/kerangka_utama.dart` | Data pengguna sebagai keadaan |
| `mobile/lib/aplikasi/rute.dart`, `aplikasi.dart` | Tiga rute baru |
| `mobile/lib/aplikasi/konten_bawaan.dart` | Isi Tentang dan `TeksTetapTentang` |
| `mobile/lib/aplikasi/tema/warna.dart` | `latarFoto`, `gambarFoto` |
| `mobile/lib/inti/kolom_isian.dart` | `hanyaDibaca` |
| `mobile/pubspec.yaml` | `description` saja. Tidak ada package baru |
| `mobile/test/bantuan_uji.dart` | `LayananAkunPalsu` mendapat dua fungsi baru, dan `keluarDariAkun()` |
| `mobile/test/presenter_profil_test.dart`, `validasi_akun_test.dart`, `layanan_akun_contoh_test.dart` | Pengujian baru untuk perilaku baru |
| `mobile/test/alur_akun_test.dart`, `alur_analisis_test.dart` | Empat tempat yang menekan Keluar kini memakai `keluarDariAkun()` |
| README: utama, `mobile/`, `lib/`, `lib/aplikasi/`, `lib/aplikasi/tema/`, `lib/inti/`, `lib/fitur/`, `fitur/akun/` dan `model/` serta `presenter/`-nya, `fitur/profil/` dan `presenter/` serta `tampilan/`-nya, `test/` | Disesuaikan dengan isi folder |

## Cara menjalankan

Dari folder `mobile/`:

```bash
flutter test        # semua pengujian
flutter run         # buka di HP
```

Yang bisa dicoba di HP dengan akun `demo@contoh.com` dan kata sandi `demo12345`:

1. Buka tab Profil. Judulnya "Profil", ada lingkaran foto abu-abu, nama, email, dan empat baris menu.
2. Edit Profil: ganti nama, tekan Simpan. Muncul "Nama berhasil diubah.", lalu sapaan di Beranda ikut berubah.
3. Ubah Kata Sandi: isi `demo12345` sebagai kata sandi lama dan kata sandi baru minimal 8 karakter. Coba juga kata sandi lama yang salah. Setelah berhasil, Anda tetap di dalam aplikasi. Keluar, lalu masuk dengan kata sandi baru.
4. Tentang Aplikasi: periksa kotak Mode contoh, versi `0.1.0 (1)`, dan tombol Lisensi open source.
5. Keluar: tekan Batal dulu, lalu Keluar.

Perubahan nama dan kata sandi hilang saat aplikasi ditutup, karena masih memakai layanan contoh.

## Hasil pengujian

Semua perintah di bawah benar-benar dijalankan:

| Perintah | Hasil |
|---|---|
| `flutter test` sebelum mulai | 449 pengujian lolos |
| `dart format lib test` | 0 file berubah |
| `flutter analyze` | No issues found! |
| `flutter test` setelah selesai | **501 pengujian lolos** (52 baru) |
| `flutter build apk --debug`, setelah `pubspec.yaml` diubah | Berhasil, `build/app/outputs/flutter-apk/app-debug.apk` |

Pengujian ditulis lebih dulu dan dilihat gagal sebelum kodenya dibuat: aturan nama (2 gagal), layanan contoh (7 gagal), kedua presenter baru (18 gagal), dan versi (gagal saat versinya dibuat berbeda). Pengujian layar baru gagal karena halamannya belum ada, sehingga belum terbukti menangkap kesalahan perilaku. Karena itu dijalankan juga **uji mutasi**: satu baris kode dirusak dengan sengaja, lalu pengujian terkait dijalankan. Pengujian yang baik harus gagal.

Hasilnya: **22 dari 23 mutan tertangkap** pada putaran pertama.

| No | Kerusakan yang dibuat | Hasil |
|---|---|---|
| 0 | `setState` dihapus dari `saatPenggunaBerubah` di `KerangkaUtama` | **Lolos**, lalu diperbaiki (lihat di bawah) |
| 1 | Beranda diberi data pengguna lama | Tertangkap |
| 2 | Profil tidak melaporkan nama baru | Tertangkap |
| 3, 4 | Tanda mode contoh di `aplikasi.dart` dibuat tetap | Tertangkap |
| 5, 6 | Kalimat Mode contoh tertukar, atau kotak selalu tampil | Tertangkap |
| 7, 8 | Nama sama tetap dikirim, atau spasi tidak dibuang | Tertangkap |
| 9 | Kata sandi baru boleh sama dengan yang lama | Tertangkap |
| 10 | "Kata sandi lama salah." ditaruh di kolom yang salah | Tertangkap |
| 11, 12 | Tetap keluar walaupun halaman sudah ditutup, atau Keluar tidak bisa ditekan lagi setelah Batal | Tertangkap |
| 13 | Kata sandi lama tidak diperiksa | Tertangkap |
| 14 | Sesi diakhiri setelah kata sandi diubah | Tertangkap |
| 15 | Permintaan tanpa sesi diarahkan ke akun demo | Tertangkap |
| 16 | Nama baru tidak disimpan ke akun | Tertangkap |
| 17, 18 | Emoji dihitung dua karakter, atau batasnya bergeser satu | Tertangkap |
| 19 | Kolom kata sandi lama diberi petunjuk "kata sandi baru" | Tertangkap |
| 20 | Kolom email bisa diisi | Tertangkap |
| 21 | Ubah Kata Sandi tidak mengembalikan `true` | Tertangkap |
| 22 | Baris Keluar dihilangkan | Tertangkap |

Mutan 0 lolos karena pengujian lama mengubah nama lewat Edit Profil. Saat Edit Profil ditutup, perpindahan halaman kebetulan ikut menggambar ulang `KerangkaUtama`, sehingga nama baru tetap tampil walaupun `setState` lupa dipanggil. Di HP hal ini juga tidak akan terlihat sekarang, tetapi bisa muncul jika nanti nama diubah dari tempat lain. Ditambahkan pengujian "Profil melaporkan nama baru, Beranda langsung berubah" yang memanggil `saatPenggunaBerubah` langsung tanpa perpindahan halaman. Mutan 0 lalu dijalankan ulang dan tertangkap.

Yang tidak bisa diuji otomatis: bahwa kata sandi tidak pernah masuk log. Keluaran `log()` dari `dart:developer` tidak dapat ditangkap di pengujian. Sebagai gantinya, pengujian memastikan pesan gagal di layar tidak memuat kata sandi, dan kode hanya mencatat jenis gangguan (`runtimeType`), bukan isinya.

## Kendala

- **Belum dicoba di HP.** Semua hasil di atas berasal dari pengujian otomatis dan build APK.
- **Pengujian layar kecil dengan keyboard.** Di layar 320×568 dengan keyboard terbuka, ketukan ke tombol Simpan di Edit Profil meleset dalam pengujian. Kolom nama yang sedang aktif menggulir halaman kembali agar kursornya terlihat, sehingga tombol terdorong ke balik keyboard. Halamannya tidak salah: pengguna tetap bisa menggulir atau menekan Selesai di keyboard. Pengujian kini menekan Selesai di keyboard.
- **SnackBar menutupi baris Keluar.** Dengan huruf besar, pesan seperti "Analisis dihapus." menutupi baris Keluar selama beberapa detik. Ini perilaku biasa Android. Pengujian menunggu pesan itu hilang.
- **Jawaban 401 belum ditangani di seluruh aplikasi.** Jika token kedaluwarsa, setiap halaman menampilkan gangguannya sendiri. Perlu satu penanganan bersama saat layanan API dibuat.
- **README Tahap 6 sempat tertinggal**, dan baru diperbaiki di tahap ini (nomor 19).

## Langkah berikutnya

1. Coba alur di bagian "Cara menjalankan" di HP.
2. Putuskan nomor 4 sampai 10 dan nomor 21, lalu tambahkan ke PRD jika setuju. Setelah itu usulan REST API bisa dipindahkan ke PRD 5.5.1.
3. Putuskan soal nomor HP (usulan saya: tidak untuk MVP).
4. Jika masuk dengan Google ingin dikerjakan, siapkan OAuth client di Google Cloud Console dan setujui package `google_sign_in`. Pengerjaannya sebaiknya bersama backend, karena token Google harus diperiksa di backend.
5. Tahap berikutnya sesuai PRD: backend FastAPI dan database MariaDB, lalu mengganti layanan contoh dengan layanan REST API.
