# Presenter Profil

`presenter_profil.dart` menjalankan tombol Keluar: meminta layanan mengakhiri sesi, lalu kembali ke halaman Masuk. Ubah file ini saat Profil mendapat kemampuan baru, misalnya mengubah nama.

```dart
await presenter.keluar(); // tampilan menerima perintah bukaMasuk()
```

Ada dua hal yang dijaga:

- **Layanan bermasalah.** Pengguna tetap keluar walaupun tidak ada internet. Menahan seseorang di dalam akunnya lebih berisiko daripada sesi yang terlambat berakhir.
- **Ketukan ganda.** Ketukan kedua diabaikan lewat penanda `_sedangKeluar`.
