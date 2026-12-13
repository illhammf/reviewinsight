# Tampilan Beranda

| File | Penjelasan | Diubah jika |
|---|---|---|
| `halaman_beranda.dart` | Sapaan, ringkasan, kartu Analisis Terbaru, dan tombol | Susunan atau tulisan halaman berubah |
| `kartu_angka.dart` | Empat kartu angka | Isi atau bentuk kartunya berubah |
| `kontrak_beranda.dart` | Perintah yang boleh diberikan presenter | Presenter memerlukan perintah baru |

Beranda adalah bagian dari menu bawah, jadi dibuka lewat `KerangkaUtama`. Setelah berhasil masuk, halaman Masuk membuka rutenya sambil mengirim data pengguna:

```dart
Navigator.pushNamedAndRemoveUntil(
  context,
  Rute.beranda,
  (_) => false,
  arguments: pengguna,
);
```

`(_) => false` menutup semua halaman sebelumnya, sehingga tombol kembali tidak membuka halaman Masuk lagi.

## Memuat ulang saat tab dibuka

```dart
@override
void didUpdateWidget(HalamanBeranda lama) {
  super.didUpdateWidget(lama);
  if (widget.aktif && !lama.aktif) _presenter.muat();
}
```

Flutter menjalankan `didUpdateWidget` setiap kali halaman menerima parameter baru. Jika sebelumnya `aktif` bernilai `false` dan sekarang `true`, berarti pengguna baru saja kembali ke tab ini.

Data juga dapat dimuat ulang dengan menarik halaman ke bawah, lewat `RefreshIndicator`.

## Kartu angka di layar sempit

`LayoutBuilder` memberi tahu lebar yang tersedia. Jika tulisan "Total Ulasan" tidak muat dalam seperempat lebar itu, kartunya disusun menjadi dua baris berisi dua. Hal yang sama terjadi saat pengguna memperbesar huruf di pengaturan HP.

Kepala halaman memakai `Wrap`, yaitu baris yang menurunkan isinya jika tidak muat. Karena itu label "Data contoh" pindah ke bawah nama aplikasi pada layar kecil.
