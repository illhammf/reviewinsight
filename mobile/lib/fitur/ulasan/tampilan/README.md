# Tampilan Ulasan

Daftar ulasan mengikuti `docs/design/12-Daftar Ulasan.png`, dan Detail Ulasan mengikuti `docs/design/13-Detail Ulasan.png`. Perbedaannya dengan desain dijelaskan di bagian akhir README ini.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `kontrak_ulasan.dart` | Perintah yang boleh diberikan presenter, dan `KeadaanBerikutnya` untuk bagian bawah daftar | Presenter memerlukan perintah baru |
| `daftar_ulasan.dart` | Kolom cari, chip, jumlah, kartu, dan bagian bawah dalam satu daftar gulir. Dipakai tab Ulasan dan Ulasan Topik | Susunan daftar atau cara memuat berikutnya berubah |
| `kartu_ulasan.dart` | Satu kartu ulasan. Juga `LabelSentimen` dan `Bintang`, yang dipakai Detail Ulasan | Isi kartu berubah |
| `pilihan_sentimen.dart` | Empat chip: Semua, Positif, Netral, Negatif | Pilihan saringan berubah |
| `pilihan_topik.dart` | Tombol filter topik di samping kolom cari dan lembar pilihan topik yang muncul dari bawah | Cara memilih topik berubah |
| `halaman_ulasan_topik.dart` | Halaman Ulasan Topik dan `ArgumenUlasanTopik` | Isi kepala halaman berubah |
| `halaman_detail_ulasan.dart` | Halaman Detail Ulasan dan `ArgumenDetailUlasan` | Baris keterangan ulasan berubah |

## Satu daftar untuk dua tempat

`DaftarUlasan` memuat datanya sendiri lewat presenter, jadi cukup ditaruh di tempat yang membutuhkannya:

```dart
// Di tab Ulasan, Detail Analisis
DaftarUlasan(analisis: analisis, layanan: layanan, sliverAwal: [...])

// Di halaman Ulasan Topik. Chip sentimen tidak tampil karena semua
// ulasan topik bernada negatif.
DaftarUlasan(analisis: analisis, layanan: layanan, idTopik: 41, kepala: ...)
```

Seluruh isinya, mulai dari kolom cari sampai catatan AI, berada dalam **satu** `CustomScrollView`. Jadi kolom cari ikut tergulir ke atas bersama ulasan, dan layar kecil tetap punya ruang untuk membaca.

## Lembar pilihan topik

`bukaPilihanTopik()` membuka lembar dari bawah layar dengan `showModalBottomSheet`, lalu menunggu pilihan pengguna:

```dart
final pilihan = await bukaPilihanTopik(context, topik, terpilih);
// null       → lembar ditutup tanpa memilih, tidak ada yang berubah
// semuaTopik → "Semua topik" (angka 0)
// angka lain → nomor topik yang dipilih
```

Hasil `null` sudah dipakai untuk "ditutup tanpa memilih". Karena itu "Semua topik" diberi angka khusus `semuaTopik = 0`, yang tidak mungkin menjadi nomor topik sungguhan.

Isinya memakai `RadioGroup` dan `RadioListTile`. Lingkaran pilihan membuat jelas bahwa hanya satu topik yang bisa dipilih. Lembar langsung tertutup begitu satu topik ditekan, jadi tidak perlu tombol Terapkan. Di bawahnya ada catatan "Topik hanya berisi ulasan negatif." agar perpindahan chip ke Negatif tidak mengejutkan.

Tombol filter berwarna ungu penuh saat ada topik terpilih, dan keterangan untuk pembaca layar menyebut topiknya, misalnya "Filter topik, Masalah Login dipilih".

## Mendeteksi daftar hampir habis

Halaman berikutnya diminta saat sisa daftar di bawah layar kurang dari 300 piksel. Sisa itu dibaca dari `ScrollMetrics.extentAfter`:

```text
┌──────────────┐  ← awal daftar
│ extentBefore │     bagian yang sudah lewat di atas layar
├──────────────┤
│    layar     │
├──────────────┤
│ extentAfter  │     bagian yang belum terlihat di bawah layar
└──────────────┘  ← akhir daftar
```

Ada dua saat pemeriksaan:

1. **Saat digulir.** `NotificationListener<ScrollNotification>` menerima kabar setiap kali daftar bergerak. Hanya kabar dengan `depth == 0` yang dipakai, yaitu kabar dari daftar ini sendiri. Kabar dari widget di dalamnya yang juga bisa digulir, misalnya teks panjang di kolom cari yang bergeser mendatar, diabaikan.
2. **Setelah ulasan baru tampil.** Di tablet atau layar mendatar, 20 ulasan bisa saja belum memenuhi layar. Daftar tidak bisa digulir, jadi cara pertama tidak pernah terjadi dan halaman berikutnya tidak pernah diminta. Karena itu setiap `tampilkanUlasan()` juga memeriksa sisa daftar dengan `addPostFrameCallback`, yaitu setelah Flutter selesai menata layar. Jika diperiksa sebelumnya, ukuran daftar masih ukuran isi lama.

Posisi gulir pada cara kedua diambil dengan `Scrollable.maybeOf()` dari sebuah `GlobalKey` di bagian atas daftar, karena daftar ini tidak memakai `ScrollController` sendiri. Di dalam `NestedScrollView`, daftar di setiap tab memang tidak boleh punya pengendali sendiri, karena pengendalinya diatur oleh `NestedScrollView`.

`ScrollMetricsNotification` sengaja tidak dipakai. Kabar ini dikirim saat ukuran daftar berubah, tetapi isinya kadang masih ukuran sebelum ulasan baru ditata, sehingga halaman 2 langsung diminta tepat setelah halaman 1 datang. Kabar ini juga tidak dikirim sama sekali jika daftar tidak bisa digulir.

Pemeriksaan boleh terjadi berkali-kali. Presenter yang memastikan hanya satu permintaan berjalan dalam satu waktu.

## Bagian bawah daftar

| Keadaan | Yang terlihat |
|---|---|
| Masih ada halaman | Ruang kosong setinggi putaran |
| Sedang memuat | Putaran kecil |
| Gagal | "Ulasan berikutnya gagal dimuat" dan tombol Coba lagi |
| Habis | "Semua ulasan sudah ditampilkan." |

Saat masih ada halaman, yang ditampilkan ruang kosong, bukan putaran. `SliverMainAxisGroup` menyusun bagian bawah walaupun belum terlihat, dan putaran yang tersembunyi tetap berputar sehingga menghabiskan baterai.

## Tab tetap diingat

Di Detail Analisis, berpindah dari tab Ulasan ke tab Ringkasan biasanya membuang isi tab Ulasan. Saat kembali, ulasan dimuat lagi dari halaman pertama dan kata kunci hilang. Untuk mencegahnya, daftar memakai `AutomaticKeepAliveClientMixin`:

```dart
class _DaftarUlasanState extends State<DaftarUlasan>
    with AutomaticKeepAliveClientMixin, PenampilRincian {
  @override
  bool get wantKeepAlive => true; // jangan dibuang saat tabnya tidak terlihat

  @override
  Widget build(BuildContext context) {
    super.build(context); // wajib dipanggil agar permintaan di atas berlaku
    ...
  }
}
```

Kata kunci, chip yang dipilih, ulasan yang sudah dimuat, dan posisi gulir tetap ada saat pengguna kembali ke tab Ulasan.

## Membuka Detail Ulasan

Kartu ulasan membuka Detail Ulasan dengan argumen:

```dart
Navigator.pushNamed(
  context,
  Rute.detailUlasan,
  arguments: ArgumenDetailUlasan(
    ulasan: ulasan,
    namaAplikasi: 'Gojek',
    dataContoh: true,
  ),
);
```

Detail Ulasan tidak meminta data ke layanan, karena semua isinya sudah ada di `Ulasan`. Kartu contoh ulasan di Detail Topik juga membuka halaman ini.

Setiap baris keterangan hanya ditampilkan jika datanya ada:

| Baris | Disembunyikan jika |
|---|---|
| Tanggal | Ulasan tidak bertanggal |
| Topik | Ulasan bukan negatif, atau tidak masuk topik mana pun |
| Aplikasi | Selalu tampil |
| Keyakinan model | Model tidak mengirim angkanya |

Arti keyakinan model dijelaskan di [README fitur ulasan](../README.md).

## Bintang untuk pembaca layar

`Bintang` menampilkan ikon bintang dan angka, misalnya "★ 4". Pembaca layar membacakannya sebagai "Rating 4 dari 5", bukan "bintang 4", lewat `Semantics(label: ..., excludeSemantics: true)`. `excludeSemantics` membuat ikon dan angka di dalamnya tidak dibacakan dua kali. Ukuran ikon ikut membesar jika huruf diperbesar di pengaturan HP, lewat `MediaQuery.textScalerOf(context).scale(24)`.

Ulasan tanpa rating tidak menampilkan bintang sama sekali.

## Perbedaan dengan desain 12 dan 13

| Bagian | Desain | Aplikasi | Alasan |
|---|---|---|---|
| Tombol saringan | Ikon saringan di samping kolom cari | Tidak ada | Saringan sentimen sudah ada lewat chip. Saringan topik (PRD 7.5) dibuka dari Detail Topik, lewat "Lihat semua ulasan topik ini" |
| Warna chip | Chip Positif yang tidak dipilih hijau muda, Netral dan Negatif abu-abu | Chip terpilih ungu, semua yang tidak dipilih abu-abu | Chip hijau yang tidak dipilih mudah dikira sedang dipilih. Warna sentimen cukup dipakai label di kartu |
| Jumlah ulasan | Tidak ada | "1.250 ulasan" atau "12 ulasan ditemukan" | Pengguna tahu berapa banyak yang cocok sebelum menggulir |
| Nama kelompok | Baris "Kategori" | Baris "Topik", disembunyikan jika ulasan tidak punya topik | PRD memakai istilah topik (7.4), sedangkan "kategori" di PRD berarti kategori sentimen (7.3) |
| Keyakinan model | Tidak ada | "Keyakinan model 92%", disembunyikan jika kosong | Kolom `skor` di PRD 8 berisi probabilitas model untuk label terpilih, bukan jaminan prediksinya benar. Artinya ditulis di catatan bawah |
| Catatan AI | Tidak ada | "Hasil prediksi AI dapat keliru." | PRD 9 |
| Data contoh | Tidak ada | Label "Data contoh" | Data masih buatan |
| Ulasan Topik | Tidak ada halamannya | Halaman sendiri | Detail Topik bisa dibuka dari menu Topik, yang tidak punya tab Ulasan |
