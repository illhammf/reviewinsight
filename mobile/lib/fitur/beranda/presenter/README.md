# Presenter Beranda

`presenter_beranda.dart` menjalankan tombol Keluar: meminta layanan mengakhiri sesi, lalu kembali ke halaman Masuk.

Pengguna tetap dikeluarkan walaupun layanan bermasalah, misalnya saat tidak ada internet. Ketukan kedua diabaikan.

```dart
await presenter.keluar(); // tampilan menerima perintah bukaMasuk()
```

File ini diubah saat Beranda mulai mengambil data analisis.
