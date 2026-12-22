# Tampilan Analisis

Halaman Daftar Analisis mengikuti `docs/design/08-Daftar Analisis.png`. Label status, alasan gagal, dan tombol titik tiga ditambahkan karena ada di PRD, tetapi tidak digambar di desain.

Halaman Detail Analisis mengikuti desain 09, 10, dan 11. Perbedaannya dengan desain dijelaskan di bagian akhir README ini.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `halaman_daftar_analisis.dart` | Judul, kolom cari, daftar kartu, dan pertanyaan sebelum menghapus. Memuat ulang saat tab dibuka dan saat pengguna kembali dari halaman lain (`aktif` dan `versiData`, sama seperti [Beranda](../../beranda/tampilan/README.md)) | Susunan halaman berubah |
| `kartu_analisis.dart` | Satu kartu, beserta baris "Gojek • 1.250 ulasan • 20 Jun 2025" | Isi kartu berubah |
| `label_status.dart` | Tulisan dan warna setiap status | Warna atau nama status berubah |
| `keadaan_muat.dart` | Tampilan memuat, kosong, dan gagal | Kalimat atau tombolnya berubah |
| `kontrak_analisis.dart` | Perintah yang boleh diberikan presenter | Presenter memerlukan perintah baru |
| `halaman_detail_analisis.dart` | Bilah judul, kepala analisis, empat tab, dan isi setiap tab. Isi tab Ulasan adalah `DaftarUlasan` dari [tampilan ulasan](../../ulasan/tampilan/README.md), yang juga menerima daftar topik untuk tombol filter topik | Tab ditambah atau dikurangi |
| `kepala_analisis.dart` | Logo, nama, dan keterangan analisis di atas tab | Isi bagian atas berubah |
| `tab_ringkasan.dart` | Donat, keterangan warnanya, kotak intisari, keterangan file, dan catatan AI | Isi tab Ringkasan berubah |
| `catatan_berkas.dart` | Ikon dan kalimat keterangan file hasil unggahan, dari `kalimatBerkas()` | Tampilan keterangan file berubah |
| `tab_sentimen.dart` | Grafik batang, keterangan warna, grafik tren atau penjelasannya | Isi tab Sentimen berubah |
| `grafik_donat.dart` | Diagram donat yang digambar sendiri | Bentuk donat berubah |
| `grafik_batang.dart` | Tiga batang dari `Container` biasa | Bentuk batang berubah |
| `grafik_tren.dart` | Grafik garis yang digambar sendiri | Bentuk grafik tren berubah |
| `tanda_warna.dart` | Warna setiap sentimen dan bulatan keterangannya | Warna sentimen berubah |
| `keadaan_rincian.dart` | Tampilan memuat, gagal, dan tidak ditemukan untuk halaman rincian. Dipakai juga oleh daftar ulasan | Kalimat atau tombolnya berubah |
| `kontrak_detail_analisis.dart` | Perintah untuk Detail Analisis dan dua keadaan tren | Presenter memerlukan perintah baru |

## Mixin untuk keadaan halaman

Beranda dan Daftar Analisis menampilkan putaran, pesan kosong, dan pesan gagal yang sama. Kodenya ditulis sekali di `PenampilKeadaan`, lalu dipakai dengan `with`:

```dart
class _HalamanBerandaState extends State<HalamanBeranda>
    with PenampilKeadaan
    implements TampilanBeranda {
```

`PenampilKeadaan` adalah **mixin**, yaitu kumpulan fungsi yang dititipkan ke kelas lain. Mixin dipakai karena halaman sudah memakai `extends State`, sedangkan Dart hanya mengizinkan satu `extends`.

Di dalam `build`, halaman cukup menyebutkan isi saat datanya ada:

```dart
susunKeadaan(
  saatCobaLagi: _presenter.muat,
  adaData: _susunDaftar,
)
```

Detail Analisis, Detail Topik, dan daftar ulasan memakai mixin kedua, `PenampilRincian`. Isinya serupa, tetapi keadaan kosong diganti **tidak ditemukan**, dengan tombol Kembali.

## Menampilkan dan menyusun ulang

`setState()` memberi tahu Flutter bahwa data berubah dan halaman perlu digambar lagi. Karena itu setiap perintah dari presenter berakhir dengan `setState()` atau `tampilkanData()`, yang memanggil `setState()` di dalamnya.

## Pertanyaan sebelum menghapus

`konfirmasiHapus()` menunggu jawaban dari dialog. Hasilnya `true` hanya jika pengguna menekan **Hapus**. Menekan **Batal**, area luar dialog, atau tombol kembali di HP dianggap batal.

## Menambah pilihan di titik tiga

Tambahkan satu `PopupMenuItem` di `_tombolPilihan()` dalam `kartu_analisis.dart`:

```dart
PopupMenuItem(
  onTap: saatDiubah,
  child: const Text('Ubah nama'),
),
```

`saatDiubah` adalah parameter baru, dibuat dengan cara yang sama seperti `saatDihapus`.

## Layar kecil dan huruf besar

Tombol Analisis Baru tetap berada di bawah daftar. Jika ruangnya sempit, misalnya saat keyboard terbuka, tombol ikut digulir agar kartu tetap terlihat. Label status turun ke baris berikutnya jika nama analisisnya panjang.

## Susunan Detail Analisis

```text
Scaffold
├── BilahJudul                        "Detail Analisis" dan panah kembali
└── DefaultTabController              mengingat tab yang dipilih
    └── NestedScrollView
        ├── kepala (ikut tergulir)    KepalaAnalisis
        ├── kepala (menempel)         TabBar: Ringkasan, Sentimen, Topik, Ulasan
        └── isi                       TabBarView, satu CustomScrollView per tab
```

- **`DefaultTabController`** menyimpan tab yang sedang dipilih. `TabBar` dan `TabBarView` di bawahnya otomatis memakai pengendali yang sama, sehingga menekan tab menggeser isinya, dan menggeser isi memindahkan garis bawah tab.
- **`NestedScrollView`** menggabungkan dua guliran. Saat isi tab digulir ke atas, kepala analisis ikut tergulir keluar, sedangkan deretan tab tetap menempel karena `pinned: true`.
- **`SliverOverlapAbsorber`** dan **`SliverOverlapInjector`** dipakai berpasangan. Yang pertama mencatat tinggi deretan tab yang menempel, yang kedua memberi ruang sebesar itu di setiap tab. Tanpa keduanya, bagian atas isi tab tertutup deretan tab.
- **`PageStorageKey`** membuat posisi gulir setiap tab diingat saat berpindah tab.
- Setiap tab dibungkus `Builder`. `SliverOverlapInjector` membutuhkan `context` yang berada di dalam `NestedScrollView`, sedangkan `context` milik halaman berada di luarnya. `Builder` memberi `context` baru di tempat yang tepat.
- Tab Ulasan berbeda dari tiga tab lain. Isinya `DaftarUlasan`, yang memuat datanya sendiri, sehingga tidak perlu menunggu topik dan tren selesai dimuat. `SliverOverlapInjector` dititipkan lewat parameter `sliverAwal`.

Keempat tab dibuat sama lebar seperti desain 09. Jika nama tab terpanjang tidak muat, misalnya di layar 320 piksel atau huruf diperbesar, deretannya berubah menjadi bisa digeser. Lebar nama tab diukur dengan `TextPainter`, lengkap dengan pembesaran huruf dari pengaturan HP.

## Menggambar grafik sendiri dengan CustomPainter

Grafik tidak memakai package. Donat dan tren digambar dengan **`CustomPainter`**, yaitu kelas yang menerima kanvas kosong lalu menggambar di atasnya. Contoh paling sederhana:

```dart
class PelukisLingkaran extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final kuas = Paint()..color = Colors.green;
    canvas.drawCircle(size.center(Offset.zero), 40, kuas);
  }

  @override
  bool shouldRepaint(PelukisLingkaran lama) => false;
}

// Dipakai seperti widget biasa:
CustomPaint(size: const Size(100, 100), painter: PelukisLingkaran())
```

- `paint()` dipanggil setiap kali gambar perlu dibuat. `size` adalah ukuran kanvas, dan titik (0, 0) berada di pojok kiri atas.
- `Paint` adalah kuas: warna, tebal garis, dan apakah bentuknya diisi atau hanya garis tepi.
- `shouldRepaint()` menjawab apakah gambar perlu dibuat ulang saat widget disusun ulang. Jawab `true` hanya jika datanya berubah, agar HP tidak bekerja sia-sia.

**Donat** (`grafik_donat.dart`) terdiri dari tiga busur dengan `canvas.drawArc()`. Busur pertama dimulai dari arah jam 12, yaitu sudut `-pi / 2`. Panjang setiap busur sebanding dengan jumlahnya: `2 * pi * jumlah / total`. Busur berikutnya dimulai tepat di ujung busur sebelumnya.

**Tren** (`grafik_tren.dart`) digambar dalam empat langkah:

1. Menentukan nilai puncak sumbu tegak, dibulatkan ke atas agar mudah dibaca. Contohnya 180 menjadi 200.
2. Menghitung posisi setiap titik. Posisi mendatar mengikuti tanggal, dan posisi tegak mengikuti jumlah ulasan. Karena titik (0, 0) di atas, nilai besar justru digambar dengan y kecil: `y = bawah - (bawah - atas) * nilai / puncak`.
3. Menggambar garis bantu abu-abu, angka 0 dan puncak, lalu tanggal di bawah. Tulisan di kanvas memakai `TextPainter`. Tanggal yang akan bertumpukan dilewati.
4. Menggambar tiga garis dengan `Path`, lalu bulatan di setiap titik. Netral digambar lebih dulu agar berada di belakang.

**Batang** (`grafik_batang.dart`) cukup memakai `Container` yang tingginya sebanding dengan jumlah, jadi tidak perlu `CustomPainter`.

Garis dan warna tidak bisa dibacakan pembaca layar. Karena itu setiap grafik diberi `Semantics` berisi kalimat angkanya, misalnya "Tren sentimen. 1 Jun: positif 130, netral 28, negatif 50. ...". Setiap warna juga selalu disertai tulisan, agar dapat dibaca oleh orang yang sulit membedakan warna.

## Perbedaan dengan desain 09, 10, dan 11

| Bagian | Desain | Aplikasi | Alasan |
|---|---|---|---|
| Logo | Logo Gojek | Logo ReviewInsight | Data analisis tidak berisi logo aplikasi yang diulas |
| Keterangan | "1.250 ulasan • 20 Jun 2025" | "Gojek • 1.250 ulasan • 20 Jun 2025" | Sama dengan kartu Daftar Analisis, karena nama analisis bisa diisi bebas dan tidak selalu menyebut aplikasinya |
| Intisari | Menyebut dua topik | Menyebut topik terbanyak, dari aturan tetap | Intisari disusun dari angka, bukan oleh AI |
| Tren | Dua garis tanpa keterangan warna | Tiga garis dengan keterangan warna | Sentimen netral juga ditampilkan |
| Topik | Ikon per topik, persen dari semua ulasan, kartu "Lainnya" | Nomor urut, persen dari ulasan negatif, kalimat sisa ulasan | PRD 7.4: topik hanya dari ulasan negatif |
| Catatan AI | Tidak ada | "Hasil prediksi AI dapat keliru." di tab Ringkasan, Sentimen, dan Topik | PRD 9 |
| Data contoh | Tidak ada | Label "Data contoh" | Data masih buatan |
