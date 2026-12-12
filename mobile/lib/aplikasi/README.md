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
/// Halaman membuat akun.
static const daftar = '/daftar';
```

Hubungkan dengan halamannya di `aplikasi.dart`:

```dart
Rute.daftar: (_) => const HalamanDaftar(),
```

Setelah itu halaman dapat dibuka dari mana saja:

```dart
Navigator.of(context).pushNamed(Rute.daftar);
```
