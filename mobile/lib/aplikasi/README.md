# Pengaturan Seluruh Aplikasi

Folder ini menyatukan bagian-bagian aplikasi. Perubahan di sini terasa di semua halaman.

| File atau folder | Penjelasan |
|---|---|
| `aplikasi.dart` | Widget paling luar. Memasang tema dan menghubungkan nama rute dengan halamannya |
| `rute.dart` | Daftar nama rute, yaitu alamat setiap halaman |
| `lisensi_font.dart` | Menyertakan lisensi font Inter di dalam aplikasi, karena diwajibkan oleh lisensinya |
| [`tema/`](tema/README.md) | Warna, font, dan ukuran teks |

## Menambah halaman baru

Tambahkan namanya di `rute.dart`:

```dart
/// Halaman membuat analisis.
static const unggah = '/unggah';
```

Hubungkan dengan halamannya di `aplikasi.dart`:

```dart
Rute.unggah: (_) => const HalamanUnggah(),
```

Setelah itu halaman dapat dibuka dari mana saja:

```dart
Navigator.pushNamed(context, Rute.unggah);
```

## Mengirim data ke halaman lain

Beberapa halaman membutuhkan data. Beranda, misalnya, perlu tahu siapa yang masuk. Datanya dikirim lewat `arguments`:

```dart
Navigator.pushNamed(context, Rute.beranda, arguments: pengguna);
```

Di `aplikasi.dart`, data itu diambil dengan `_argumen<Pengguna>(context)`. Jenis data yang diminta setiap rute ditulis pada komentarnya di `rute.dart`.
