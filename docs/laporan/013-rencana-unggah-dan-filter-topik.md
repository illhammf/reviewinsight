# Laporan 013: Rencana Filter Topik, Unggah Dataset, dan Status Proses

Tanggal: 13 Desember 2026

Status: **Menunggu persetujuan.** Belum ada kode yang ditulis.

## Yang dikerjakan

- Membaca PRD 1.5 bagian 2.3, 4 (US-10, US-12, US-21), PB-01, PB-02, PB-19, 5.4.2, 5.4.3, 5.5.1, 5.5.3, 6.1, 6.3, 7.2 sampai 7.5, 8, 10, dan 11.
- Membandingkan PRD 1.5 dengan 1.4. Satu-satunya perubahan adalah kalimat di 7.5: "Ulasan tanpa tanggal ditampilkan di akhir, dan ulasan bertanggal sama diurutkan menurut id." Aturan ini sudah dipenuhi kode Tahap 5.
- Melihat desain 07, 08, dan 12, lalu kode hasil Tahap 5 (commit `db6e4d3`).
- Mencoba menambah package pemilih file dengan `flutter pub add --dry-run`, yaitu percobaan tanpa mengubah `pubspec.yaml`. Isi package-nya juga diperiksa, lihat bagian "Package baru".
- Menyusun rencana Mobile Tahap 6.

## Ketidakcocokan yang ditemukan

### PRD dengan desain

| No | Hal | PRD | Desain | Usulan |
|---|---|---|---|---|
| 1 | Halaman Unggah Dataset dan Status Proses | Ada di sitemap (6.1) dan alur analisis (6.3) | Tidak ada desainnya | Mengikuti gaya halaman yang sudah ada. Sketsanya di bawah |
| 2 | Tombol filter di desain 12 | Filter sentimen **dan topik** (7.5) | Ada tombol ikon garis, tetapi tidak ada gambar isinya, keadaan terpilih, atau kegunaannya | Dipakai untuk memilih topik, sesuai permintaan Anda |
| 3 | Nama halaman unggah | "Unggah Dataset" (6.1) | Tombolnya "Analisis Baru" (desain 07 dan 08, juga PRD 6.3) | Tombol tetap "Analisis Baru", judul halamannya "Unggah Dataset" |

### Di dalam PRD

| No | Bagian | Masalah | Usulan |
|---|---|---|---|
| 4 | 7.2 dan 8 | Jumlah baris kosong dan duplikat harus dilaporkan, tetapi tabel `analisis` tidak punya kolom untuk menyimpannya. Setelah halaman ditutup, angkanya hilang | Tambah kolom `baris_kosong` dan `ulasan_duplikat` di tabel `analisis` |
| 5 | 7.2 | "5.000 baris" tidak jelas: termasuk baris judul atau tidak, dan dihitung sebelum atau sesudah baris kosong dan duplikat dilewati | Dihitung dari **baris data**, tanpa baris judul, **sebelum** dilewati. Dengan begitu batasnya bisa diperiksa sebelum file dikirim |
| 6 | 7.2 | "5 MB" bisa berarti 5.000.000 atau 5.242.880 byte | 5 × 1024 × 1024 = 5.242.880 byte |
| 7 | 7.2 | Belum diatur apa yang terjadi jika `rating` bukan angka 1–5 atau `tanggal` bukan YYYY-MM-DD | Lihat usulan 7 |
| 8 | 7.2 | Arti "baris kosong" dan "ulasan duplikat" belum ditetapkan | Baris kosong: kolom `ulasan`-nya kosong atau hanya spasi. Duplikat: teks ulasan sama dengan ulasan sebelumnya setelah spasi berlebih dibuang dan huruf besar disamakan. Yang pertama disimpan, berikutnya dilewati |
| 9 | 7.2 | Pemisah kolom, BOM, dan penulisan judul kolom belum diatur. Excel dengan pengaturan wilayah Indonesia biasanya menyimpan CSV dengan **titik koma**, bukan koma. Pilihan "CSV UTF-8" di Excel juga menambahkan tanda BOM di awal file | Lihat usulan 6 |
| 10 | 7.2 | Belum diatur bagaimana jika semua baris ternyata kosong atau duplikat | File ditolak saat validasi: "Tidak ada ulasan yang dapat dianalisis." Analisisnya tidak dibuat |
| 11 | 5.5.1, 8, dan PB-02 | Ada endpoint `/api/v1/datasets` dan PB-02 menyimpan "sumber, nama, dan informasi dataset", tetapi tidak ada tabel dataset maupun kolom sumber. Bentuk permintaan unggah juga belum ditulis | Usulan bentuk permintaan ada di bagian "Antarmuka layanan". Tabel dataset tidak dibuat, karena nama dan nama aplikasi sudah ada di tabel `analisis` |
| 12 | 6.3 | Panjang nama analisis dan nama aplikasi belum diatur | Keduanya wajib. Nama analisis paling banyak 100 karakter, nama aplikasi paling banyak 50 |
| 13 | 10 | "Analisis berjalan di latar belakang", tetapi belum diatur bagaimana aplikasi tahu statusnya berubah | Halaman Status Proses menanyakan status setiap 3 detik selama halaman terbuka |
| 14 | 7.5 | Panjang periode tren (harian, mingguan, bulanan) belum diatur | Tugas backend. Data contoh memakai aturan di bagian "Hasil analisis contoh" |

### Kode hasil Tahap 5

| No | Hal | Masalah | Usulan |
|---|---|---|---|
| 15 | Rute `unggah` dan Status Proses | Masih membuka `HalamanSementara` | Diganti halaman sebenarnya. `HalamanSementara` tidak dipakai lagi, jadi filenya dihapus |
| 16 | Daftar Analisis dan Beranda | Hanya memuat ulang saat tabnya dibuka. Setelah kembali dari halaman unggah, analisis baru belum terlihat | Memuat ulang setiap kembali dari halaman lain |
| 17 | `Analisis` | Tidak ada tempat untuk jumlah ulasan, baris kosong, dan duplikat sebelum analisis selesai | Tambah keterangan file, lihat "Antarmuka layanan" |
| 18 | `LayananAnalisis` | Belum ada fungsi unggah dan fungsi mengambil satu analisis untuk status | Ditambah `unggah()` dan `ambilAnalisis(id)` |
| 19 | `DaftarUlasan` | Tidak tahu daftar topik, padahal tombol filter membutuhkannya | Detail Analisis mengirim topik yang sudah dimuatnya ke tab Ulasan |
| 20 | Analisis contoh DANA, BRImo, Tokopedia | Statusnya tidak pernah berubah | Dibiarkan, agar status Menunggu, Diproses, dan Gagal tetap bisa dilihat kapan saja. Status yang berubah dicoba lewat unggahan baru |

## A. Filter topik di tab Ulasan

```text
[ 🔍 Cari ulasan...             ] [≡]    ← tombol filter desain 12
[Semua] [Positif] [Netral] [Negatif]
[Topik: Masalah Login  ✕]                 ← hanya saat topik dipilih
117 ulasan ditemukan
┌──────────────────────────────────┐
│ Negatif                     ★ 1  │
│ ...                              │
```

Menekan tombol filter membuka lembar dari bawah layar:

```text
Filter topik
(•) Semua topik
( ) Masalah Login            117
( ) Performa Aplikasi         91
( ) Fitur Pembayaran          65
( ) Tampilan & Desain         52
Topik hanya berisi ulasan negatif.
```

- Tombol hanya tampil jika analisis punya topik. Flip (topik tidak dibentuk) dan analisis yang topiknya kosong tidak menampilkan tombol. Selama topik masih dimuat atau gagal dimuat, tombol juga belum tampil.
- Daftar topik diambil dari data yang sudah dimuat Detail Analisis untuk tab Topik, jadi tidak ada permintaan tambahan.
- Saat topik dipilih, tombol berubah menjadi ungu penuh, dan muncul chip "Topik: Masalah Login ✕" untuk menghapusnya. Pembaca layar mendengar "Filter topik, Masalah Login dipilih".
- Memilih topik mengulang dari halaman 1, sama seperti chip sentimen.
- Halaman Ulasan Topik dari Tahap 5 tetap ada dan tidak punya tombol filter, karena topiknya sudah tetap.

Topik hanya berisi ulasan negatif, jadi topik dengan chip Positif pasti kosong. Lihat usulan 2 untuk aturannya.

## B. Unggah Dataset

### Halaman Unggah Dataset

```text
Unggah Dataset
Nama analisis   [ Ulasan Gojek Juli           ]
Nama aplikasi   [ Gojek                       ]
File CSV
┌ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┐
      ⤒  Pilih file CSV
   Kolom wajib: ulasan
   Opsional: rating (1–5), tanggal (YYYY-MM-DD)
   UTF-8, maksimal 5 MB dan 5.000 baris
└ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ┘
Kolom lain, termasuk nama penulis, diabaikan dan tidak disimpan.
[          Mulai Analisis          ]
```

Setelah file dipilih, aplikasi langsung memeriksanya:

```text
┌──────────────────────────────────┐        ┌──────────────────────────────────┐
│ 📄 ulasan_gojek.csv       Ganti  │        │ ⚠ ulasan.csv              Ganti  │
│ 245 KB • 1.250 baris             │        │ Kolom ulasan tidak ditemukan.    │
│ Kolom: ulasan, rating, tanggal   │        │ Baris pertama harus berisi judul │
└──────────────────────────────────┘        │ kolom, misalnya ulasan,rating.   │
                 file benar                 └──────────────────────────────────┘
                                                        file salah
```

- Tombol **Mulai Analisis** memeriksa nama dulu, lalu mengirim. Selama mengirim, tombol menampilkan putaran dan tidak bisa ditekan dua kali.
- Jika server menolak, alasannya tampil di kotak file dan isian tidak hilang.
- Jika berhasil, halaman berganti menjadi Status Proses. Tombol kembali dari sana membuka halaman sebelumnya, misalnya Daftar Analisis, yang lalu memuat ulang.
- Selama memakai layanan contoh, ada keterangan: "Data contoh: file tidak dikirim ke server, dan hasilnya dibuat dengan aturan sederhana, bukan AI."

### Validasi di aplikasi dan di backend

Menurut PRD 5.4.3, yang memvalidasi adalah backend. Aplikasi ikut memeriksa sebagian karena US-10 meminta kesalahan format diketahui lebih awal. Pengguna yang memakai data seluler juga tidak perlu mengirim file 5 MB hanya untuk ditolak.

| Pemeriksaan | Aplikasi | Backend | Pesan untuk pengguna |
|---|---|---|---|
| Nama analisis dan nama aplikasi diisi, tidak terlalu panjang | Ya | Ya | "Isi nama analisis." |
| Akhiran file `.csv` | Ya | Ya | "Pilih file berakhiran .csv." |
| Ukuran paling besar 5 MB | Ya | Ya | "Ukuran file 6,2 MB. Batasnya 5 MB." |
| Pengodean UTF-8 | Ya | Ya | "File bukan UTF-8. Simpan ulang sebagai CSV UTF-8." |
| Tanda kutip tertutup dengan benar | Ya | Ya | "Tanda kutip di baris 12 tidak ditutup." |
| Ada kolom `ulasan` (PRD 11 nomor 3) | Ya | Ya | "Kolom ulasan tidak ditemukan. ..." |
| Ada baris data, paling banyak 5.000 | Ya | Ya | "File berisi 6.200 baris. Batasnya 5.000 baris." |
| Melewati dan menghitung baris kosong dan duplikat | Tidak | Ya | "3 baris kosong dan 5 ulasan duplikat dilewati." |
| `rating` 1–5 dan `tanggal` YYYY-MM-DD | Tidak | Ya | Lihat usulan 7 |
| Masih ada ulasan setelah dilewati | Tidak | Ya | "Tidak ada ulasan yang dapat dianalisis." |
| Pemilik analisis, penyimpanan, status, dan proses AI | Tidak | Ya | Status Gagal beserta pesannya |

Dua alasan backend tetap memeriksa ulang semuanya:

1. Pemeriksaan di HP bisa dilewati, misalnya dengan mengirim langsung lewat Postman atau memakai aplikasi versi lama. Pemeriksaan di HP hanya bantuan agar pengguna cepat tahu, bukan pengaman.
2. Aturan yang mengubah data, yaitu melewati baris, menghapus duplikat, dan membaca rating, cukup ditulis di satu tempat. Jika ditulis di HP dan server, keduanya bisa berbeda, dan angka yang dilaporkan tidak cocok.

Selama backend belum ada, peran backend dimainkan `LayananAnalisisContoh`. Ia memeriksa ulang dengan aturan yang sama, menghitung baris yang dilewati, lalu membuat analisis.

### Cara aplikasi membaca CSV

CSV tidak bisa dibaca hanya dengan memotong setiap koma dan setiap baris baru. Teks ulasan sering berisi koma, tanda kutip, bahkan baris baru:

```text
ulasan,rating,tanggal
"Bagus, tapi kadang lambat",4,2025-06-20
"Dia bilang ""mantap"" padahal error",2,2025-06-19
"Baris pertama
baris kedua",3,
```

Tiga ulasan di atas tersimpan dalam lima baris teks. Aplikasi akan memakai pembaca CSV kecil buatan sendiri, berupa mesin keadaan yang membaca huruf demi huruf dan mengingat apakah sedang berada di dalam tanda kutip. Panjangnya sekitar 80 baris dan diuji tersendiri. Package tidak dipakai, karena aturannya pendek dan tetap perlu ditambah aturan sendiri, yaitu BOM, pemisah titik koma, dan nomor baris untuk pesan kesalahan.

File 5 MB dibaca di **isolate** terpisah dengan `Isolate.run` bawaan Dart, agar layar tidak tersendat selama pemeriksaan. Isolate adalah tempat kerja terpisah yang berjalan bersamaan dengan tampilan.

### Halaman Status Proses

```text
Status Proses
┌──────────────────────────────────┐
│ Ulasan Gojek Juli                │
│ Gojek • 13 Des 2026              │
│ [Diproses]                       │
└──────────────────────────────────┘
 ✓  File diterima
    1.250 ulasan. 3 baris kosong dan 5 ulasan duplikat dilewati.
 ◉  Menganalisis sentimen dan topik          (putaran)
 ○  Selesai

Anda boleh menutup halaman ini. Analisis tetap berjalan.
```

| Status | Langkah kedua | Bagian bawah |
|---|---|---|
| Menunggu | "Menunggu giliran" | Keterangan boleh ditutup |
| Diproses | "Menganalisis sentimen dan topik" | Keterangan boleh ditutup |
| Selesai | Ketiga langkah dicentang | Tombol **Lihat Hasil**, membuka Detail Analisis |
| Gagal | Tanda silang dan pesan gagal dari backend | Tombol **Unggah Ulang**, membuka Unggah Dataset dengan nama yang sudah terisi |

- Halaman ini dibuka setelah unggah berhasil, dan dari kartu analisis yang belum selesai di Beranda atau Daftar Analisis.
- Selama status Menunggu atau Diproses, halaman menanyakan status ke layanan setiap 3 detik. Pertanyaan berhenti saat Selesai atau Gagal, saat halaman ditutup, dan saat aplikasi berada di latar belakang. Yang terakhir memakai `AppLifecycleListener` bawaan Flutter.
- Saat status berubah menjadi Selesai, halaman tidak berpindah sendiri. Pengguna menekan Lihat Hasil, agar tidak kaget.
- Jika satu pertanyaan gagal karena internet, status terakhir tetap tampil dengan catatan "Status belum dapat diperbarui", lalu dicoba lagi 3 detik kemudian.
- Jika analisis sudah dihapus, halaman menampilkan "Analisis tidak ditemukan" dan tombol Kembali, seperti Tahap 4.
- Baris "1.250 ulasan. 3 baris kosong..." juga ditampilkan sebagai catatan kecil di tab Ringkasan, agar tetap terlihat setelah analisis selesai. Analisis contoh yang lama tidak punya angka ini, jadi barisnya tidak tampil.

## Antarmuka layanan

`LayananAnalisis` mendapat dua fungsi baru. Seperti sebelumnya, keduanya tidak menerima email:

```dart
/// Isi file yang dipilih pengguna.
class BerkasCsv {
  final String nama;     // misalnya "ulasan_gojek.csv"
  final Uint8List isi;   // isi file apa adanya
}

abstract interface class LayananAnalisis {
  // ...fungsi yang sudah ada...

  /// Mengirim [berkas] untuk dianalisis. Mengembalikan analisis baru
  /// berstatus Menunggu. Melempar DatasetDitolak beserta alasannya jika
  /// file tidak lolos validasi.
  Future<Analisis> unggah({
    required String nama,
    required String namaAplikasi,
    required BerkasCsv berkas,
  });

  /// Mengambil satu analisis, dipakai Status Proses untuk menanyakan status.
  Future<Analisis> ambilAnalisis(int id);
}
```

`Analisis` mendapat keterangan file yang boleh kosong:

```dart
class KeteranganBerkas {
  final int jumlahUlasan;   // ulasan yang diterima
  final int barisKosong;    // dilewati
  final int duplikat;       // dilewati
}
```

Usulan bentuk REST API, karena belum ditulis di PRD 5.5.1:

```text
POST /api/v1/datasets          multipart: nama, nama_aplikasi, file
  201  { "analysis": {...status "menunggu"...},
         "jumlah_ulasan": 1250, "baris_kosong": 3, "ulasan_duplikat": 5 }
  422  { "pesan": "Kolom ulasan tidak ditemukan." }

GET  /api/v1/analyses/{id}     status, pesan_gagal, dan keterangan file
```

## Hasil analisis contoh

Selama backend belum ada, file yang diunggah diolah oleh layanan contoh di HP. Hasilnya tetap berlabel "Data contoh":

1. **Status.** Menunggu selama 2 detik, Diproses selama 4 detik, lalu Selesai.
2. **Sentimen.** Dihitung dari daftar kata kecil, misalnya "bagus, mantap, puas, cepat" dan "error, lambat, gagal, kecewa". Jika kata positif lebih banyak, ulasannya positif, dan sebaliknya. Jika seimbang, netral. Rating tidak dipakai, sesuai PRD 7.3. Cara ini jauh lebih bodoh daripada model AI dan hanya untuk mencoba alur.
3. **Topik.** Hanya jika ulasan negatif minimal 20 (PRD 7.4). Ulasan negatif dimasukkan ke topik pertama yang kata kuncinya cocok, dari kamus kecil empat topik: Masalah Login, Performa Aplikasi, Pembayaran, dan Tampilan. Topik tanpa ulasan tidak dibuat.
4. **Tren.** Dari kolom `tanggal`. Per hari jika rentangnya paling lama 31 hari, per minggu jika paling lama 26 minggu, dan per bulan jika lebih lama.
5. **Gagal saat diproses.** Ulasan yang hanya berisi emoji atau tanda baca habis setelah teksnya dibersihkan. Jika semua ulasan seperti itu, status menjadi Gagal dengan pesan "Tidak ada teks yang dapat dianalisis setelah ulasan dibersihkan." Ini meniru kegagalan tahap preprocessing (PRD 9).

Analisis hasil unggahan hanya tersimpan di memori, jadi hilang saat aplikasi dibuka ulang, sama seperti analisis contoh yang dihapus.

## Package baru

Flutter tidak punya pemilih file bawaan. Ada tiga pilihan:

| Pilihan | Kelebihan | Kekurangan |
|---|---|---|
| **`file_selector` 1.1.0** | Dibuat dan dirawat tim Flutter (`flutter/packages`). Di Android memakai pemilih file bawaan Android (`ACTION_OPEN_DOCUMENT`), sehingga **tidak perlu izin penyimpanan**. Butuh Android 7 (minSdk 24), sama dengan aplikasi ini. Menambah 12 package kecil, semuanya dari tim Flutter atau Dart | Di Android isi file langsung dibaca utuh, jadi ukuran baru bisa diperiksa setelah file terbaca. Untuk CSV di bawah puluhan MB tidak masalah |
| `file_picker` 13.6.1 | Paling populer. Bisa memberi lokasi file tanpa membaca isinya | Dibuat komunitas, bukan tim Flutter. Menambah 13 package, termasuk `win32`, `dbus`, dan `xml` yang tidak berguna untuk Android |
| Tanpa package | Tidak ada ketergantungan. Ukuran bisa diperiksa sebelum file dibaca | Harus menulis kode Kotlin dan `MethodChannel` sendiri, sekitar 100 baris, yang juga harus diuji dan dirawat |

Saya mengusulkan **`file_selector`**. Pemilihnya diberi antarmuka `PemilihBerkas`, sehingga pengujian memakai pemilih tiruan tanpa membuka pemilih file sungguhan. Jika suatu saat ingin diganti, cukup satu file yang berubah.

Pemilih menampilkan file teks dan CSV. Aplikasi tetap memeriksa akhiran `.csv`, karena di Android jenis file CSV dilaporkan berbeda-beda: kadang `text/csv`, kadang `text/comma-separated-values`, kadang `text/plain`.

Pembaca CSV tidak memakai package (lihat di atas). Package `http` ikut terpasang karena dibutuhkan `file_selector`, tetapi belum dipakai langsung oleh aplikasi. Pemakaiannya untuk REST API menunggu backend.

## Contoh file CSV untuk dicoba di HP

Disimpan di folder baru `docs/contoh_csv/`, lengkap dengan README yang menjelaskan isi setiap file dan hasil yang seharusnya.

| File | Isi | Hasil yang seharusnya |
|---|---|---|
| `benar_lengkap.csv` | 120 ulasan dengan rating dan tanggal selama tiga minggu, lebih dari 20 negatif | Selesai, dengan topik dan grafik tren |
| `benar_hanya_ulasan.csv` | 40 ulasan, hanya kolom `ulasan` | Selesai, tanpa bintang dan tanpa tren. Topik tidak dibentuk |
| `benar_kosong_dan_duplikat.csv` | Ada 3 baris kosong dan 5 ulasan duplikat | "3 baris kosong dan 5 ulasan duplikat dilewati." |
| `benar_tanda_kutip.csv` | Ulasan berisi koma, tanda kutip, dan baris baru | Semua ulasan terbaca utuh |
| `benar_titik_koma.csv` | Dipisah titik koma dan diawali BOM, seperti simpanan Excel | Diterima, jika usulan 6 disetujui |
| `gagal_hanya_emoji.csv` | Semua ulasan hanya emoji | Lolos validasi, lalu status Gagal |
| `salah_tanpa_kolom_ulasan.csv` | Judul kolomnya `komentar,rating` | "Kolom ulasan tidak ditemukan." |
| `salah_bukan_utf8.csv` | Disimpan dengan pengodean Windows-1252 | "File bukan UTF-8." |
| `salah_lebih_5000_baris.csv` | 5.001 baris data, sekitar 150 KB | "File berisi 5.001 baris. Batasnya 5.000 baris." |
| `salah_lebih_5mb.csv` | Lebih dari 5 MB | "Batasnya 5 MB." Lihat usulan 8 |
| `salah_hanya_judul.csv` | Hanya baris judul | "File tidak berisi baris ulasan." |
| `salah_semua_kosong.csv` | Semua baris kosong | Ditolak layanan: "Tidak ada ulasan yang dapat dianalisis." |
| `salah_kutip_tidak_ditutup.csv` | Tanda kutip yang tidak ditutup | "Tanda kutip di baris 4 tidak ditutup." |
| `salah_bukan_csv.txt` | File teks biasa | "Pilih file berakhiran .csv." |

Semua teks ulasannya karangan. Satu pengujian otomatis membaca setiap file di folder ini dan memastikan hasilnya sesuai tabel di atas. Dengan begitu contoh file tidak bisa diam-diam menjadi salah.

Cara memindahkan ke HP, salah satu dari:

- Sambungkan HP dengan kabel, lalu `adb push docs/contoh_csv/benar_lengkap.csv /sdcard/Download/`.
- Unggah ke Google Drive. Pemilih file Android bisa membuka Drive langsung.
- Salin lewat kabel USB dengan mode Transfer File.

## Susunan kode

```text
lib/fitur/unggah/                             BARU
  model/
    pembaca_csv.dart                          huruf demi huruf, koma atau titik koma
    pemeriksa_berkas.dart                     pemeriksaan di aplikasi, tabel di atas
    pemilih_berkas.dart                       PemilihBerkas dan versi file_selector
  presenter/
    presenter_unggah.dart                     isian, pemeriksaan, kirim
    presenter_status_proses.dart              tanya status setiap 3 detik
  tampilan/
    kontrak_unggah.dart
    halaman_unggah.dart
    halaman_status_proses.dart
lib/fitur/analisis/model/
  analisis.dart                               UBAH   KeteranganBerkas
  layanan_analisis.dart                       UBAH   unggah(), ambilAnalisis(), DatasetDitolak
  layanan_analisis_contoh.dart                UBAH   memeriksa ulang dan menyimpan unggahan
  pengolah_contoh.dart                        BARU   sentimen, topik, dan tren tiruan
lib/fitur/analisis/tampilan/
  halaman_detail_analisis.dart                UBAH   topik dikirim ke tab Ulasan
  tab_ringkasan.dart                          UBAH   catatan baris yang dilewati
  halaman_daftar_analisis.dart                UBAH   memuat ulang setelah kembali
lib/fitur/beranda/tampilan/halaman_beranda.dart       UBAH   memuat ulang setelah kembali
lib/fitur/ulasan/
  presenter/presenter_daftar_ulasan.dart      UBAH   pilihTopik()
  tampilan/daftar_ulasan.dart                 UBAH   tombol filter dan chip topik
  tampilan/pilihan_topik.dart                 BARU   lembar pilihan topik
lib/aplikasi/aplikasi.dart                    UBAH   rute unggah dan Status Proses
lib/inti/halaman_sementara.dart               HAPUS
pubspec.yaml                                  UBAH   file_selector
docs/contoh_csv/                              BARU
```

Unggah dijadikan fitur sendiri karena punya model, presenter, dan halaman sendiri. Status Proses ikut di sini, karena halaman itu adalah kelanjutan langsung dari unggah.

## Usulan yang perlu disetujui

1. **Urutan pengerjaan.** Bagian A dikerjakan lebih dulu, lalu B, dalam satu laporan hasil (014). Jika Anda ingin mencoba A di HP sebelum B dimulai, keduanya bisa dipisah menjadi dua laporan.
2. **Filter topik dan chip sentimen.** Memilih topik memindahkan chip ke **Negatif**, karena topik hanya berisi ulasan negatif. Memilih chip Positif atau Netral menghapus pilihan topik. Dengan begitu tidak ada gabungan yang pasti kosong. Pilihan lain: keduanya dibiarkan bebas, dan gabungan Positif dengan topik menampilkan "Tidak ada ulasan yang cocok".
3. **Package `file_selector`** untuk memilih file, dengan alasan di bagian "Package baru".
4. **Pembaca CSV buatan sendiri**, tanpa package.
5. **Pembagian validasi** seperti tabel "Validasi di aplikasi dan di backend", termasuk arti 5 MB, 5.000 baris, baris kosong, dan duplikat di ketidakcocokan nomor 5, 6, dan 8.
6. **Format CSV yang diterima.** Pemisah koma atau titik koma, dikenali dari baris judul. Tanda BOM di awal dibuang. Judul kolom tidak membedakan huruf besar dan spasi di ujung, jadi " Ulasan " juga diterima. Kolom lain diabaikan dan tidak disimpan (PRD 10).
7. **Rating dan tanggal yang tidak sesuai.** Usulan saya: nilainya dianggap kosong, ulasannya tetap dianalisis, dan jumlahnya dilaporkan, misalnya "4 rating tidak sesuai dianggap kosong". Alasannya, kedua kolom itu tidak wajib, jadi satu nilai yang salah tidak perlu menggagalkan seluruh file. Pilihan lain: seluruh file ditolak dengan nomor barisnya. Jika usulan saya dipilih, tabel `analisis` juga perlu kolom untuk jumlah ini.
8. **File di atas 5 MB.** File ini tidak disimpan di Git, karena akan memperbesar repository selamanya. Sebagai gantinya ada skrip Python kecil `docs/contoh_csv/buat_berkas_besar.py` yang membuatnya, dan hasilnya diabaikan Git.
9. **Status Proses** bertanya setiap 3 detik, tidak berpindah sendiri saat selesai, dan menawarkan Unggah Ulang saat gagal.
10. **Hasil analisis contoh** dibuat dengan aturan kata sederhana seperti di bagian "Hasil analisis contoh", termasuk `gagal_hanya_emoji.csv` untuk mencoba status Gagal.

## Daftar pengujian

Ditulis sebelum kodenya.

**Pembaca dan pemeriksa CSV**

- Koma dan titik koma, tanda kutip ganda `""`, baris baru di dalam tanda kutip, akhir baris `\r\n`, BOM, dan baris terakhir tanpa baris baru.
- Tanda kutip yang tidak ditutup dilaporkan dengan nomor barisnya.
- Batas tepat 5.242.880 byte diterima dan satu byte lebih ditolak. Tepat 5.000 baris diterima dan 5.001 ditolak.
- Bukan UTF-8, tanpa kolom `ulasan`, hanya judul, dan bukan `.csv` ditolak dengan pesan yang benar.
- Setiap file di `docs/contoh_csv/` memberi hasil sesuai tabelnya.

**Layanan contoh**

- Baris kosong dan duplikat dilewati dan dihitung. Semua kosong ditolak.
- Analisis baru muncul paling atas di daftar, berstatus Menunggu, lalu Diproses, lalu Selesai.
- Jumlah positif, netral, dan negatif sama dengan jumlah ulasan yang diterima (PRD 11 nomor 4). Jumlah ulasan semua topik tidak melebihi ulasan negatif (nomor 5). Topik tidak dibentuk jika negatif kurang dari 20.
- Ulasan, topik, dan tren analisis baru bisa dibuka seperti analisis lain.
- Akun lain tidak bisa melihat atau menanyakan status analisis baru (nomor 6).

**Presenter**

- Unggah: nama kosong atau terlalu panjang, file belum dipilih, file salah, ketukan ganda, ditolak server, internet putus (isian tetap ada), dan berhasil.
- Status Proses: bertanya setiap 3 detik, berhenti saat Selesai atau Gagal, berhenti saat ditutup, jawaban lama dibuang, gangguan sementara, dan analisis yang dihapus.
- Daftar ulasan: memilih topik mengulang dari halaman 1, memindahkan chip ke Negatif, dan memilih Positif menghapus topik.

**Alur layar**

- Tombol filter tampil di Gojek dan tidak tampil di Flip. Memilih Masalah Login menampilkan "117 ulasan ditemukan", lalu ✕ menghapusnya.
- Dari Daftar Analisis: Analisis Baru, isi nama, pilih file tiruan, Mulai Analisis, Status Proses, tunggu Selesai, Lihat Hasil, lalu Detail Analisis berisi ulasan dari file.
- Kembali ke Daftar Analisis memperlihatkan analisis baru.
- Kartu Ulasan Tokopedia membuka Status Proses dengan pesan gagal dan Unggah Ulang.
- Unggah Dataset dan Status Proses dapat dipakai di layar 320 x 568, layar mendatar, huruf 2x, dan saat keyboard terbuka.

Pengujian lama tetap dijalankan. Setelah itu dijalankan `flutter analyze`, `flutter test`, build APK, uji dengan merusak kode secara sengaja, dan pemeriksaan tangkapan layar.

## File yang dibuat/diubah

Pada tahap rencana ini hanya laporan ini yang dibuat.

Saat dikerjakan:

- **README baru:** `lib/fitur/unggah/` beserta `model/`, `presenter/`, dan `tampilan/`, serta `docs/contoh_csv/`. Isinya menjelaskan cara membaca CSV, pembagian validasi, isolate, cara Status Proses bertanya berkala, dan cara memakai contoh file.
- **README diperbarui:** `lib/fitur/`, `lib/fitur/analisis/` dan subfoldernya, `lib/fitur/ulasan/` dan subfoldernya, `lib/fitur/beranda/`, `lib/inti/`, `lib/aplikasi/`, `lib/`, `test/`, `mobile/` (package baru), `docs/`, dan README utama.
- **Laporan hasil:** `014-unggah-dan-filter-topik.md`.

## Cara menjalankan

Belum ada yang dapat dijalankan pada tahap rencana.

## Hasil pengujian

Belum ada pengujian. Yang sudah diperiksa:

- PRD 1.5 dibandingkan dengan 1.4. Perbedaannya hanya kalimat urutan ulasan di 7.5.
- `flutter pub add file_selector --dry-run` dan `flutter pub add file_picker --dry-run` berhasil menemukan versi yang cocok. `pubspec.yaml` dan `pubspec.lock` tidak berubah.
- Kode `file_selector_android` 0.5.2+11 diperiksa: manifest-nya tidak meminta izin, pemilihnya memakai `ACTION_OPEN_DOCUMENT`, minSdk-nya 24, dan isi file dibaca utuh sebelum diserahkan ke aplikasi.

## Kendala

- Desain untuk Unggah Dataset, Status Proses, dan lembar filter topik tidak ada. Bentuknya mengikuti gaya halaman yang sudah ada.
- Hasil analisis dari file unggahan hanya tiruan sampai backend dan model AI dibuat.
- File PRD 1.5 di `docs/` dimiliki `root`. Untuk menyamakannya, jalankan dari folder repo:

  ```bash
  sudo chown ilhamfirmansyah:ilhamfirmansyah docs/PRD_*1-5*.pdf
  ```

## Langkah berikutnya

Menunggu persetujuan, terutama untuk kesepuluh usulan di atas. Usulan 2, 6, 7, dan 8 paling mungkin Anda ingin ubah.
