# Laporan 011: Rencana Daftar Ulasan dan Detail Ulasan

Tanggal: 13 Desember 2026

Status: **Menunggu persetujuan.** Belum ada kode yang ditulis.

## Yang dikerjakan

- Membaca ulang PRD 1.3 bagian 4 (US-03 sampai US-07), PB-13 dan PB-17, 5.4.2, 5.5.1, 5.5.3, 6.1, 7.2 sampai 7.5, 7.7, 8, 9, dan 10.
- Membandingkannya dengan desain 12 dan 13 dan kode hasil Tahap 4 (commit `2b0215b`).
- Menyusun rencana Mobile Tahap 5.

PRD di `docs/` sama dengan yang dibaca pada rencana 009, jadi tidak ada perubahan PRD yang perlu dicatat.

## Ketidakcocokan yang ditemukan

### PRD dengan desain

| No | Hal | PRD | Desain | Usulan |
|---|---|---|---|---|
| 1 | Nama penulis ulasan | Tidak disimpan (10) | Desain 12 dan 13 **tidak** menampilkan nama penulis. Yang tampil hanya sentimen, rating, teks, tanggal, kategori, dan aplikasi | Tidak ada yang perlu dihapus dari desain. Model `Ulasan` sejak Tahap 4 memang tidak punya kolom nama, dan tetap begitu |
| 2 | Nama untuk kelompok ulasan | Topik (7.4, kolom `id_topik` di 8) | Desain 13 menulis "Kategori" | Ditulis "Topik", sesuai permintaan Anda. PRD sendiri memakai kata "kategori" untuk sentimen (7.3, PB-17), jadi "Kategori" untuk topik bisa membingungkan |
| 3 | Tombol filter | Filter yang diwajibkan hanya sentimen (7.5) | Desain 12 punya tombol ikon garis di sebelah kolom cari, tanpa penjelasan, padahal chip Semua, Positif, Netral, dan Negatif sudah ada | Tombol itu tidak dibuat. Chip sentimen sudah memenuhi 7.5 |
| 4 | Skor prediksi | Tabel `ulasan` punya kolom `skor` (8), dan 7.7 menyebut "skor hasil prediksi" | Desain 13 tidak menampilkannya | Lihat usulan 4 |
| 5 | Catatan keterbatasan AI | Wajib ada (9) | Tidak ada di desain 12 dan 13 | "Hasil prediksi AI dapat keliru." di bawah daftar dan di Detail Ulasan |
| 6 | Ulasan tanpa topik | Hanya ulasan negatif yang dikelompokkan, dan tidak semua masuk topik (7.4, 11 nomor 5) | Desain 13 hanya menggambar ulasan negatif bertopik | Baris Topik disembunyikan jika ulasan tidak punya topik, sesuai permintaan Anda. Begitu juga baris Tanggal dan bintang jika datanya kosong (7.2: kolom `rating` dan `tanggal` tidak wajib) |
| 7 | Keadaan halaman | Pemuatan bertahap (7.5) | Hanya keadaan ada data yang digambar | Bentuk keadaan lain ada di bagian "Keadaan daftar ulasan" |
| 8 | Warna chip | - | Chip Positif yang tidak dipilih berwarna hijau muda, sedangkan Netral dan Negatif abu-abu | Semua chip yang tidak dipilih berwarna sama. Yang dipilih berwarna ungu |

### Di dalam PRD

| No | Bagian | Masalah | Usulan |
|---|---|---|---|
| 9 | PB-17 dan 7.5 | PB-17 menulis "kata kunci atau kategori", sedangkan 7.5 menulis "kata kunci, filter sentimen" | Dianggap sama, karena "kategori" di PRD berarti kategori sentimen (7.3) |
| 10 | 7.5 | Filter berdasarkan topik tidak disebut, padahal tombol "Lihat semua ulasan topik ini" dan US-07 membutuhkannya | Layanan juga menerima nomor topik |
| 11 | 5.5.1 | `/api/v1/reviews` belum punya parameter, ukuran halaman, dan urutan | Usulan parameternya ada di bagian "Antarmuka layanan" |
| 12 | 8 | Arti `skor` tidak dijelaskan. Bisa berarti keyakinan model atas label, bisa juga yang lain | Perlu ditetapkan di PRD sebelum backend dibuat |

### Kode hasil Tahap 4

| No | Hal | Masalah | Usulan |
|---|---|---|---|
| 13 | `ArgumenDetailTopik` | Hanya membawa nama analisis, bukan nomor dan nama aplikasinya. Padahal keduanya dibutuhkan untuk mengambil ulasan topik dan baris Aplikasi di Detail Ulasan | Diganti membawa data `Analisis` |
| 14 | Contoh ulasan di Detail Topik | Ditulis terpisah dari ulasan analisis, jadi bisa tidak cocok dengan Daftar Ulasan | Contoh ulasan diambil dari ulasan analisis yang sama |
| 15 | Bintang di `KartuUlasan` | Lima bintang, sedangkan desain 12 dan 13 memakai satu bintang dan angka, misalnya "★ 5" | Mengikuti desain, juga di Detail Topik |
| 16 | Kolom cari | `_KolomCari` di Daftar Analisis bersifat privat, jadi tidak bisa dipakai Daftar Ulasan | Dipindah ke `inti/kolom_cari.dart` |
| 17 | Letak `KartuUlasan` | Ada di `analisis/tampilan/` | Dipindah ke fitur baru `ulasan/` |

## Alur halaman

```text
Detail Analisis
├── tab Ulasan ──────────────> Detail Ulasan
└── tab Topik
    └── Detail Topik
        ├── kartu contoh ulasan ──────> Detail Ulasan
        └── Lihat semua ulasan topik ini
            └── Ulasan Topik ─────────> Detail Ulasan

Menu Topik
└── Detail Topik ──> (sama seperti di atas)
```

**Ulasan Topik** adalah halaman baru, tetapi isinya memakai widget yang sama dengan tab Ulasan. Bedanya, daftar sudah disaring ke satu topik, dan chip sentimen tidak ditampilkan karena semua ulasan topik bernada negatif.

## Rancangan setiap halaman

### Tab Ulasan (desain 12)

```text
[ 🔍 Cari ulasan...                ]
[Semua] [Positif] [Netral] [Negatif]
325 ulasan ditemukan
┌──────────────────────────────────┐
│ Negatif                     ★ 1  │
│ "Kode OTP sering tidak masuk,    │
│  jadi tidak bisa login."         │
│ 18 Jun 2025                      │
└──────────────────────────────────┘
...
(putaran saat memuat halaman berikutnya)
Semua ulasan sudah ditampilkan.
Hasil prediksi AI dapat keliru.
```

- Kolom cari dan chip ikut tergulir bersama daftar.
- Baris jumlah ditulis "1.250 ulasan" tanpa saringan, dan "325 ulasan ditemukan" jika ada kata kunci atau chip selain Semua.
- Teks ulasan di kartu paling banyak 4 baris. Teks lengkapnya ada di Detail Ulasan.
- Isi tab tetap tersimpan saat berpindah ke tab lain, jadi kata kunci dan posisi gulir tidak hilang.

### Ulasan Topik (baru, dari Detail Topik)

Judul "Ulasan Topik", lalu nama topik dan "Ulasan Gojek • 117 ulasan negatif". Di bawahnya kolom cari dan daftar seperti tab Ulasan, tanpa chip sentimen.

### Detail Ulasan (desain 13)

```text
┌──────────────────────────────────┐
│ Negatif                     ★ 1  │
│ "Sering error saat login, ..."   │  teks lengkap
└──────────────────────────────────┘
📅 Tanggal     19 Jun 2025          disembunyikan jika kosong
🗂 Topik       Masalah Login        disembunyikan jika kosong
▭ Aplikasi    Gojek
◎ Skor        92%                  menunggu usulan 4
Hasil prediksi AI dapat keliru.
```

Isinya diambil dari kartu yang ditekan, jadi tidak perlu memuat lagi. Label "Data contoh" tetap tampil selama memakai data contoh.

## Pemuatan bertahap

Analisis Gojek punya 1.250 ulasan. Mengambil semuanya sekaligus memperlambat aplikasi dan memboroskan kuota, jadi ulasan diambil 20 per halaman:

```text
Halaman 1: ulasan 1–20    saat tab dibuka
Halaman 2: ulasan 21–40   saat daftar digulir mendekati bawah
...
Halaman 63: ulasan 1.241–1.250, adaLagi = false
```

- Halaman berikutnya diminta otomatis saat sisa daftar di bawah layar kurang dari kira-kira 300 piksel. Tidak ada tombol "Muat lagi".
- Hanya satu permintaan berjalan dalam satu waktu, jadi menggulir cepat tidak memuat halaman yang sama dua kali.
- Jika halaman berikutnya gagal, ulasan yang sudah tampil tetap ada. Di bawahnya muncul "Ulasan berikutnya gagal dimuat" dan tombol **Coba lagi**.
- Mengganti kata kunci atau chip mengulang dari halaman 1. Jawaban untuk kata kunci lama dibuang dengan nomor permintaan, sama seperti di Tahap 3.
- Kata kunci baru dikirim 0,4 detik setelah pengguna berhenti mengetik, agar setiap huruf tidak menjadi satu permintaan ke server. Menekan tombol cari di keyboard langsung mengirimnya.

## Keadaan daftar ulasan

| Keadaan | Kapan | Yang tampil |
|---|---|---|
| Memuat | Halaman 1 belum datang | Putaran |
| Belum ada ulasan | Tanpa kata kunci, chip Semua, dan jumlahnya 0 | "Belum ada ulasan" dan "Analisis ini tidak memiliki ulasan." |
| Tidak ditemukan | Ada kata kunci atau chip selain Semua, dan jumlahnya 0 | "Tidak ada ulasan yang cocok" dan "Coba kata lain atau pilih sentimen lain." Kolom cari dan chip tetap tampil agar bisa diubah |
| Gagal | Halaman 1 gagal | "Data tidak dapat dimuat" dan **Coba lagi** |
| Ada data | Ada ulasan | Kartu ulasan |
| Memuat berikutnya | Halaman 2 dan seterusnya sedang diminta | Kartu, lalu putaran kecil di bawahnya |
| Gagal berikutnya | Halaman 2 dan seterusnya gagal | Kartu, lalu pesan dan **Coba lagi** di bawahnya |
| Habis | `adaLagi` bernilai `false` | Kartu, lalu "Semua ulasan sudah ditampilkan." |
| Tidak ditemukan (analisis) | Analisis atau topik sudah dihapus | "Analisis tidak ditemukan" dan **Kembali**, seperti Tahap 4 |

Perbedaan "belum ada ulasan" dan "tidak ditemukan" diputuskan presenter dari kata kunci dan chip yang sedang dipakai, bukan dari jawaban layanan.

## Antarmuka layanan

`LayananAnalisis` mendapat satu fungsi baru. Seperti sebelumnya, fungsi ini tidak menerima email:

```dart
/// Satu halaman ulasan hasil pencarian dan filter.
class HasilUlasan {
  final List<Ulasan> daftar;  // isi halaman yang diminta
  final int total;            // jumlah semua ulasan yang cocok
  final bool adaLagi;         // masih ada halaman berikutnya
}

abstract interface class LayananAnalisis {
  // ...fungsi yang sudah ada...

  /// Ulasan milik analisis [idAnalisis] yang cocok dengan [kataKunci],
  /// [sentimen], dan [idTopik]. Nilai kosong berarti tidak disaring.
  Future<HasilUlasan> ambilUlasan(
    int idAnalisis, {
    String kataKunci = '',
    Sentimen? sentimen,
    int? idTopik,
    int halaman = 1,
  });
}
```

Saat memakai API, fungsi ini diisi lewat REST sesuai PRD 5.5.3. Usulan bentuknya:

```text
GET /api/v1/reviews?analysis_id=4&q=login&sentiment=negatif&topic_id=41&page=2

{ "data": [ ... 20 ulasan ... ], "total": 117, "has_more": true }
```

Aturan yang ditiru layanan contoh dan wajib dipenuhi backend:

- Analisis milik akun lain, analisis yang sudah dihapus, dan topik dari analisis lain dijawab "tidak ditemukan".
- Kata kunci tidak membedakan huruf besar dan kecil, dan spasi di ujungnya diabaikan.
- Urutannya dimulai dari tanggal terbaru. Ulasan tanpa tanggal diletakkan di akhir sesuai urutan di file.
- Ukuran halaman ditentukan server. Aplikasi hanya membaca `adaLagi`, jadi ukurannya bisa diubah tanpa mengubah aplikasi.

Model `Ulasan` mendapat `idTopik` dan `namaTopik`, keduanya boleh kosong. Kolom `skor` ditambahkan jika usulan 4 disetujui.

## Data contoh

Agar pemuatan bertahap bisa dicoba, ulasan contoh **dibuat oleh kode** dari potongan kalimat, bukan ditulis satu per satu. Jumlahnya mengikuti angka yang sudah tampil di tab lain, jadi semua tab saling cocok:

| Analisis | Ulasan | Yang bisa dicoba |
|---|---|---|
| Gojek | 1.250 (775 positif, 150 netral, 325 negatif) | 63 halaman. Semua bertanggal 1–20 Jun 2025, dan jumlah per periode sama dengan grafik tren. Ulasan negatif terbagi ke empat topik: 117, 91, 65, dan 52 |
| Shopee | 2.000 | Tanpa tanggal. 30 ulasan negatif tidak bertopik, jadi baris Topik tidak tampil di Detail Ulasannya. Sebagian tanpa rating |
| Traveloka | 650 | 520 bertanggal dan 130 tanpa tanggal, sesuai catatan di tab Sentimen |
| Flip | 120 | Tanpa tanggal dan tanpa rating, seperti file CSV yang hanya berisi kolom `ulasan` |
| Blibli (`gagal@contoh.com`) | 500 | Ulasan akun lain, untuk menguji bahwa datanya tidak bisa dibuka akun demo |

- Contoh ulasan yang sudah ada di Detail Topik, misalnya "Kode OTP sering tidak masuk, jadi tidak bisa login.", tetap ada dan menjadi bagian dari ulasan Gojek.
- Beberapa ulasan sengaja punya rating yang tidak sejalan dengan sentimennya, misalnya teks positif dengan rating 2. Ini memperlihatkan aturan 7.3: rating tidak dipakai untuk menentukan label.
- Ulasan dibuat saat pertama kali diminta, bukan saat aplikasi dibuka.

## Susunan kode

```text
lib/fitur/ulasan/                         BARU
  presenter/
    presenter_daftar_ulasan.dart           cari, filter, halaman berikutnya
  tampilan/
    daftar_ulasan.dart                     kolom cari, chip, kartu, keadaan.
                                           Dipakai tab Ulasan dan Ulasan Topik
    halaman_ulasan_topik.dart
    halaman_detail_ulasan.dart
    kartu_ulasan.dart                      PINDAH dari analisis/tampilan/
    pilihan_sentimen.dart                  chip Semua, Positif, Netral, Negatif
    kontrak_ulasan.dart
lib/fitur/analisis/model/
  hasil_ulasan.dart                        BARU   HasilUlasan
  ulasan_contoh.dart                       BARU   pembuat ulasan contoh
  ulasan.dart                              UBAH   idTopik, namaTopik
  layanan_analisis.dart                    UBAH   ambilUlasan()
  layanan_analisis_contoh.dart             UBAH
  data_contoh.dart                         UBAH   contoh Detail Topik diambil dari ulasan
lib/fitur/analisis/tampilan/halaman_detail_analisis.dart   UBAH   tab Ulasan
lib/fitur/topik/tampilan/
  halaman_detail_topik.dart                UBAH   tombol, kartu dapat ditekan
  daftar_topik.dart                        UBAH   ArgumenDetailTopik membawa Analisis
lib/inti/kolom_cari.dart                   BARU   PINDAH dari Daftar Analisis
lib/aplikasi/rute.dart, aplikasi.dart      UBAH   ulasanTopik dan detailUlasan
```

Ulasan dijadikan fitur sendiri karena punya presenter dan halaman sendiri. Datanya tetap di `analisis/model/`, karena berasal dari layanan yang sama, sama seperti fitur topik.

## Usulan yang perlu disetujui

1. **Fitur `ulasan/` dan halaman Ulasan Topik.** "Lihat semua ulasan topik ini" membuka halaman baru Ulasan Topik, bukan pindah ke tab Ulasan. Alasannya, Detail Topik juga bisa dibuka dari menu Topik, yang tidak punya tab.
2. **Tombol filter di desain 12 tidak dibuat.** Chip sentimen sudah cukup untuk PRD 7.5.
3. **Kartu ulasan mengikuti desain 12.** Satu bintang dan angka, teks paling banyak 4 baris, dan berlaku juga di Detail Topik.
4. **Skor di Detail Ulasan.** Usulan saya: tampilkan sebagai "Keyakinan AI 92%", dengan arti "seberapa yakin model terhadap label ini". Alasannya, US-03 meminta pengguna bisa memeriksa hasil prediksi, dan skor membantu menilai label yang meragukan. Jika Anda lebih memilih menunggu arti `skor` ditetapkan di PRD, baris ini tidak dibuat dan kolomnya tidak ditambahkan ke model.
5. **Pemuatan bertahap otomatis**, 20 ulasan per halaman, dengan jeda 0,4 detik untuk kata kunci.
6. **Ulasan contoh dibuat oleh kode** dengan jumlah yang cocok dengan tab lain, seperti tabel Data contoh.

## Daftar pengujian

Ditulis sebelum kodenya.

**Layanan contoh**

- Jumlah ulasan setiap sentimen sama dengan hasil sentimen di daftar analisis. Jumlah ulasan setiap topik sama dengan angka topiknya, dan jumlah ulasan bertanggal per periode sama dengan titik tren.
- Halaman 1 berisi 20 ulasan, halaman terakhir berisi sisanya, dan `adaLagi` bernilai `false` di halaman terakhir.
- Kata kunci tidak membedakan huruf besar dan spasi di ujung. Sentimen, topik, dan kata kunci dapat digabung.
- Urutan dari tanggal terbaru, dan yang tanpa tanggal di akhir.
- Analisis akun lain, analisis yang sudah dihapus, dan topik dari analisis lain dijawab tidak ditemukan. Belum masuk dijawab belum masuk.
- Contoh ulasan di Detail Topik adalah ulasan yang juga ada di Daftar Ulasan, paling banyak lima.
- Tidak ada ulasan yang menyimpan nama penulis.

**Presenter**

- Memuat, belum ada ulasan, tidak ditemukan, gagal lalu Coba lagi, dan ada data.
- Halaman berikutnya ditambahkan di bawah, tidak dimuat dua kali, dan berhenti saat habis.
- Gagal di halaman berikutnya tidak menghapus ulasan yang sudah tampil.
- Kata kunci yang diketik cepat hanya dikirim sekali. Jawaban untuk kata kunci lama dibuang.
- Mengganti chip mengulang dari halaman 1.
- Halaman yang sudah ditutup tidak diperintah lagi.

**Alur layar**

- Tab Ulasan Gojek menampilkan kartu dan "1.250 ulasan".
- Chip Negatif menampilkan "325 ulasan ditemukan". Kata kunci "otp" menemukan ulasan OTP. Kata kunci acak menampilkan "Tidak ada ulasan yang cocok".
- Menggulir ke bawah menambah kartu.
- Kartu negatif bertopik membuka Detail Ulasan dengan baris Topik. Kartu positif tidak punya baris Topik. Tulisan "Kategori" tidak ada di mana pun.
- Detail Topik membuka Ulasan Topik berisi 117 ulasan negatif, tanpa chip sentimen.
- Flip menampilkan kartu tanpa bintang dan tanpa tanggal.
- Gagal halaman berikutnya bisa dicoba lagi.
- Semua halaman baru dapat dipakai di layar 320 x 568, layar mendatar, huruf 2x, dan saat keyboard terbuka.

Pengujian lama tetap dijalankan. Setelah itu dijalankan `flutter analyze`, `flutter test`, build APK, uji dengan merusak kode secara sengaja, dan perbandingan gambar dengan desain 12 dan 13.

## File yang dibuat/diubah

Pada tahap rencana ini hanya laporan ini yang dibuat.

Saat dikerjakan:

- **README baru:** `lib/fitur/ulasan/` beserta `presenter/` dan `tampilan/`. Isinya menjelaskan pemuatan bertahap, cara mendeteksi daftar yang hampir habis digulir, jeda kata kunci, dan cara membuang jawaban lama.
- **README diperbarui:** `lib/fitur/analisis/` dan subfoldernya, `lib/fitur/topik/` dan subfoldernya, `lib/fitur/`, `lib/inti/`, `lib/aplikasi/`, `lib/`, `test/`, `mobile/`, dan README utama.
- **Laporan hasil:** `012-daftar-ulasan.md`.

## Cara menjalankan

Belum ada yang dapat dijalankan pada tahap rencana.

## Hasil pengujian

Belum ada pengujian. Yang diperiksa hanya hitungan data contoh di tabel Data contoh: jumlah ulasan per sentimen sama dengan hasil sentimen di data contoh Tahap 4, dan jumlah per periode tren Gojek dan Traveloka sama dengan totalnya.

## Kendala

- Desain tidak menggambarkan halaman Ulasan Topik, keadaan selain ada data, dan pemuatan halaman berikutnya. Bentuknya mengikuti gaya halaman yang sudah ada.
- Parameter `/api/v1/reviews` dan arti `skor` adalah usulan karena belum diatur di PRD.

## Langkah berikutnya

Menunggu persetujuan, terutama untuk keenam usulan di atas.
