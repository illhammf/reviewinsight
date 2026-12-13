# Presenter Topik

Keputusan untuk menu Topik dan Detail Topik dibuat di sini. Seperti presenter lain, file di folder ini tidak mengimpor Flutter.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `presenter_topik_terbaru.dart` | Memilih analisis selesai terbaru, lalu memuat topiknya untuk menu Topik | Aturan memilih analisis berubah |
| `presenter_detail_topik.dart` | Memuat kata kunci dan contoh ulasan satu topik | Detail Topik membutuhkan data lain |

## Dua presenter, dua dasar

Kedua presenter tidak menulis cara memuat dari awal. Masing-masing mewarisi dasar yang sudah ada di [presenter analisis](../../analisis/presenter/README.md):

```dart
// Memuat daftar analisis dulu, sama seperti Beranda.
class PresenterTopikTerbaru extends PemuatAnalisis<TampilanTopikTerbaru> {}

// Memuat satu data, sama seperti Detail Analisis.
class PresenterDetailTopik
    extends PemuatRincian<DetailTopik, TampilanDetailTopik> {}
```

`PresenterDetailTopik` sangat pendek karena cukup menulis `ambil()` dan `tampilkan()`. Keadaan memuat, gagal, dan tidak ditemukan sudah diurus `PemuatRincian`.

## Memuat dalam dua langkah

Menu Topik membutuhkan dua permintaan berurutan: daftar analisis, lalu topik dari analisis terpilih.

```text
muat()
└── PemuatAnalisis memuat daftar
    ├── daftar kosong ─────────────> tampilkanKosong()
    ├── tidak ada yang selesai ────> tampilkanBelumAdaHasil()
    └── ada yang selesai ──────────> ambilRincian(id)
        ├── berhasil ──────────────> tampilkanTopik(...)
        └── gagal
            ├── topik belum tampil > tampilkanGagal()
            └── topik sudah tampil > topik lama tetap tampil, muncul pesan
```

Permintaan topik juga diberi nomor. Jika daftar dimuat ulang saat topik lama masih dalam perjalanan, jawaban lama itu dibuang. Dengan begitu, topik analisis yang sudah dihapus tidak muncul lagi.

`muat()` baru selesai setelah topiknya juga selesai dimuat. Ini membuat putaran tarik ke bawah (`RefreshIndicator`) berhenti tepat saat topik tampil, bukan saat daftar analisis datang.
