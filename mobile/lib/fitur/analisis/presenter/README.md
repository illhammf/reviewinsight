# Presenter Analisis

Keputusan untuk Daftar Analisis dan Detail Analisis dibuat di sini. File di folder ini tidak mengimpor Flutter, sehingga dapat diuji tanpa layar.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `pemuat_analisis.dart` | Cara memuat data yang sama untuk Beranda dan Daftar Analisis | Aturan memuat atau gagal berubah |
| `presenter_daftar_analisis.dart` | Mencari dan menghapus | Aturan pencarian atau hapus berubah |
| `pemuat_rincian.dart` | Cara memuat satu data rincian, dipakai Detail Analisis dan Detail Topik | Aturan memuat, gagal, atau tidak ditemukan berubah |
| `presenter_detail_analisis.dart` | Menyiapkan isi tab Ringkasan, Sentimen, dan Topik, serta memutuskan apakah tren ditampilkan | Aturan tren berubah |
| `intisari.dart` | Menyusun kalimat intisari dari angka | Kalimat intisari berubah |
| `kalimat_berkas.dart` | Mengubah `KeteranganBerkas` menjadi kalimat, misalnya "3 baris kosong dan 5 ulasan duplikat dilewati." Dipakai tab Ringkasan dan Status Proses | Kalimat keterangan file berubah |

## Satu dasar untuk dua presenter

Beranda dan Daftar Analisis sama-sama mengambil data, lalu menangani keadaan memuat dan gagal. Langkah yang sama itu ditulis sekali di `PemuatAnalisis`. Setiap presenter cukup menulis bagian yang berbeda, yaitu `susun()`:

```dart
class PresenterBeranda extends PemuatAnalisis<TampilanBeranda> {
  @override
  void susun() {
    // Pilih analisis yang selesai, lalu perintahkan tampilan.
  }
}
```

`extends` berarti `PresenterBeranda` mewarisi `muat()`, `data`, dan `tutup()` tanpa menulisnya lagi. `<TampilanBeranda>` menyebutkan halaman yang diperintah.

## Yang terjadi saat memuat

```text
muat()
├── belum ada data ──> tampilkanMemuat()
└── meminta ke layanan
    ├── berhasil ──────────────> simpan data, lalu susun()
    └── gagal
        ├── belum ada data ────> tampilkanGagal()
        └── sudah ada data ────> data lama tetap tampil, muncul pesan singkat
```

Data lama dipertahankan karena lebih berguna daripada halaman kosong, misalnya saat internet terputus sebentar.

## Jawaban lama yang datang terlambat

Permintaan ke internet tidak selalu dijawab sesuai urutan. Bayangkan kejadian ini:

1. Halaman meminta daftar. Di dalamnya masih ada Gojek.
2. Sebelum jawabannya datang, pengguna menghapus Gojek.
3. Jawaban dari langkah 1 baru tiba, sehingga Gojek muncul lagi di layar.

Untuk mencegahnya, setiap permintaan diberi nomor. Jawaban hanya dipakai jika nomornya masih yang terakhir. Pemeriksaannya ada di fungsi `_basi()`.

## Pemuat kedua untuk halaman rincian

Detail Analisis dan Detail Topik memuat **satu** data, bukan daftar. Keadaannya juga berbeda: tidak ada keadaan kosong, tetapi ada **tidak ditemukan**, misalnya jika analisisnya sudah dihapus dari HP lain. Karena itu ada dasar kedua, `PemuatRincian<T, V>`:

```dart
class PresenterDetailAnalisis
    extends PemuatRincian<RincianAnalisis, TampilanDetailAnalisis> {
  @override
  Future<RincianAnalisis> ambil() => layanan.ambilRincian(analisis.id);

  @override
  void tampilkan(RincianAnalisis data) => tampilan.tampilkanRincian(...);
}
```

`T` dan `V` disebut **generic**, yaitu tempat jenis data yang diisi belakangan. `T` adalah data yang dimuat (`RincianAnalisis` atau `DetailTopik`), dan `V` adalah halaman yang diperintah. Setiap presenter cukup mengisi dua fungsi: `ambil()` untuk meminta data dan `tampilkan()` untuk menyerahkannya.

```text
muat()
├── tampilkanMemuat()
└── ambil()
    ├── berhasil ─────────────> tampilkan(data)
    ├── tidak ditemukan ──────> tampilkanTidakDitemukan()   tombol Kembali
    └── gangguan lain ────────> tampilkanGagal()             tombol Coba lagi
```

Tidak ditemukan dibedakan dari gagal karena mencoba lagi tidak akan berhasil. Nomor permintaan juga dipakai di sini, sama seperti di `PemuatAnalisis`.

Daftar ulasan tidak memakai `PemuatRincian`, walaupun keadaannya mirip. Daftar ulasan memuat halaman demi halaman, dan halaman berikutnya yang gagal tidak boleh menghapus ulasan yang sudah tampil. Karena itu ia punya presenter sendiri di [fitur ulasan](../../ulasan/presenter/README.md). Tampilannya tetap memakai mixin `PenampilRincian` untuk keadaan halaman pertama.

## Kapan tren waktu ditampilkan

`pilihKeadaanTren()` memberi salah satu dari dua jawaban, yaitu `TrenTampil` atau `TrenTidakTampil`:

| Data tren | Hasil |
|---|---|
| Tidak ada tanggal sama sekali | Tidak tampil: "Tren waktu tidak ditampilkan karena file tidak memiliki tanggal ulasan." |
| Tanggal hanya dari satu periode | Tidak tampil, karena garis membutuhkan minimal dua titik |
| Semua ulasan bertanggal | Tampil |
| Sebagian ulasan bertanggal | Tampil dengan catatan, misalnya "Dihitung dari 520 ulasan yang memiliki tanggal, dari total 650." |

Catatan itu penting karena tanpa catatan, pengguna bisa mengira garisnya mewakili semua ulasan.

## Aturan intisari

Intisari di tab Ringkasan **tidak** dibuat oleh AI. Kalimatnya disusun dari angka dengan aturan tetap, sehingga selalu sesuai dengan grafik di atasnya. Kalimat pertama membahas sentimen:

| Keadaan | Kalimat |
|---|---|
| Ketiga sentimen sama banyak | Ulasan positif, netral, dan negatif sama banyak. |
| Dua sentimen tertinggi sama banyak | Ulasan positif dan netral sama banyak, masing-masing 5 ulasan. |
| Satu sentimen lebih dari separuh | Sebagian besar ulasan bernada positif (62%). |
| Satu sentimen terbanyak, tetapi tidak sampai separuh | Sentimen terbanyak adalah positif (40%). |

Yang dibandingkan selalu **jumlah ulasan**, bukan persentase yang sudah dibulatkan. Contohnya 1.001 positif dan 1.000 negatif sama-sama tertulis 40%, tetapi positif tetap lebih banyak. Begitu juga 501 dari 1.000 tertulis 50%, tetapi tetap lebih dari separuh. Untuk dua sentimen yang sama banyak, kalimatnya menyebut jumlah ulasan, karena persentase hasil pembulatannya bisa berbeda satu.

Kalimat kedua membahas topik keluhan terbanyak, misalnya "Keluhan yang paling sering muncul adalah Masalah Login, yaitu 36% dari ulasan negatif." Jika topik tidak dibentuk, kalimatnya menjelaskan alasannya.

## Kalimat keterangan file

`kalimatBerkas()` mengubah angka di `KeteranganBerkas` menjadi kalimat yang dibaca pengguna. Fungsi ini ada di presenter karena isinya keputusan: angka mana yang disebut dan bagaimana menyusunnya. Halaman tinggal menampilkan daftar kalimatnya.

```dart
kalimatBerkas(const KeteranganBerkas(
  jumlahUlasan: 7,
  barisKosong: 3,
  duplikat: 5,
  tanggalTidakSesuai: 2,
));
// [
//   '7 ulasan diterima.',
//   '3 baris kosong dan 5 ulasan duplikat dilewati.',
//   '2 tanggal tidak sesuai dianggap kosong. Tanggal harus berbentuk
//    YYYY-MM-DD, misalnya 2025-06-20.',
// ]
```

Aturannya:

- Angka nol tidak disebut. File yang bersih cukup bertuliskan "N ulasan diterima."
- Baris kosong dan duplikat digabung dalam satu kalimat, karena keduanya sama-sama **dilewati**.
- Rating dan tanggal yang tidak sesuai disertai bentuk yang benar. Ulasannya tetap dianalisis, tetapi pengguna perlu tahu cara memperbaiki file untuk unggahan berikutnya.

Kalimat yang sama dipakai di Status Proses dan di tab Ringkasan, jadi keduanya selalu cocok.

## Pencarian

`cari()` menyaring data yang sudah ada di HP, jadi tidak memerlukan internet. Huruf besar dan spasi di ujung diabaikan. Nama aplikasi ikut diperiksa:

```dart
presenter.cari(' GOJEK '); // menemukan "Ulasan Gojek"
```

## Catatan kesalahan

Yang ditulis ke log hanya jenis kesalahannya, lewat `runtimeType`. Isinya tidak ditulis karena bisa memuat data pengguna.
