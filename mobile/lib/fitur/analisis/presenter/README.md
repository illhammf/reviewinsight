# Presenter Analisis

Keputusan untuk Daftar Analisis dibuat di sini. File di folder ini tidak mengimpor Flutter, sehingga dapat diuji tanpa layar.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `pemuat_analisis.dart` | Cara memuat data yang sama untuk Beranda dan Daftar Analisis | Aturan memuat atau gagal berubah |
| `presenter_daftar_analisis.dart` | Mencari dan menghapus | Aturan pencarian atau hapus berubah |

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

## Pencarian

`cari()` menyaring data yang sudah ada di HP, jadi tidak memerlukan internet. Huruf besar dan spasi di ujung diabaikan. Nama aplikasi ikut diperiksa:

```dart
presenter.cari(' GOJEK '); // menemukan "Ulasan Gojek"
```

## Catatan kesalahan

Yang ditulis ke log hanya jenis kesalahannya, lewat `runtimeType`. Isinya tidak ditulis karena bisa memuat data pengguna.
