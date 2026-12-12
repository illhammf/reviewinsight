# Tampilan Akun

`halaman_masuk.dart` hanya menampilkan tulisan "Halaman Masuk". File ini akan diganti dengan formulir sesuai `docs/design/05-Login.png`, dengan satu perbedaan: kolom pertama hanya menerima email, bukan username.

Saat menggantinya, pertahankan nama kelas `HalamanMasuk`. Dengan begitu, rutenya di `lib/aplikasi/aplikasi.dart` tidak perlu diubah:

```dart
Rute.masuk: (_) => const HalamanMasuk(),
```
