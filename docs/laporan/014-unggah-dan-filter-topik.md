# Laporan 014: Filter Topik, Unggah Dataset, dan Status Proses

Tanggal: 13 Desember 2026

Status: **Selesai.** Belum di-commit, sesuai aturan repo.

## Yang dikerjakan

Mobile Tahap 6 sesuai rencana 013 dan kesepuluh usulannya, dengan tiga koreksi dari Anda:

1. Duplikat berarti teks ulasan, rating, **dan** tanggal sama. Teks dibandingkan tanpa membedakan huruf besar dan spasi berlebih. Ada pengujian bahwa "bagus" dengan rating atau tanggal berbeda tidak dibuang.
2. Jumlah rating dan tanggal yang tidak sesuai ditambahkan ke `KeteranganBerkas`, usulan API, dan tampilan, lengkap dengan bentuk yang benar.
3. Aturan membaca CSV ditulis di [`docs/contoh_csv/README.md`](../contoh_csv/README.md) sebagai acuan backend. File contoh di folder yang sama akan dipakai juga untuk menguji backend.

### A. Filter topik di tab Ulasan

- Tombol filter di samping kolom cari membuka lembar pilihan topik dari bawah layar, berisi "Semua topik" dan setiap topik dengan jumlah ulasannya.
- Topik yang dipilih tampil sebagai chip "Topik: Masalah Login" yang bisa dihapus.
- Memilih topik memindahkan chip sentimen ke Negatif. Memilih Positif atau Netral menghapus topik. Memilih Semua membiarkan topik.
- Tombol hanya muncul jika topik dibentuk dan sudah selesai dimuat. Ulasan Flip (negatif kurang dari 20) dan halaman Ulasan Topik tidak punya tombol ini.

### B. Unggah Dataset dan Status Proses

- **Unggah Dataset**: nama analisis, nama aplikasi, dan kotak file. Sebelum file dipilih, kotak itu menulis aturan formatnya. Setelah dipilih, file diperiksa di isolate terpisah, lalu kotak menampilkan ukuran, jumlah baris, dan kolom, atau alasan penolakan beserta petunjuknya.
- **Pemeriksaan di aplikasi**: akhiran `.csv`, paling besar 5.242.880 byte, UTF-8, tanda kutip ditutup, ada kolom `ulasan`, dan 1 sampai 5.000 baris data. Pembaca CSV ditulis sendiri, mengenali koma atau titik koma dari baris judul, membuang BOM, dan tidak membedakan huruf besar pada judul.
- **Tiruan backend** (`unggahan_contoh.dart` dan `pengolah_contoh.dart`): memeriksa ulang, membersihkan baris (kosong, duplikat, rating dan tanggal tidak sesuai), menolak file tanpa ulasan tersisa, lalu mengubah status menurut waktu: Menunggu 2 detik, Diproses 4 detik, lalu Selesai atau Gagal. Kedua file ini terpisah dari data contoh lain agar mudah dihapus saat backend ada.
- **Status Proses**: langkah File diterima, Menunggu atau Diproses, dan Selesai atau Gagal. Status ditanyakan setiap 3 detik, berhenti di Selesai atau Gagal, saat halaman ditutup, dan selama aplikasi di latar belakang. Ada tombol Lihat Hasil (tanpa pindah otomatis), Unggah Ulang dengan nama yang sudah terisi, keterangan "Status belum dapat diperbarui." saat gangguan, dan "Analisis tidak ditemukan" jika sudah dihapus.
- **Keterangan file** tampil di Status Proses dan di tab Ringkasan, misalnya "7 ulasan diterima. 3 baris kosong dan 5 ulasan duplikat dilewati."
- **Memuat ulang setelah kembali**: Beranda, Daftar Analisis, dan Topik memuat ulang saat pengguna kembali dari halaman lain, lewat `RouteObserver`. Analisis baru langsung terlihat setelah kembali dari Status Proses.
- **`HalamanSementara` dihapus**, karena semua rute sudah punya halaman sungguhan.
- **14 file contoh CSV** di `docs/contoh_csv/`, skrip `buat_berkas_besar.py` untuk file di atas 5 MB (hasilnya diabaikan Git), dan pengujian yang membaca setiap file contoh.

## PRD 1.6

PRD 1.6 menjawab sebagian besar ketidakcocokan di rencana 013. Bagian 7.2 sekarang menulis:

- Batas 5 MB berarti 5.242.880 byte. Batas 5.000 baris dihitung dari baris data tanpa judul, sebelum ada baris yang dilewati.
- Pemisah kolom koma atau titik koma, dan BOM diabaikan.
- Baris kosong adalah baris tanpa teks ulasan. Duplikat adalah baris dengan teks ulasan, rating, dan tanggal yang sama.
- Rating atau tanggal dengan format salah dianggap kosong, dan jumlahnya dilaporkan.
- File tanpa ulasan yang dapat dianalisis ditolak.
- Nama analisis paling banyak 100 karakter dan nama aplikasi paling banyak 50 karakter, keduanya wajib.

Bagian 8 menambah kolom `baris_kosong`, `ulasan_duplikat`, `rating_tidak_sesuai`, dan `tanggal_tidak_sesuai` di tabel `analisis`. Semuanya sudah diikuti.

File PDF PRD 1.6 di `docs/` dimiliki `root`, tidak seperti file lain. Untuk memperbaikinya, jalankan:

```bash
sudo chown ilhamfirmansyah:ilhamfirmansyah docs/PRD_*1-6*.pdf
```

## Ketidakcocokan yang tersisa

| No | Hal | Keadaan | Yang dipakai sekarang |
|---|---|---|---|
| 1 | Desain Unggah Dataset, Status Proses, dan lembar pilihan topik | Tidak ada di folder desain | Mengikuti gaya halaman lain. Tangkapan layarnya dicek, lihat Hasil pengujian |
| 2 | Cara memilih koma atau titik koma | PRD hanya menulis "koma atau titik koma" | Ditentukan dari baris judul: titik koma jika ada titik koma dan tidak ada koma, selain itu koma |
| 3 | Arti "sama" pada duplikat | PRD tidak menulis apakah huruf besar dan spasi berlebih dibedakan | Tidak dibedakan, sesuai koreksi Anda |
| 4 | Arti "format salah" pada rating | PRD menulis "Angka 1–5" | Hanya satu angka bulat `1` sampai `5`. `4.5`, `4,0`, dan `lima` dianggap tidak sesuai |
| 5 | "File tanpa ulasan yang dapat dianalisis ditolak" | Belum jelas apakah ulasan yang hanya emoji termasuk | File yang semua barisnya kosong atau duplikat **ditolak saat unggah**. File yang ulasannya hanya emoji **lolos**, lalu analisisnya **Gagal** saat teks dibersihkan, sesuai usulan 10 |
| 6 | Bentuk permintaan `/api/v1/datasets` dan jawaban `GET /api/v1/analyses/{id}` | Belum ditulis di PRD 5.5.1 | Usulan di `docs/contoh_csv/README.md`, bagian "Usulan jawaban API" |
| 7 | Cara aplikasi tahu status berubah | PRD hanya menulis "Analisis berjalan di latar belakang" | Polling setiap 3 detik selama Status Proses terbuka |
| 8 | Panjang periode tren | Belum diatur di PRD | Tiruan backend: per hari sampai 31 hari, per minggu sampai 26 minggu, lalu per bulan. Backend boleh berbeda |
| 9 | Jawaban 422 untuk nama | PRD tidak menulis apakah server memberi tahu kolom mana yang salah | Aplikasi sudah memeriksa nama sebelum mengirim. Jika server tetap menolak, pesannya tampil di kotak file. Jika nanti server mengirim nama kolom, presenter perlu diubah sedikit |

## Perubahan lain dari rencana

- **File contoh tambahan** `benar_rating_tanggal_tidak_sesuai.csv`, untuk koreksi 2. Isinya 3 rating dan 3 tanggal yang salah.
- **`benar_lengkap.csv` punya kolom `nama_pengguna`** di depan, untuk membuktikan bahwa kolom lain diabaikan dan urutan kolom bebas. Isinya hanya `pengguna_001` dan seterusnya, bukan nama orang.
- **`salah_lebih_5000_baris.csv` sekitar 200 KB**, bukan 150 KB seperti perkiraan di rencana.
- **Dua pengujian lama dihapus**, karena isinya kini diuji lebih lengkap di `alur_unggah_test.dart`: "halaman yang belum dibuat berupa penanda" di `alur_analisis_test.dart`, dan "analisis yang belum selesai membuka Status Proses" di `alur_detail_test.dart`. Yang kedua juga tidak bisa lagi memakai `pumpAndSettle`, karena putaran di Status Proses terus bergerak. Penggantinya adalah "kartu DANA yang diproses membuka Status Proses" dan "kartu Tokopedia yang gagal membuka Status Proses".

## File yang dibuat/diubah

### Dibuat

| File | Isi |
|---|---|
| `mobile/lib/fitur/unggah/model/pembaca_csv.dart` | Pembaca CSV huruf demi huruf |
| `mobile/lib/fitur/unggah/model/pemeriksa_berkas.dart` | Pemeriksaan file, batas 5 MB dan 5.000 baris, dan pemeriksaan di isolate |
| `mobile/lib/fitur/unggah/model/validasi_unggah.dart` | Pemeriksaan nama analisis dan nama aplikasi |
| `mobile/lib/fitur/unggah/model/pemilih_berkas.dart` | Antarmuka pemilih file dan versi `file_selector` |
| `mobile/lib/fitur/unggah/presenter/presenter_unggah.dart` | Keputusan Unggah Dataset |
| `mobile/lib/fitur/unggah/presenter/presenter_status_proses.dart` | Polling Status Proses |
| `mobile/lib/fitur/unggah/tampilan/kontrak_unggah.dart` | Kontrak kedua halaman dan keadaan kotak file |
| `mobile/lib/fitur/unggah/tampilan/halaman_unggah.dart` | Halaman Unggah Dataset |
| `mobile/lib/fitur/unggah/tampilan/halaman_status_proses.dart` | Halaman Status Proses |
| `mobile/lib/fitur/analisis/model/berkas_csv.dart` | Nama dan isi file |
| `mobile/lib/fitur/analisis/model/unggahan_contoh.dart` | Tiruan backend unggahan. Hapus saat backend ada |
| `mobile/lib/fitur/analisis/model/pengolah_contoh.dart` | Tiruan model AI. Hapus saat backend ada |
| `mobile/lib/fitur/analisis/presenter/kalimat_berkas.dart` | Kalimat keterangan file |
| `mobile/lib/fitur/analisis/tampilan/catatan_berkas.dart` | Keterangan file di tab Ringkasan |
| `mobile/lib/fitur/ulasan/tampilan/pilihan_topik.dart` | Tombol filter dan lembar pilihan topik |
| `mobile/test/pembaca_csv_test.dart`, `pemeriksa_berkas_test.dart`, `validasi_unggah_test.dart`, `unggahan_contoh_test.dart`, `kalimat_berkas_test.dart`, `presenter_unggah_test.dart`, `presenter_status_proses_test.dart`, `alur_unggah_test.dart`, `contoh_csv_test.dart` | Pengujian baru |
| `docs/contoh_csv/` | 14 file contoh, `.gitignore`, `buat_berkas_besar.py`, dan README |
| README baru | `lib/fitur/unggah/` beserta `model/`, `presenter/`, `tampilan/`, dan `docs/contoh_csv/` |

### Diubah

| File | Perubahan |
|---|---|
| `mobile/pubspec.yaml`, `pubspec.lock` | Package `file_selector` |
| `mobile/lib/main.dart` | Memberikan `PemilihBerkasSistem` |
| `mobile/lib/aplikasi/aplikasi.dart` | Rute unggah dan Status Proses, `navigatorObservers` |
| `mobile/lib/aplikasi/rute.dart` | `pengamatRute` |
| `mobile/lib/aplikasi/kerangka_utama.dart` | `RouteAware` dan `versiData` |
| `mobile/lib/fitur/analisis/model/analisis.dart` | `KeteranganBerkas` dan `Analisis.berkas` |
| `mobile/lib/fitur/analisis/model/layanan_analisis.dart` | `unggah()`, `ambilAnalisis()`, dan `DatasetDitolak` |
| `mobile/lib/fitur/analisis/model/layanan_analisis_contoh.dart` | Menyatukan unggahan dengan data contoh, dan jam yang bisa diganti |
| `mobile/lib/fitur/analisis/tampilan/halaman_detail_analisis.dart`, `tab_ringkasan.dart` | Topik untuk filter, keterangan file |
| `mobile/lib/fitur/beranda/tampilan/halaman_beranda.dart`, `analisis/tampilan/halaman_daftar_analisis.dart`, `topik/tampilan/halaman_topik.dart` | Memuat ulang saat `versiData` berubah |
| `mobile/lib/fitur/ulasan/presenter/presenter_daftar_ulasan.dart`, `tampilan/daftar_ulasan.dart` | Filter topik |
| `mobile/lib/inti/format.dart` | `formatUkuran()` |
| `mobile/lib/inti/halaman_sementara.dart` | **Dihapus** |
| `mobile/test/bantuan_uji.dart` | Layanan tiruan untuk unggah, pemilih file tiruan, dan jam tiruan |
| `mobile/test/alur_ulasan_test.dart`, `presenter_ulasan_test.dart`, `layanan_analisis_contoh_test.dart`, `format_test.dart` | Pengujian filter topik, unggahan contoh, dan ukuran file |
| `mobile/test/alur_analisis_test.dart`, `alur_detail_test.dart` | Dua pengujian penanda dihapus |
| README | Root, `docs/`, `mobile/`, `lib/`, `aplikasi/`, `inti/`, `fitur/`, `analisis/` dan ketiga subfoldernya, `ulasan/` dan kedua subfoldernya, `beranda/tampilan/`, `topik/tampilan/`, dan `test/` |

### Bacaan untuk belajar

- [README fitur unggah](../../mobile/lib/fitur/unggah/README.md): perjalanan file dan alasan pemeriksaan dibagi dua.
- [README model unggah](../../mobile/lib/fitur/unggah/model/README.md): pembaca CSV sebagai *state machine*, `sealed class`, batas tepat, dan isolate.
- [README presenter unggah](../../mobile/lib/fitur/unggah/presenter/README.md): hasil yang datang terlambat, polling, dan kapan polling berhenti.
- [README tampilan unggah](../../mobile/lib/fitur/unggah/tampilan/README.md): `pushReplacementNamed` dan `AppLifecycleListener`.
- [README aplikasi](../../mobile/lib/aplikasi/README.md), bagian "Memuat ulang setelah kembali dari halaman lain": `RouteObserver` dan `RouteAware`.
- [README model analisis](../../mobile/lib/fitur/analisis/model/README.md), bagian "Unggahan contoh": status yang dihitung dari jam yang bisa diganti, dan `late final`.
- [`docs/contoh_csv/README.md`](../contoh_csv/README.md): aturan CSV untuk backend.

## Cara menjalankan

```bash
cd mobile
flutter pub get
flutter run
```

Masuk dengan `demo@contoh.com` dan kata sandi `demo12345`. Pindahkan file contoh ke HP dulu, misalnya:

```bash
adb push docs/contoh_csv/. /sdcard/Download/contoh_csv/
```

| Yang dicoba | Caranya |
|---|---|
| Unggah sampai selesai | Analisis Baru, isi kedua nama, pilih `benar_lengkap.csv`, Mulai Analisis. Tunggu sekitar 6 detik, lalu Lihat Hasil |
| Keterangan file | Unggah `benar_kosong_dan_duplikat.csv`. Status Proses dan tab Ringkasan menulis "7 ulasan diterima. 3 baris kosong dan 5 ulasan duplikat dilewati." |
| Rating dan tanggal salah | Unggah `benar_rating_tanggal_tidak_sesuai.csv` |
| Status Gagal dan Unggah Ulang | Unggah `gagal_hanya_emoji.csv`, tunggu, lalu tekan Unggah Ulang. Kedua nama sudah terisi |
| File ditolak | Pilih salah satu file `salah_...`. Alasannya tampil di kotak file |
| File di atas 5 MB | Jalankan `python3 docs/contoh_csv/buat_berkas_besar.py`, lalu pindahkan `salah_lebih_5mb.csv` ke HP |
| Filter topik | Hasil `benar_lengkap.csv` atau Ulasan Gojek, tab Ulasan, tombol di samping kolom cari |
| Analisis baru di daftar | Setelah Lihat Hasil, kembali. Analisis baru ada di urutan teratas |
| Latar belakang | Saat Status Proses terbuka, tekan tombol Home, tunggu, lalu buka lagi. Status langsung diperbarui |

Unggahan contoh hanya ada di memori, jadi hilang saat aplikasi ditutup.

## Hasil pengujian

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Tidak ada masalah |
| `flutter test -j 1` | 449 pengujian lulus (290 di akhir Tahap 5) |
| `flutter build apk --debug` | Berhasil |
| Pengujian baru Tahap 6 | `pembaca_csv` 21, `pemeriksa_berkas` 18, `validasi_unggah` 3, `unggahan_contoh` 28, `kalimat_berkas` 4, `presenter_unggah` 19, `presenter_status_proses` 11, `alur_unggah` 17, dan `contoh_csv` 15. Juga bertambah di `layanan_analisis_contoh` (sekarang 43), `presenter_ulasan` (35), `alur_ulasan` (27), dan `format` (4) |
| Batas 5 MB | 5.242.880 byte diterima dan 5.242.881 ditolak, dengan data di memori. File dari `buat_berkas_besar.py` (5.653.315 byte) dicoba sekali dan ditolak dengan "Ukuran file 5,4 MB. Batasnya 5 MB." |
| Semua file contoh | Hasilnya sesuai tabel README, diuji di `contoh_csv_test.dart`. Pengujian itu juga terbukti gagal saat ada file contoh yang belum diuji |
| Layar 320 x 568, 360 x 800 dengan huruf 2x, 800 x 360, dan keyboard terbuka | Unggah Dataset dan Status Proses dapat dipakai sampai Lihat Hasil. Diuji di `alur_unggah_test.dart` |
| Tangkapan layar | Unggah Dataset (kosong, ditolak, siap), Status Proses (Menunggu, Selesai, Gagal), tab Ringkasan dengan keterangan file, tombol filter, lembar pilihan topik, dan topik terpilih. Semua terbaca dan tidak ada yang terpotong |
| Audit README dan komentar | Semua tautan README berfungsi dan semua class dan fungsi punya komentar `///`. Audit menemukan lima fungsi baru tanpa komentar, dan semuanya sudah dilengkapi |

Pengujian ditulis lebih dulu dan dipastikan gagal, baru kemudian kodenya dibuat.

Pengujian juga diperiksa dengan merusak salinan kode secara sengaja di 60 tempat. Contohnya: BOM tidak dibuang, `""` tidak menjadi satu tanda kutip, titik koma dipakai walau judul berisi koma, batas 5 MB dan 5.000 baris digeser satu, duplikat hanya membandingkan teks, rating kosong dihitung salah, tanggal 30 Februari diterima, hasil pemeriksaan file lama dipakai, file dikirim dua kali, polling tidak berhenti di Gagal, polling tidak berhenti di latar belakang, jawaban status lama dipakai, memilih topik tidak memindah chip ke Negatif, kembali dari halaman lain tidak memuat ulang, dan keterangan file hilang dari tab Ringkasan. Pada percobaan pertama, 57 tertangkap dan 3 lolos:

| Kerusakan yang lolos | Penyebab | Perbaikan |
|---|---|---|
| Tren per minggu memakai `<` menggantikan `<=` 26 minggu | Batas tepat 182 hari tidak diuji | Tes baru: 182 hari masih per minggu (27 titik), 183 hari menjadi per bulan |
| Topik tidak diurutkan dari yang terbanyak | Di semua data uji, urutan kamus kebetulan sama dengan urutan jumlah | Tes baru: 15 keluhan pembayaran dan 5 keluhan login. Pembayaran harus di depan walaupun letaknya di kamus lebih belakang |
| Topik tidak dihitung sebagai saringan | Memilih topik selalu memindah chip ke Negatif, jadi saringan tetap terdeteksi lewat sentimen | Tes baru: pilih topik yang kosong, lalu chip Semua. Hasilnya harus "tidak cocok", bukan "belum ada ulasan" |

Setelah perbaikan, ketiga kerusakan itu dicoba lagi dan semuanya tertangkap. Kode asli dikembalikan dan dibandingkan isinya. Salinan kode untuk percobaan ini sudah dihapus.

## Kendala

- Belum dicoba di HP atau emulator, termasuk pemilih file Android sungguhan. Pengujian memakai pemilih tiruan.
- Hasil sentimen dan topik unggahan adalah tebakan dari daftar kata, bukan AI. Contohnya "Kode OTP tidak muncul padahal sinyal bagus" dinilai netral, karena kata "bagus" menyeimbangkan "tidak muncul". Kalimat di file contoh diganti agar hasilnya sesuai maksud.
- Tiruan backend memeriksa ulang file di isolate utama. Untuk file 5 MB, layar bisa tersendat sebentar saat tombol Mulai Analisis ditekan. Ini hanya terjadi pada tiruan dan hilang saat backend ada.
- Jika Daftar Ulasan meminta topik yang tidak ada di analisis unggahan sendiri, tiruan backend menjawab daftar kosong, bukan "tidak ditemukan". Hal ini tidak bisa terjadi dari tampilan, karena tombol filter hanya berisi topik yang ada.
- Nama file yang sangat panjang tanpa spasi dipotong di tengah kata di kotak file, misalnya "salah_tanpa_kolom_ulasan.cs" lalu "v" di baris berikutnya. Namanya tetap terbaca utuh.
- Masalah yang muncul saat bekerja, dan sudah diatasi:
  - Pengujian layar tidak menemukan tombol di bagian bawah halaman, karena `ListView` hanya membangun isi yang dekat dengan layar. Pengujian sekarang menggulir dulu sampai tulisannya muncul.
  - `benar_lengkap.csv` pertama kali tanpa sengaja berisi 5 duplikat, karena kalimat yang sama kebetulan jatuh di tanggal dan rating yang sama. Ketahuan dari pemeriksaan isi file, lalu tanggalnya diatur agar tidak bertabrakan.

## Langkah berikutnya

1. Menjalankan perintah `chown` di atas untuk PDF PRD 1.6.
2. Mencoba Tahap 6 di HP, terutama pemilih file, file dari Google Drive, dan file CSV hasil simpanan Excel.
3. Menambahkan ke PRD: bentuk `/api/v1/datasets` dan `/api/v1/analyses/{id}`, cara memilih pemisah, arti "sama" pada duplikat, dan cara aplikasi mengetahui perubahan status.
4. Tahap berikutnya sesuai urutan PRD, misalnya halaman Profil lengkap atau mulai backend. Saat backend dibuat, file di `docs/contoh_csv/` dipakai untuk mengujinya.
