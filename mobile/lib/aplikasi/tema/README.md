# Tema

Warna dan ukuran teks diambil dari gambar di `docs/design/`, lalu dikumpulkan di sini agar semua halaman terlihat seragam.

- `warna.dart` berisi semua warna dan gradasi. Ubah jika warna desain berubah atau ada warna baru.
- `tema.dart` berisi font Inter dan ukuran teks. Ubah jika ukuran huruf perlu disesuaikan.

## Memakai warna dan ukuran teks

```dart
Text(
  'Analisis Terbaru',
  style: Theme.of(context).textTheme.headlineMedium,
)
```

| Nama | Dipakai untuk |
|---|---|
| `displaySmall` | Nama aplikasi di splash |
| `headlineLarge` | Judul halaman akun |
| `headlineMedium` | Judul onboarding |
| `bodyLarge` | Teks isi |
| `bodyMedium` | Isi kolom, keterangan, dan tautan |
| `labelLarge` | Tulisan tombol utama |
| `labelMedium` | Tombol teks kecil, misalnya "Lewati" |

Hindari menulis kode warna seperti `Color(0xFF6D28D9)` langsung di halaman. Pakai `Warna.utama`, supaya perubahan cukup dilakukan satu kali.

Untuk pesan kesalahan, pakai `Warna.kesalahan`. `Warna.negatif` khusus untuk sentimen negatif karena terlalu terang untuk tulisan kecil.

Warna tengah `gradasiSplash` harus sama dengan `ungu_splash` di `android/app/src/main/res/values/colors.xml`. Jika salah satunya diubah, ubah juga yang lain.
