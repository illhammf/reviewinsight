# Model Analisis

Bagian ini menyediakan data analisis. Tidak ada kode tampilan di sini.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `analisis.dart` | Bentuk data: analisis, status, hasil sentimen, dan `KeteranganBerkas` (jumlah ulasan diterima dan baris yang dilewati). Juga `analisisSelesaiTerbaru()`, yang dipakai Beranda dan menu Topik | Ada keterangan baru tentang analisis |
| `rincian_analisis.dart` | Topik keluhan dan tren waktu satu analisis | Detail Analisis membutuhkan data baru |
| `detail_topik.dart` | Kata kunci dan contoh ulasan satu topik | Detail Topik membutuhkan data baru |
| `ulasan.dart` | Satu ulasan: teks, sentimen, rating, tanggal, topik, dan keyakinan model (`skor`) | Ulasan punya keterangan baru. Nama pengulas tidak boleh ditambahkan (PRD 10) |
| `hasil_ulasan.dart` | Satu halaman ulasan, jumlah semua yang cocok, dan tanda masih ada halaman berikutnya | Server mengirim keterangan baru tentang halaman |
| `persentase.dart` | Fungsi `bagiPersen()` untuk membagi 100% tanpa selisih pembulatan | Jarang. Aturan pembulatannya sudah diuji |
| `berkas_csv.dart` | `BerkasCsv`, nama dan isi file yang dipilih pengguna | Jarang |
| `layanan_analisis.dart` | Daftar kemampuan yang harus disediakan backend, termasuk `unggah()` dan `ambilAnalisis()`, serta kesalahan `GagalAnalisis` dan `DatasetDitolak` | Halaman memerlukan kemampuan baru |
| `layanan_analisis_contoh.dart` | Pengganti backend untuk sementara, termasuk pencarian dan pembagian halaman ulasan | Cara memeriksa pemilik data atau menyaring ulasan berubah |
| `data_contoh.dart` | Isi data contoh: analisis, rinciannya, bahan kalimat setiap topik (`topikContoh`), dan analisis yang ulasannya tanpa rating (`tanpaRatingContoh`) | Anda ingin menambah atau mengubah data contoh |
| `ulasan_contoh.dart` | Membuat ribuan ulasan contoh dari potongan kalimat | Cara membuat ulasan contoh berubah |
| `unggahan_contoh.dart` | Tiruan backend untuk file yang diunggah: memeriksa ulang, membersihkan baris, menyimpan di memori, dan mengubah status menurut waktu. **Hapus saat backend ada** | Aturan pembersihan di PRD berubah |
| `pengolah_contoh.dart` | Tiruan model AI: menebak sentimen dari daftar kata, membentuk topik dari kamus kecil, dan menyusun tren. **Hapus saat backend ada** | Anda ingin hasil contoh yang lain |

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

## Ulasan diambil per halaman

`ambilUlasan()` tidak mengembalikan semua ulasan, tetapi satu halaman berisi paling banyak 20:

```dart
final hasil = await layanan.ambilUlasan(
  4,                         // nomor analisis Gojek
  kataKunci: 'otp',          // kosong berarti tanpa kata kunci
  sentimen: Sentimen.negatif, // null berarti semua sentimen
  idTopik: 41,               // null berarti semua topik
  halaman: 2,                // dimulai dari 1
);

hasil.daftar;  // ulasan ke-21 sampai ke-40 yang cocok
hasil.total;   // jumlah semua ulasan yang cocok, misalnya 57
hasil.adaLagi; // true, karena 40 < 57
```

Halaman, kata kunci, sentimen, dan topik dikirim sebagai parameter, sehingga pada backend sungguhan penyaringan dilakukan di server. HP hanya menerima 20 ulasan, bukan ribuan.

Urutannya selalu dari tanggal terbaru, ulasan tanpa tanggal di akhir, lalu nomor ulasan terkecil sebagai penentu kedua. Alasan penentu kedua dijelaskan di [README fitur ulasan](../../ulasan/README.md).

## Keyakinan model pada setiap ulasan

`Ulasan.skor` adalah angka 0 sampai 1, yaitu peluang yang diberikan model untuk label yang dipilihnya. Nilai 0.92 berarti model memberi 92% kepada label itu. Angka ini **bukan** jaminan labelnya benar. Nilainya `null` jika model tidak mengirimnya, dan barisnya tidak ditampilkan. Penjelasan lengkapnya ada di [README fitur ulasan](../../ulasan/README.md).

## Ulasan contoh dibuat oleh kode

Gojek saja punya 1.250 ulasan, jadi ulasan contoh tidak ditulis satu per satu. `buatUlasanContoh()` di `ulasan_contoh.dart` menyusunnya dalam lima langkah:

1. **Kerangka.** Untuk setiap titik tren, dibuat ulasan sebanyak angka di titik itu, dengan hari yang diacak di dalam periodenya. Sisanya tidak bertanggal. Contohnya Traveloka: 520 bertanggal, 130 tidak.
2. **Nomor dan rating.** Kerangka diacak menjadi urutan baris file, lalu diberi nomor. Rating mengikuti sentimen (positif 4-5, netral 3, negatif 1-2), tetapi satu dari 25 sengaja tidak sejalan, seperti ulasan sungguhan.
3. **Topik.** Ulasan negatif dibagi ke topik sesuai jumlah setiap topik. Masalah Login mendapat tepat 117 ulasan. Sisanya tidak bertopik.
4. **Urutan.** Kerangka diurutkan dengan aturan yang sama seperti `ambilUlasan()`.
5. **Teks.** Setiap teks disusun dari tiga potongan: pembuka, kalimat dasar, dan penutup. Cara memilihnya seperti odometer, yaitu penghitung kilometer dengan beberapa roda angka:

```text
urutan 0   ""        + "Kode OTP sering tidak masuk..."  + ""
urutan 1   ""        + "Tiap buka aplikasi disuruh..."   + ""
...                    (roda dasar berputar dulu)
urutan 5   "Kecewa. " + "Kode OTP sering tidak masuk..."  + ""
...                    (setelah roda dasar habis, roda pembuka maju satu)
```

Selama urutannya kurang dari hasil kali panjang ketiga daftar, tidak ada dua ulasan yang teksnya sama, sesuai PRD 7.2 yang membuang ulasan kembar. Jika potongan kalimatnya tidak cukup, kode langsung berhenti dengan `StateError`, sehingga kesalahan ketahuan di pengujian.

Pengacaknya memakai `Random(idAnalisis)`. Angka di dalam kurung disebut **benih**. Pengacak dengan benih yang sama selalu menghasilkan urutan angka yang sama, jadi ulasan contoh tidak berubah setiap kali aplikasi dibuka. Pengujian pun bisa memeriksanya.

Semua teks ulasan contoh adalah karangan, bukan ulasan sungguhan.

## Pengguna hanya melihat datanya sendiri

`ambilDaftar()`, `hapus(id)`, `ambilRincian(id)`, `ambilDetailTopik(id)`, dan `ambilUlasan(id)` tidak menerima email. Layananlah yang mencari tahu siapa yang sedang masuk, sehingga halaman tidak bisa meminta data milik orang lain. Pada layanan contoh, jawabannya berasal dari `penggunaAktif`. Pada API, jawabannya berasal dari token.

Layanan contoh juga memeriksa bahwa rincian, detail topik, dan ulasan yang diminta milik pengguna yang sedang masuk. Analisis yang sudah dihapus dianggap tidak ditemukan. Topik milik analisis lain juga dianggap tidak ditemukan, walaupun pemiliknya sama.

Pemeriksaan di HP saja tidak cukup. Backend tetap wajib memeriksa pemilik data pada setiap permintaan.

## Unggahan contoh

Selama backend belum ada, file yang diunggah di aplikasi diproses oleh dua file tiruan. Keduanya sengaja dipisah dari data contoh lain, agar mudah dihapus bersama saat backend siap.

```text
LayananAnalisisContoh.unggah()
  └── UnggahanContoh.unggah()           unggahan_contoh.dart
        ├── periksa nama dan file lagi   (seperti backend, tidak percaya aplikasi)
        ├── bersihkanBaris()             baris kosong, rating, tanggal, duplikat
        ├── tidak ada ulasan tersisa? ──> DatasetDitolak
        └── simpan di memori, status Menunggu

LayananAnalisisContoh.ambilAnalisis(id)
  └── status dihitung dari umur unggahan
        0–2 detik   Menunggu
        2–6 detik   Diproses
        6 detik ke atas, lalu olahUlasan()  pengolah_contoh.dart
              ├── ada teks ──> Selesai, dengan sentimen, topik, dan tren
              └── hanya emoji atau tanda baca ──> Gagal
```

Status tidak disimpan, melainkan **dihitung** setiap kali diminta, dari selisih waktu sekarang dan waktu unggah. Waktu sekarang diambil dari fungsi `sekarang` yang diberikan saat layanan dibuat. Aplikasi memakai `DateTime.now`. Pengujian memakai waktu tiruan yang bisa dimajukan sesuka hati, sehingga tidak perlu menunggu 6 detik sungguhan:

```dart
var waktu = DateTime(2026, 12, 13, 10);
final layanan = LayananAnalisisContoh(sekarang: () => waktu, ...);
// unggah...
waktu = waktu.add(const Duration(seconds: 7));   // langsung Selesai
```

Hasil olahan dibuat sekali saja, saat pertama kali dibutuhkan, dengan `late final`:

```dart
late final HasilOlahan? olahan = olahUlasan(id, ulasan);
```

`late final` dengan nilai awal berarti nilainya baru dihitung saat pertama dibaca, lalu disimpan. Pembacaan berikutnya memakai hasil yang sama, termasuk jika hasilnya `null`.

Aturan pembersihan baris di `bersihkanBaris()` adalah aturan backend menurut PRD 7.2, dan ditulis lengkap di [`docs/contoh_csv/README.md`](../../../../../docs/contoh_csv/README.md). Duplikat berarti teks ulasan, rating, **dan** tanggal sama, sehingga "bagus" dengan rating atau tanggal berbeda tetap diterima.

`pengolah_contoh.dart` hanya meniru AI. Sentimen ditebak dari daftar kata seperti "bagus" dan "lemot", dengan kata penyangkal seperti "tidak" membalik artinya. Topik hanya dibentuk jika ulasan negatif minimal 20 (PRD 7.4), dari kamus empat topik: Masalah Login, Performa Aplikasi, Pembayaran, dan Tampilan. Tren dikelompokkan per hari jika rentangnya paling lama 31 hari, per minggu jika paling lama 26 minggu, dan per bulan jika lebih lama. Hasilnya cukup untuk mencoba alur aplikasi, tetapi jauh dari model AI sungguhan.

Nomor unggahan dimulai dari 100, agar tidak bertabrakan dengan analisis contoh bawaan. Nomor ulasan dan topiknya dibuat dari nomor analisis (`id × 10.000` untuk ulasan dan `id × 100` untuk topik), sehingga dari nomor topik saja layanan bisa tahu analisis pemiliknya.

## Mengganti data contoh dengan API

1. Buat kelas `LayananAnalisisApi` yang memakai `implements LayananAnalisis`.
2. Panggil REST API di `ambilDaftar()` dan `hapus()`. Daftarnya harus dimulai dari yang terbaru, karena Beranda dan menu Topik mengandalkan urutan itu.
3. Panggil GraphQL API di `ambilRincian()` dan `ambilDetailTopik()`, sesuai pembagian di PRD 5.5.3. Urutkan topik dari yang paling banyak.
4. Panggil REST API `/api/v1/reviews` di `ambilUlasan()`. PRD 5.5.1 belum menulis parameternya. Usulannya `analysis_id`, `q`, `sentiment`, `topic_id`, dan `page`, dengan urutan seperti di atas. Ubah jawaban server menjadi `HasilUlasan`.
5. Jika server menjawab bahwa analisis atau topik tidak ada, lempar `GagalAnalisis(JenisGagalAnalisis.tidakDitemukan)`.
6. Kirim file di `unggah()` ke `POST /api/v1/datasets` sebagai `multipart/form-data` berisi `nama`, `nama_aplikasi`, dan `file`. Jawaban 201 diubah menjadi `Analisis` dengan `KeteranganBerkas` dari `jumlah_ulasan`, `baris_kosong`, `ulasan_duplikat`, `rating_tidak_sesuai`, dan `tanggal_tidak_sesuai`. Jawaban 422 diubah menjadi `DatasetDitolak(pesan, petunjuk: petunjuk)`. Bentuk lengkapnya ada di [`docs/contoh_csv/README.md`](../../../../../docs/contoh_csv/README.md).
7. Panggil `GET /api/v1/analyses/{id}` di `ambilAnalisis()`. Status Proses memanggilnya setiap 3 detik.
8. Ganti `LayananAnalisisContoh(...)` di `lib/main.dart` dengan kelas tersebut, lalu hapus `unggahan_contoh.dart`, `pengolah_contoh.dart`, dan file data contoh lain beserta pengujiannya.

Presenter dan halaman tidak perlu diubah. Label "Data contoh" hilang dengan sendirinya, karena hanya muncul untuk layanan yang memakai `PunyaDataContoh`. Jangan memakai antarmuka itu pada layanan API.
