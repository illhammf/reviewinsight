# Model Analisis

Bagian ini menyediakan data analisis. Tidak ada kode tampilan di sini.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `analisis.dart` | Bentuk data: analisis, status, dan hasil sentimen | Ada data baru, misalnya daftar topik |
| `layanan_analisis.dart` | Daftar kemampuan yang harus disediakan backend | Halaman memerlukan kemampuan baru, misalnya unggah |
| `layanan_analisis_contoh.dart` | Pengganti backend untuk sementara | Anda ingin menambah data contoh |

## Status memakai sealed class

Hasil sentimen hanya ada jika analisis selesai, dan alasan hanya ada jika gagal. Aturan itu ditulis langsung dalam bentuk datanya. Contoh berikut disederhanakan:

```dart
sealed class StatusAnalisis {}

class Menunggu extends StatusAnalisis {}
class Diproses extends StatusAnalisis {}
class Selesai extends StatusAnalisis { final HasilSentimen hasil; }
class Gagal extends StatusAnalisis { final String alasan; }
```

`sealed` berarti semua jenisnya sudah pasti, yaitu empat kelas di file ini. Manfaatnya terasa saat memakai `switch`:

```dart
final tulisan = switch (analisis.status) {
  Menunggu() => 'Menunggu',
  Diproses() => 'Diproses',
  Selesai(:final hasil) => '${hasil.total} ulasan',
  Gagal(:final alasan) => alasan,
};
```

- `Selesai(:final hasil)` memeriksa statusnya sekaligus mengambil hasilnya.
- Jika salah satu status lupa ditulis, kode tidak bisa dijalankan. Kesalahan ketahuan sebelum aplikasi dipakai.
- Analisis yang masih diproses tidak mungkin menampilkan angka, karena memang tidak punya `hasil`.

## Persentase selalu berjumlah 100

Pembulatan biasa kadang menghasilkan jumlah yang janggal. Contohnya 1 positif, 1 netral, dan 1 negatif: masing-masing 33,33%, dibulatkan menjadi 33%, dan jumlahnya hanya 99%.

Karena itu `persen` menghitungnya dalam dua langkah:

1. Bulatkan semua nilai ke bawah: 33, 33, 33. Jumlahnya 99, jadi masih sisa 1.
2. Berikan sisanya kepada nilai dengan angka di belakang koma terbesar. Hasilnya 34, 33, 33.

`total` juga tidak disimpan, tetapi dihitung dari ketiga sentimen. Dengan begitu, total tidak mungkin berbeda dari jumlahnya.

## Pengguna hanya melihat datanya sendiri

`ambilDaftar()` dan `hapus(id)` tidak menerima email. Layananlah yang mencari tahu siapa yang sedang masuk, sehingga halaman tidak bisa meminta data milik orang lain. Pada layanan contoh, jawabannya berasal dari `penggunaAktif`. Pada API, jawabannya berasal dari token.

Pemeriksaan di HP saja tidak cukup. Backend tetap wajib memeriksa pemilik data pada setiap permintaan.

## Mengganti data contoh dengan API

1. Buat kelas `LayananAnalisisApi` yang memakai `implements LayananAnalisis`.
2. Panggil REST API di `ambilDaftar()` dan `hapus()`. Daftarnya harus dimulai dari yang terbaru, karena Beranda mengandalkan urutan itu.
3. Jika server menjawab bahwa analisis tidak ada, lempar `GagalAnalisis(JenisGagalAnalisis.tidakDitemukan)`.
4. Ganti `LayananAnalisisContoh(...)` di `lib/main.dart` dengan kelas tersebut.

Presenter dan halaman tidak perlu diubah. Label "Data contoh" hilang dengan sendirinya, karena hanya muncul untuk layanan yang memakai `PunyaDataContoh`. Jangan memakai antarmuka itu pada layanan API.
