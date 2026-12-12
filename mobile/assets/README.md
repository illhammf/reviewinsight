# Aset Aplikasi

Aset adalah file pendukung yang ikut dibawa ke dalam aplikasi. Saat ini isinya font Inter, sehingga tulisan tetap sama walaupun HP tidak terhubung ke internet.

| File | Penjelasan |
|---|---|
| `font/Inter-Regular.ttf` | Huruf biasa, untuk teks isi |
| `font/Inter-SemiBold.ttf` | Huruf agak tebal, untuk tombol |
| `font/Inter-Bold.ttf` | Huruf tebal, untuk judul |
| `font/OFL.txt` | Lisensi font. Harus selalu disimpan bersama fontnya |

Font diambil dari [Inter versi 4.1](https://github.com/rsms/inter/releases/tag/v4.1), yaitu sumber resminya.

## Menambah aset

File baru tidak otomatis terbaca. Daftarkan dulu di `pubspec.yaml`, lalu jalankan `flutter pub get`. Contohnya menambah ketebalan huruf:

```yaml
- asset: assets/font/Inter-Medium.ttf
  weight: 500
```
