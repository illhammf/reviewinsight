# Widget Bersama

Widget di folder ini dipakai atau akan dipakai oleh beberapa halaman. Dengan satu sumber, tampilan tombol di semua halaman tetap sama.

| File | Penjelasan |
|---|---|
| `tombol_utama.dart` | Tombol ungu bergradasi untuk aksi utama, misalnya "Lanjut" dan "Masuk". Dapat menampilkan putaran saat menunggu |
| `kolom_isian.dart` | Kolom isian putih dengan ikon, pesan kesalahan, dan tombol mata untuk kata sandi |
| `kotak_keterangan.dart` | Kotak ungu pucat untuk keterangan penting |
| `logo_aplikasi.dart` | Logo balon ulasan berisi grafik batang. Digambar dengan kode agar selalu tajam. `LogoBerkotak` adalah versi dengan alas ungu |

Contoh memakai tombol:

```dart
TombolUtama(
  teks: 'Analisis Baru',
  saatDitekan: () => Navigator.of(context).pushNamed(Rute.unggah),
)
```

Contoh memakai kolom isian:

```dart
KolomIsian(
  label: 'Email',
  ikon: Icons.mail_outline,
  pengendali: _email,
  petunjukIsiOtomatis: const [AutofillHints.email],
  kesalahan: 'Masukkan email yang benar.',
)
```

`petunjukIsiOtomatis` wajib diisi. Petunjuk ini memberi tahu pengelola kata sandi di HP jenis data yang diminta, sehingga isian dapat dibantu otomatis.

Tambahkan widget ke sini hanya jika dipakai lebih dari satu fitur. Widget yang dipakai satu halaman saja lebih baik tetap berada di fiturnya.

Bentuk logo juga ditulis di `android/app/src/main/res/drawable/logo_pembuka.xml` untuk layar awal Android 12. Jika logo berubah, perbarui keduanya.
