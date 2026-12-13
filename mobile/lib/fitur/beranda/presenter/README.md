# Presenter Beranda

`presenter_beranda.dart` hanya berisi satu keputusan, yaitu fungsi `susun()`: analisis mana yang diringkas. Ubah file ini jika aturan pemilihannya berubah.

Cara memuat, menangani kegagalan, dan menutup halaman diwarisi dari `PemuatAnalisis`. Penjelasannya ada di [README presenter analisis](../../analisis/presenter/README.md).

## Langkah di dalam susun()

1. Jika tidak ada analisis sama sekali, tampilkan keadaan kosong.
2. Hitung analisis yang masih menunggu atau diproses. Analisis gagal tidak ikut dihitung, karena tidak akan selesai dengan sendirinya.
3. Cari analisis selesai yang terbaru dengan `analisisSelesaiTerbaru()`, lalu tampilkan ringkasannya. Fungsi ini ada di model analisis karena menu Topik memakai aturan yang sama.
4. Jika tidak ada yang selesai, beri tahu tampilan tanpa mengirim angka.

Di dalam `analisisSelesaiTerbaru()`, daftar ditelusuri dari yang terbaru dengan `if case`, yang memeriksa status sekaligus mengambil hasilnya:

```dart
if (analisis.status case Selesai(:final hasil)) {
  // hasil bisa langsung dipakai di sini
}
```
