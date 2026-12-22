# Tampilan Topik

Halaman dan widget untuk topik keluhan.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `daftar_topik.dart` | Kartu topik, keterangan persentase, dan sisa ulasan negatif. Dipakai tab Topik dan menu Topik | Isi kartu atau kalimatnya berubah |
| `halaman_topik.dart` | Menu Topik di menu bawah | Susunan menu Topik berubah |
| `halaman_detail_topik.dart` | Detail Topik, beserta `ArgumenDetailTopik` yang dikirim saat halaman dibuka. Kartu contohnya memakai `KartuUlasan` dari [tampilan ulasan](../../ulasan/tampilan/README.md) | Isi Detail Topik berubah |
| `kontrak_topik.dart` | Perintah yang boleh diberikan kedua presenter topik | Presenter memerlukan perintah baru |

## Satu widget untuk dua tempat

`DaftarTopik` tidak memuat data sendiri. Widget ini hanya menerima topik, lalu menggambarnya. Karena itu ia bisa ditaruh di mana saja:

```dart
// Di tab Topik, Detail Analisis
DaftarTopik(topik: _topik, analisis: analisis, judul: 'Daftar Topik')

// Di menu Topik. Judul tidak perlu, karena halamannya sudah berjudul.
DaftarTopik(topik: topik, analisis: analisis)
```

Isinya dipilih dengan `switch` pada sealed class `TopikKeluhan`:

| Data | Yang tampil |
|---|---|
| `TopikTidakDibentuk` | "Topik belum dibentuk", lalu alasannya. Jika tidak ada ulasan negatif sama sekali, kalimatnya berbeda |
| `TopikDibentuk` dengan daftar kosong | "Belum ada topik keluhan" |
| `TopikDibentuk` berisi topik | Keterangan persentase, kartu setiap topik, dan jumlah ulasan negatif yang tidak masuk topik |

## Membuka Detail Topik

Kartu topik membuka halaman dengan rute bernama dan sebuah argumen:

```dart
Navigator.pushNamed(
  context,
  Rute.detailTopik,
  arguments: ArgumenDetailTopik(
    topik: topik,
    persen: 36,
    analisis: analisis,
  ),
);
```

Nama, jumlah, dan persentase sudah diketahui dari daftar, jadi ikut dikirim. Detail Topik hanya meminta kata kunci dan contoh ulasan ke layanan. Rute ini didaftarkan di `lib/aplikasi/aplikasi.dart`.

Yang dikirim adalah data `Analisis` utuh, bukan hanya namanya. Detail Topik membutuhkan tiga hal darinya: nama analisis untuk kepala halaman, nomornya untuk membuka Ulasan Topik, dan nama aplikasinya untuk baris Aplikasi di Detail Ulasan. Karena itu `DaftarTopik` juga menerima `analisis`, lalu meneruskannya.

## Nomor urut sebagai pengganti ikon

Desain 11 memberi setiap topik ikon, misalnya gembok untuk Masalah Login. Nama topik dibuat oleh AI sehingga tidak bisa ditebak, jadi ikon diganti nomor urut. Nomor 1 adalah topik dengan ulasan negatif terbanyak. Pembaca layar mendengar "Peringkat 1".

## Menu Topik memuat ulang

`HalamanTopik` memuat ulang setiap kali tab Topik dibuka lagi, dan setiap kali pengguna kembali dari halaman lain saat tab Topik aktif (`versiData` berubah), lewat `didUpdateWidget`, sama seperti Beranda. Pengguna juga bisa menarik halaman ke bawah untuk memuat ulang.
