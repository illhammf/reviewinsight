# Tampilan Beranda

- `halaman_beranda.dart` menampilkan "Halo, nama!" dan tombol Keluar. Isinya akan diganti sesuai desain 07.
- `kontrak_beranda.dart` berisi perintah yang boleh diberikan presenter, saat ini hanya `bukaMasuk()`.

Halaman ini membutuhkan data pengguna, jadi dibuka dengan `arguments`:

```dart
Navigator.pushNamedAndRemoveUntil(
  context,
  Rute.beranda,
  (_) => false,
  arguments: pengguna,
);
```

`(_) => false` menutup semua halaman sebelumnya, sehingga tombol kembali tidak membuka halaman Masuk lagi.
