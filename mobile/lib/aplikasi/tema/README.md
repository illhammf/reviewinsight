# Tema

Warna dan ukuran teks diambil dari gambar di `docs/design/`, lalu dikumpulkan di sini agar semua halaman terlihat seragam.

- `warna.dart` berisi semua warna dan gradasi. Ubah jika warna desain berubah atau ada warna baru.
- `tema.dart` berisi font Inter, ukuran teks, serta gaya menu bawah, dialog, dan deretan tab. Ubah jika ukuran huruf perlu disesuaikan.

## Memakai warna dan ukuran teks

```dart
Text(
  'Analisis Terbaru',
  style: Theme.of(context).textTheme.titleMedium,
)
```

| Nama | Dipakai untuk |
|---|---|
| `displaySmall` | Nama aplikasi di splash |
| `headlineLarge` | Judul halaman akun |
| `headlineMedium` | Judul onboarding |
| `headlineSmall` | Judul tab dan sapaan di Beranda |
| `titleLarge` | Nama aplikasi dan angka di Beranda |
| `titleMedium` | Judul kartu, dialog, dan pesan keadaan |
| `bodyLarge` | Teks isi |
| `bodyMedium` | Isi kolom, keterangan, dan tautan |
| `bodySmall` | Keterangan di dalam kartu |
| `labelLarge` | Tulisan tombol utama |
| `labelMedium` | Tombol teks kecil, misalnya "Lewati" |
| `labelSmall` | Label status dan tulisan kecil |

Hindari menulis kode warna seperti `Color(0xFF6D28D9)` langsung di halaman. Pakai `Warna.utama`, supaya perubahan cukup dilakukan satu kali.

Untuk pesan kesalahan, pakai `Warna.kesalahan`. `Warna.negatif` khusus untuk sentimen negatif karena terlalu terang untuk tulisan kecil.

Warna sentimen di grafik adalah `Warna.positif`, `Warna.netral`, dan `Warna.negatif`. Batang di tab Sentimen memakai gradasi `gradasiPositif`, `gradasiNetral`, dan `gradasiNegatif`, dari warna muda di atas ke warna penuh di bawah. Bintang rating memakai `Warna.bintang`.

Lingkaran foto di Profil memakai `Warna.latarFoto` dengan gambar orang `Warna.gambarFoto`, diambil dari desain 14.

Warna status selalu berpasangan, misalnya `Warna.teksSelesai` di atas `Warna.latarSelesai`. Pakai keduanya bersama agar tulisannya tetap mudah dibaca. Label sentimen Netral memakai pasangan `teksNetral` dan `latarNetral`.

## Gaya deretan tab

`tabBarTheme` di `tema.dart` mengatur deretan tab di Detail Analisis: tab yang dipilih berwarna ungu, tebal, dan bergaris bawah, sedangkan yang lain abu-abu. Karena gayanya di tema, `TabBar` di halaman cukup ditulis tanpa warna:

```dart
TabBar(tabs: [Tab(text: 'Ringkasan'), Tab(text: 'Sentimen')])
```

Jika nanti ada halaman lain yang memakai tab, gayanya otomatis sama.

Jika hanya satu bagian gaya yang berbeda, ubah bagian itu dengan `copyWith` tanpa membuat gaya baru:

```dart
style: teks.bodySmall?.copyWith(color: Warna.teksIsi)
```

Warna tengah `gradasiSplash` harus sama dengan `ungu_splash` di `android/app/src/main/res/values/colors.xml`. Jika salah satunya diubah, ubah juga yang lain.
