# Widget Bersama

Widget di folder ini dipakai atau akan dipakai oleh beberapa halaman. Dengan satu sumber, tampilan tombol di semua halaman tetap sama.

| File | Penjelasan |
|---|---|
| `tombol_utama.dart` | Tombol ungu bergradasi untuk aksi utama, misalnya "Lanjut" dan nantinya "Masuk" |
| `logo_aplikasi.dart` | Logo balon ulasan berisi grafik batang. Digambar dengan kode agar selalu tajam |

Contoh memakai tombol:

```dart
TombolUtama(
  teks: 'Analisis Baru',
  saatDitekan: () => Navigator.of(context).pushNamed(Rute.unggah),
)
```

Tambahkan widget ke sini hanya jika dipakai lebih dari satu fitur. Widget yang dipakai satu halaman saja lebih baik tetap berada di fiturnya.

Bentuk logo juga ditulis di `android/app/src/main/res/drawable/logo_pembuka.xml` untuk layar awal Android 12. Jika logo berubah, perbarui keduanya.
