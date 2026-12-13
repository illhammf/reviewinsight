# Presenter Beranda

`presenter_beranda.dart` hanya berisi satu keputusan, yaitu fungsi `susun()`: analisis mana yang diringkas. Ubah file ini jika aturan pemilihannya berubah.

Cara memuat, menangani kegagalan, dan menutup halaman diwarisi dari `PemuatAnalisis`. Penjelasannya ada di [README presenter analisis](../../analisis/presenter/README.md).

## Langkah di dalam susun()

1. Jika tidak ada analisis sama sekali, tampilkan keadaan kosong.
2. Hitung analisis yang masih menunggu atau diproses. Analisis gagal tidak ikut dihitung, karena tidak akan selesai dengan sendirinya.
3. Telusuri daftar dari yang terbaru. Berhenti pada analisis pertama yang selesai, lalu tampilkan ringkasannya.
4. Jika tidak ada yang selesai, beri tahu tampilan tanpa mengirim angka.

Langkah 3 memakai `if case`, yang memeriksa status sekaligus mengambil hasilnya:

```dart
if (analisis.status case Selesai(:final hasil)) {
  // hasil bisa langsung dipakai di sini
}
```
