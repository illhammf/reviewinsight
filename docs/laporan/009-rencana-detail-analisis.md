# Laporan 009: Rencana Detail Analisis

Tanggal: 13 Desember 2026

Status: **Menunggu persetujuan.** Belum ada kode yang ditulis.

## Yang dikerjakan

- Membaca ulang PRD versi 1.3 bagian 2.1, 4, 5.4, 5.5, 6.1, 6.3, 7.3 sampai 7.5, 8, 9, 10, dan 11.
- Membandingkannya dengan desain 09 sampai 13 dan kode hasil Tahap 3.
- Menyusun rencana Mobile Tahap 4.

PRD 1.3 sudah memperbaiki tiga catatan di laporan 008: database MariaDB, kolom `dibuat_pada` di tabel `analisis`, dan alamat `/api/v1/settings`.

## Ketidakcocokan yang ditemukan

Tidak ada yang diperbaiki diam-diam. Kolom "Usulan" hanya berlaku jika Anda setujui.

### PRD dengan desain

| No | Hal | PRD | Desain | Usulan |
|---|---|---|---|---|
| 1 | Dasar topik | Hanya ulasan negatif, persentase dari jumlah ulasan negatif (7.4) | Desain 11 menjumlahkan topik menjadi 1.250, yaitu semua ulasan. "Masalah Login 325 ulasan (26%)" sama dengan seluruh ulasan negatif | Ikuti PRD. Angka contoh dibuat baru, dan setiap kartu menulis "117 ulasan negatif (36%)" |
| 2 | Topik "Lainnya" | Tidak disebut | Ada, berisi 375 ulasan | Tidak dibuat di data contoh. Jika nanti backend menghasilkannya, ia tampil seperti topik biasa |
| 3 | Ulasan negatif yang tidak masuk topik | Jumlah semua topik **tidak melebihi** ulasan negatif (11 nomor 5). Artinya boleh ada sisa | Tidak digambar | Jika ada sisa, tampilkan satu kalimat, misalnya "30 ulasan negatif tidak masuk topik mana pun" |
| 4 | Ikon topik | Nama topik dibentuk dari kata kunci dan bisa diganti admin (7.4) | Setiap topik punya ikon sendiri, misalnya gembok untuk login | Ikon tidak bisa ditebak dari nama buatan AI. Lingkarannya diisi nomor urut 1, 2, 3 |
| 5 | Tren waktu | "Perubahan jumlah ulasan berdasarkan waktu" (2.1 dan PB-18) | Desain 10 hanya punya garis positif dan negatif, tanpa keterangan warna dan angka sumbu | Tiga garis (positif, netral, negatif), keterangan warna, dan angka tertinggi di sumbu tegak |
| 6 | Jumlah setiap sentimen | Jumlah **dan** persentase (7.3) | Desain 10 hanya persentase | Tambahkan "775 ulasan" di bawah nama sentimen |
| 7 | Keterbatasan AI | Wajib diberi keterangan (9) | Tidak ada di desain 09 sampai 11 | Tambahkan "Hasil prediksi AI dapat keliru." di setiap tab |
| 8 | Intisari Analisis | Tidak disebut | Ada di desain 09, berupa kalimat | Disusun dari angka dengan aturan tetap, bukan dibuat oleh AI. Aturannya ada di bawah |
| 9 | Detail Topik | Ada di sitemap (6.1) dan rancangan GraphQL (5.5.2) | Tidak ada di desain 09 sampai 13 | Bentuk sederhananya ada di bawah |
| 10 | Logo di kepala halaman | Tidak ada data logo aplikasi | Logo Gojek | Tetap memakai logo ReviewInsight, seperti keputusan di laporan 007 |
| 11 | Keterangan di kepala halaman | - | "1.250 ulasan • 20 Jun 2025" | Memakai format Daftar Analisis: "Gojek • 1.250 ulasan • 20 Jun 2025" |
| 12 | Nama untuk topik di Detail Ulasan | Topik | Desain 13 menulis "Kategori" | Dibahas di tahap Ulasan. Tidak dikerjakan sekarang |

### Di dalam PRD

| No | Bagian | Masalah |
|---|---|---|
| 13 | 5.4.3 langkah 1, 7, dan 8 | Menulis unggah lewat dashboard web dan Flutter hanya memakai REST. Ini bertentangan dengan 6.3, 5.5.3, dan paragraf tepat di bawahnya, yang menulis unggah dari aplikasi dan Flutter memakai GraphQL untuk ringkasan, sentimen, dan topik |
| 14 | PB-30 | Nama fiturnya "Aplikasi membuat konten saat offline". Kemungkinan maksudnya "memuat" |

### Lain-lain

- Status Proses (PRD 6.1) untuk analisis yang belum selesai masih berupa penanda. Usulan: dikerjakan bersama halaman unggah, karena keduanya satu alur.
- File PRD 1.3 di `docs/` dimiliki `root`, sedangkan file lain dimiliki akun Anda. File itu tidak saya ubah. Jika ingin disamakan:

  ```bash
  sudo chown ilhamfirmansyah: "docs/PRD_REVIEWINSIGHT (Sistem Analisis Ulasan Aplikasi Mobile Berbahasa Indonesia Berbasis Sentimen dan Topik Keluhan) 1-3 - Ilham Firmansyah.pdf"
  ```

## Alur halaman

```text
Beranda, Daftar Analisis ──(analisis selesai)──> Detail Analisis
                         └─(belum selesai)────> Status Proses*
Detail Analisis
├── Ringkasan
├── Sentimen
├── Topik ──> Detail Topik
└── Ulasan*
Menu bawah Topik ──> Detail Topik

* penanda sementara
```

Detail Analisis dan Detail Topik dibuka di atas menu bawah, sehingga menu bawah tidak terlihat. Ini sesuai desain 09.

## Rancangan setiap halaman

### Kepala Detail Analisis

Logo, nama analisis, keterangan, dan label "Data contoh". Di bawahnya empat tab: Ringkasan, Sentimen, Topik, dan Ulasan. Tab dapat ditekan atau digeser.

### Tab Ringkasan (desain 09)

```text
Distribusi Sentimen
   ( donat 1.250 Ulasan )   ● Positif (62%)
                            ● Netral (12%)
                            ● Negatif (26%)
┌ Intisari Analisis ─────────────────────────────┐
│ Sebagian besar ulasan bernada positif (62%).   │
│ Keluhan yang paling sering muncul adalah       │
│ Masalah Login, yaitu 36% dari ulasan negatif.  │
└────────────────────────────────────────────────┘
Hasil prediksi AI dapat keliru.
```

Aturan intisari:

| Keadaan | Kalimat pertama |
|---|---|
| Satu sentimen lebih dari 50% | "Sebagian besar ulasan bernada positif (62%)." |
| Tidak ada yang lebih dari 50% | "Sentimen terbanyak adalah netral (45%)." |
| Dua sentimen sama besar | "Ulasan positif dan negatif sama banyak (40%)." |

| Keadaan topik | Kalimat kedua |
|---|---|
| Topik dibentuk | "Keluhan yang paling sering muncul adalah Masalah Login, yaitu 36% dari ulasan negatif." |
| Ulasan negatif kurang dari 20 | "Topik keluhan tidak dibentuk karena ulasan negatifnya kurang dari 20." |

Pada layar sempit atau huruf besar, keterangan warna pindah ke bawah donat.

### Tab Sentimen (desain 10)

```text
Distribusi Sentimen
  62%        12%        26%
 [████]     [██]       [███]
 Positif    Netral     Negatif
 775 ulasan 150 ulasan 325 ulasan

Tren Sentimen
 ● Positif  ● Netral  ● Negatif
 (grafik garis, sumbu bawah: 1 Jun, 5 Jun, 9 Jun, 13 Jun, 17 Jun)
Hasil prediksi AI dapat keliru.
```

Aturan tren waktu:

| Keadaan | Yang tampil |
|---|---|
| Semua ulasan bertanggal | Grafik |
| Sebagian ulasan bertanggal | Grafik dan catatan "Dihitung dari 520 dari 650 ulasan yang memiliki tanggal." |
| Tidak ada tanggal | Kalimat "Tren waktu tidak ditampilkan karena file tidak memiliki tanggal ulasan." |
| Tanggal hanya mencakup satu periode | Kalimat "Tren waktu membutuhkan tanggal dari minimal dua periode." |

Setiap titik adalah jumlah ulasan dalam satu periode, misalnya empat hari. Panjang periode ditentukan backend. Aplikasi hanya menggambar titik yang diterimanya.

### Tab Topik (desain 11, disesuaikan dengan PRD)

```text
Daftar Topik
Persentase dihitung dari 325 ulasan negatif.
┌──────────────────────────────────────────┐
│ (1)  Masalah Login                    >  │
│      117 ulasan negatif (36%)            │
└──────────────────────────────────────────┘
│ (2)  Performa Aplikasi                >  │
...
Hasil prediksi AI dapat keliru.
```

Jika ulasan negatif kurang dari 20, daftar diganti penjelasan:

> **Topik belum dibentuk**
> Ulasan negatif pada analisis ini hanya 12. Topik keluhan dibentuk jika ada minimal 20 ulasan negatif.

### Tab Ulasan

Penanda: "Daftar ulasan dibuat pada tahap berikutnya."

### Detail Topik (usulan bentuk sederhana)

```text
←          Detail Topik
Masalah Login
Ulasan Gojek • 117 ulasan negatif • 36% dari ulasan negatif

Kata kunci
[login] [otp] [masuk] [akun]

Contoh ulasan
┌──────────────────────────────────────────┐
│ ★ 1                                      │
│ "Kode OTP sering tidak masuk, jadi tidak │
│  bisa login."                            │
│ 18 Jun 2025                              │
└──────────────────────────────────────────┘
(dua kartu lagi)
Hasil prediksi AI dapat keliru. Periksa contoh ulasan untuk memastikan.
```

- Kata kunci berasal dari kolom `kata_kunci` di tabel `topik`.
- Ditampilkan paling banyak lima contoh ulasan. Tanpa nama penulis, sesuai PRD 10.
- Rating dan tanggal hanya tampil jika ada di file.
- Kartu ulasannya mengikuti gaya desain 12, agar bisa dipakai lagi di tahap Ulasan.
- Tombol "Lihat semua ulasan topik ini" ditambahkan bersama Daftar Ulasan pada tahap berikutnya.

### Menu bawah Topik (PRD 6.1)

```text
Topik Keluhan
Dari Ulasan Gojek • 325 ulasan negatif        [Data contoh]
(daftar topik yang sama dengan tab Topik)
```

- Memakai analisis selesai yang terbaru, dengan aturan yang sama seperti Beranda. Aturannya dipindah ke satu fungsi agar keduanya tidak bisa berbeda.
- Dimuat ulang setiap tabnya dibuka. Jika Ulasan Gojek dihapus, daftar berganti ke Ulasan Shopee.
- Kartu topik membuka Detail Topik.

## Empat keadaan

| Halaman | Memuat | Kosong atau khusus | Gagal | Ada data |
|---|---|---|---|---|
| Detail Analisis | Kepala tampil, putaran di bawah tab | "Analisis tidak ditemukan" dan tombol Kembali, misalnya jika sudah dihapus dari HP lain | "Data tidak dapat dimuat" dan Coba lagi | Isi ketiga tab |
| Tab Topik | Ikut halaman | Penjelasan jika ulasan negatif kurang dari 20 | Ikut halaman | Daftar topik |
| Tren waktu | Ikut halaman | Kalimat jika tidak ada tanggal | Ikut halaman | Grafik |
| Menu Topik | Putaran | "Belum ada analisis", "Belum ada analisis yang selesai", atau penjelasan kurang dari 20 | Coba lagi | Daftar topik |
| Detail Topik | Putaran | "Topik tidak ditemukan" dan tombol Kembali | Coba lagi | Kata kunci dan contoh ulasan |

## Data contoh

Analisis milik akun demo tetap sama, ditambah satu analisis untuk mencoba keadaan kurang dari 20 ulasan negatif.

| Analisis | Ulasan negatif | Topik (dari ulasan negatif) | Tren waktu |
|---|---|---|---|
| Gojek | 325 | Masalah Login 117 (36%), Performa Aplikasi 91 (28%), Fitur Pembayaran 65 (20%), Tampilan & Desain 52 (16%) | Semua bertanggal, 5 periode 4 hari dari 1 sampai 20 Jun |
| Shopee | 600 | Pengiriman Lambat 210 (35%), Pembayaran Gagal 150 (25%), Aplikasi Lambat 120 (20%), Layanan Pelanggan 90 (15%). Sisa 30 (5%) tidak masuk topik | Tidak ada tanggal |
| Traveloka | 130 | Pengembalian Dana 52 (40%), Perubahan Jadwal 39 (30%), Aplikasi Error 39 (30%) | 520 dari 650 bertanggal |
| **Flip (baru)** | 12 | Tidak dibentuk | Tidak ada tanggal |
| Blibli (akun `gagal@contoh.com`) | 125 | Pengiriman Terlambat 50 (40%), Promo Tidak Berlaku 45 (36%), Aplikasi Lambat 30 (24%) | Tidak ada tanggal |

Ulasan Flip: 12 Jun 2025, selesai, 120 ulasan, yaitu 90 positif, 18 netral, dan 12 negatif. Tanggalnya lebih lama daripada Gojek, jadi Beranda dan menu Topik tidak berubah.

Setiap topik punya 3 contoh ulasan buatan dan 3 sampai 4 kata kunci. Semua teksnya karangan dan bukan ulasan sungguhan. Karena itu label "Data contoh" juga tampil di Detail Analisis, Detail Topik, dan menu Topik.

Aturan yang dijaga:

- Jumlah semua topik tidak melebihi ulasan negatif (PRD 11 nomor 5).
- Analisis dengan ulasan negatif kurang dari 20 tidak punya topik (PRD 7.4).
- Jumlah ulasan di tren tidak melebihi jumlah ulasan bertanggal, dan jumlah itu tidak melebihi total.
- Persentase topik dihitung dari ulasan negatif. Jika tidak ada sisa, jumlahnya tepat 100%.

## Susunan kode

```text
lib/fitur/analisis/
  model/
    persentase.dart          BARU   bagiPersen(): sisa pembulatan dibagi adil
    rincian_analisis.dart    BARU   topik dan tren milik satu analisis
    ulasan.dart              BARU   satu ulasan: teks, rating, tanggal, sentimen
    detail_topik.dart        BARU   kata kunci dan contoh ulasan
    data_contoh.dart         BARU   isi data contoh, dipisah agar layanan tetap pendek
    analisis.dart            UBAH   persen memakai bagiPersen(), tambah analisisSelesaiTerbaru()
    layanan_analisis.dart    UBAH   tambah ambilRincian() dan ambilDetailTopik()
    layanan_analisis_contoh.dart UBAH
  presenter/
    presenter_detail_analisis.dart  BARU
    intisari.dart                   BARU   menyusun kalimat intisari
  tampilan/
    halaman_detail_analisis.dart    BARU   kepala dan tab
    tab_ringkasan.dart, tab_sentimen.dart   BARU
    grafik_donat.dart, grafik_batang.dart, grafik_tren.dart   BARU
    kontrak_detail_analisis.dart    BARU
lib/fitur/topik/                    BARU
  presenter/  presenter_topik_terbaru.dart, presenter_detail_topik.dart
  tampilan/   halaman_topik.dart, halaman_detail_topik.dart, daftar_topik.dart,
              kartu_ulasan.dart, kontrak_topik.dart
lib/fitur/beranda/presenter/presenter_beranda.dart   UBAH   memakai analisisSelesaiTerbaru()
lib/aplikasi/   rute.dart (detailTopik), aplikasi.dart, kerangka_utama.dart   UBAH
```

Topik dijadikan fitur sendiri karena punya menu sendiri. Datanya tetap di `analisis/model/`, karena berasal dari layanan yang sama. Tab Topik di Detail Analisis memakai `daftar_topik.dart` dari folder `topik/`.

Antarmuka layanan bertambah dua fungsi:

```dart
abstract interface class LayananAnalisis {
  Future<List<Analisis>> ambilDaftar();
  Future<void> hapus(int id);

  /// Topik dan tren milik analisis [id]. Hanya untuk analisis yang selesai.
  Future<RincianAnalisis> ambilRincian(int id);

  /// Kata kunci dan contoh ulasan milik topik [idTopik].
  Future<DetailTopik> ambilDetailTopik(int idTopik);
}
```

Seperti sebelumnya, keduanya tidak menerima email. Analisis atau topik milik akun lain ditolak sebagai "tidak ditemukan". Saat memakai API, keduanya diisi lewat GraphQL sesuai PRD 5.5.3.

Pembentukan topik memakai sealed class, sama seperti status analisis:

```dart
sealed class TopikKeluhan {}
class TopikDibentuk extends TopikKeluhan { final List<Topik> daftar; }
class TopikTidakDibentuk extends TopikKeluhan {}
```

Dengan begitu, tampilan wajib menangani kedua kemungkinan.

**Grafik digambar sendiri dengan `CustomPainter`, tanpa package baru.** Donat, batang, dan garis cukup sederhana. Package grafik seperti `fl_chart` membuat aplikasi lebih besar dan menyembunyikan cara kerjanya. Setiap grafik diberi label untuk pembaca layar, misalnya "Positif 62 persen, 775 ulasan".

## Daftar pengujian

Ditulis sebelum kodenya.

**Hitungan**

- `bagiPersen` berjumlah 100 jika tidak ada sisa, dan tidak lebih dari 100 jika ada sisa. Total 0 menghasilkan semua 0.
- Persentase sentimen yang lama tetap sama setelah memakai `bagiPersen`.
- `analisisSelesaiTerbaru` melewati analisis yang menunggu, diproses, dan gagal.

**Layanan contoh**

- Rincian dan detail topik milik akun lain ditolak.
- Data contoh memenuhi semua aturan di bagian Data contoh.
- Flip tidak punya topik, Shopee tidak punya tren, dan Traveloka punya catatan sebagian bertanggal.

**Presenter**

- Detail Analisis: memuat, ada data, gagal lalu Coba lagi, tidak ditemukan, dan halaman yang sudah ditutup tidak diperintah lagi.
- Intisari: ketiga aturan kalimat pertama dan kedua aturan kalimat kedua.
- Tren: keempat keadaan.
- Menu Topik: kosong, belum ada yang selesai, kurang dari 20, gagal, dan ada data. Memakai analisis yang sama dengan Beranda.
- Detail Topik: memuat, ada data, gagal, dan tidak ditemukan.

**Alur layar**

- Dari Daftar Analisis, Gojek membuka Detail Analisis dengan empat tab.
- Tab Topik menulis "dari ulasan negatif", dan persentasenya sesuai.
- Kartu topik membuka Detail Topik, lalu tombol kembali kembali ke tab Topik.
- Shopee menampilkan kalimat tanpa tren dan kalimat sisa 30 ulasan.
- Flip menampilkan penjelasan, bukan topik.
- Menu Topik menampilkan topik Gojek. Setelah Gojek dihapus, menampilkan topik Shopee.
- Label "Data contoh" tidak muncul saat memakai layanan API.
- Semua halaman baru dapat dipakai di layar 320 x 568, layar mendatar, dan huruf 2x.

Pengujian lama tetap dijalankan. Setelah itu dijalankan `flutter analyze`, `flutter test`, build APK, uji dengan merusak kode secara sengaja, dan perbandingan gambar dengan desain 09 sampai 11.

## File yang dibuat/diubah

Pada tahap rencana ini hanya laporan ini yang dibuat.

Saat dikerjakan:

- **README baru:** `lib/fitur/topik/` beserta `presenter/` dan `tampilan/`. Isinya menjelaskan `TabBar`, `CustomPainter`, dan cara menggambar grafik langkah demi langkah.
- **README diperbarui:** `lib/fitur/analisis/` dan ketiga subfoldernya, `lib/fitur/`, `lib/fitur/beranda/presenter/`, `lib/aplikasi/`, `lib/`, `test/`, `mobile/`, dan README utama.
- **Laporan hasil:** `010-detail-analisis.md`.

## Cara menjalankan

Belum ada yang dapat dijalankan pada tahap rencana.

## Hasil pengujian

Belum ada pengujian. Yang diperiksa hanya hitungan data contoh: jumlah topik setiap analisis tidak melebihi ulasan negatifnya, dan persentase di tabel Data contoh sesuai dengan pembagiannya.

## Kendala

- Desain tidak menggambarkan Detail Topik, sisa ulasan tanpa topik, keadaan tanpa tanggal, dan ketiga keadaan selain ada data. Bentuknya mengikuti gaya halaman yang sudah ada.
- Aturan intisari dan tampilan tren adalah usulan karena tidak diatur di PRD.

## Langkah berikutnya

Menunggu persetujuan, terutama untuk enam hal ini:

1. Topik mengikuti PRD dengan angka contoh baru, tanpa "Lainnya", dengan nomor urut sebagai pengganti ikon, dan dengan kalimat untuk sisa ulasan negatif.
2. Tren waktu memakai tiga garis dan keterangan warna. Jika tidak ada tanggal, yang tampil adalah kalimat penjelasan.
3. Bentuk Detail Topik seperti di atas.
4. Intisari disusun dari angka dengan aturan tetap.
5. Grafik digambar sendiri, tanpa package baru.
6. Analisis contoh Flip ditambahkan untuk keadaan kurang dari 20 ulasan negatif.
