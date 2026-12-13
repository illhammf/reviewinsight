# Model Analisis

Bagian ini menyediakan data analisis. Tidak ada kode tampilan di sini.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `analisis.dart` | Bentuk data: analisis, status, dan hasil sentimen. Juga `analisisSelesaiTerbaru()`, yang dipakai Beranda dan menu Topik | Ada keterangan baru tentang analisis |
| `rincian_analisis.dart` | Topik keluhan dan tren waktu satu analisis | Detail Analisis membutuhkan data baru |
| `detail_topik.dart` | Kata kunci dan contoh ulasan satu topik | Detail Topik membutuhkan data baru |
| `ulasan.dart` | Satu ulasan dan pilihan sentimennya | Ulasan punya keterangan baru, misalnya nama pengulas |
| `persentase.dart` | Fungsi `bagiPersen()` untuk membagi 100% tanpa selisih pembulatan | Jarang. Aturan pembulatannya sudah diuji |
| `layanan_analisis.dart` | Daftar kemampuan yang harus disediakan backend | Halaman memerlukan kemampuan baru, misalnya unggah |
| `layanan_analisis_contoh.dart` | Pengganti backend untuk sementara | Cara memeriksa pemilik data berubah |
| `data_contoh.dart` | Isi data contoh: tujuh analisis, rinciannya, dan contoh ulasan | Anda ingin menambah atau mengubah data contoh |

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

## Topik keluhan memakai sealed class juga

Topik keluhan juga punya dua kemungkinan yang isinya berbeda:

```dart
sealed class TopikKeluhan { final int jumlahNegatif; }

class TopikDibentuk extends TopikKeluhan { final List<Topik> daftar; }
class TopikTidakDibentuk extends TopikKeluhan {}
```

`TopikTidakDibentuk` dipakai jika ulasan negatifnya kurang dari `TopikKeluhan.batasMinimal`, yaitu 20 (PRD 7.4). Bentuk ini lebih jujur daripada daftar kosong. Daftar kosong bisa berarti "AI tidak menemukan topik", sedangkan `TopikTidakDibentuk` berarti "topik memang tidak dicari". Halaman wajib menangani keduanya, karena `switch` menolak jika salah satunya terlupa.

`RincianAnalisis` menggabungkan topik dengan `Tren`. Nilai `tren` boleh `null`, artinya file ulasan tidak punya tanggal sama sekali.

## Persentase tanpa selisih pembulatan

Pembulatan biasa kadang menghasilkan jumlah yang janggal. Contohnya 1 positif, 1 netral, dan 1 negatif: masing-masing 33,33%, dibulatkan menjadi 33%, dan jumlahnya hanya 99%.

Karena itu `bagiPersen()` di `persentase.dart` menghitungnya dalam dua langkah:

1. Bulatkan semua nilai ke bawah: 33, 33, 33. Jumlahnya 99, jadi masih sisa 1.
2. Berikan sisanya kepada nilai dengan angka di belakang koma terbesar. Hasilnya 34, 33, 33.

Fungsi yang sama dipakai untuk persentase topik, dengan satu tambahan. Topik tidak selalu mencakup semua ulasan negatif, jadi sisanya ikut dihitung sebagai bagian tersembunyi. Contohnya Shopee punya 600 ulasan negatif, dan empat topiknya mencakup 570. Bagian tersembunyinya 30 ulasan, atau 5%. Keempat topik berjumlah 95%, bukan dipaksa menjadi 100%.

```dart
bagiPersen([1, 1, 1], 3);  // [34, 33, 33]
bagiPersen([210, 150, 120, 90], 600);  // [35, 25, 20, 15], sisanya 5%
```

`total` juga tidak disimpan, tetapi dihitung dari ketiga sentimen. Dengan begitu, total tidak mungkin berbeda dari jumlahnya.

## Pengguna hanya melihat datanya sendiri

`ambilDaftar()`, `hapus(id)`, `ambilRincian(id)`, dan `ambilDetailTopik(id)` tidak menerima email. Layananlah yang mencari tahu siapa yang sedang masuk, sehingga halaman tidak bisa meminta data milik orang lain. Pada layanan contoh, jawabannya berasal dari `penggunaAktif`. Pada API, jawabannya berasal dari token.

Layanan contoh juga memeriksa bahwa rincian dan detail topik yang diminta milik pengguna yang sedang masuk. Analisis yang sudah dihapus dianggap tidak ditemukan.

Pemeriksaan di HP saja tidak cukup. Backend tetap wajib memeriksa pemilik data pada setiap permintaan.

## Mengganti data contoh dengan API

1. Buat kelas `LayananAnalisisApi` yang memakai `implements LayananAnalisis`.
2. Panggil REST API di `ambilDaftar()` dan `hapus()`. Daftarnya harus dimulai dari yang terbaru, karena Beranda dan menu Topik mengandalkan urutan itu.
3. Panggil GraphQL API di `ambilRincian()` dan `ambilDetailTopik()`, sesuai pembagian di PRD 5.5.3. Urutkan topik dari yang paling banyak.
4. Jika server menjawab bahwa analisis atau topik tidak ada, lempar `GagalAnalisis(JenisGagalAnalisis.tidakDitemukan)`.
5. Ganti `LayananAnalisisContoh(...)` di `lib/main.dart` dengan kelas tersebut.

Presenter dan halaman tidak perlu diubah. Label "Data contoh" hilang dengan sendirinya, karena hanya muncul untuk layanan yang memakai `PunyaDataContoh`. Jangan memakai antarmuka itu pada layanan API.
