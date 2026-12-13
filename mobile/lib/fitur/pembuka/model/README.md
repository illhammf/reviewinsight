# Model Pembuka

Bagian ini menyediakan data. Tidak ada kode tampilan di sini.

- `isi_onboarding.dart` menentukan bentuk satu halaman onboarding: judul, keterangan, dan pilihan ilustrasi. Ubah jika halamannya memerlukan data baru, misalnya alamat gambar.
- `penyimpanan_onboarding.dart` mencatat di HP bahwa onboarding sudah selesai. Ubah jika cara menyimpannya berubah.

## Mengubah isi onboarding

Teksnya ada di `KontenBawaan.onboarding`, dalam file `lib/aplikasi/konten_bawaan.dart`:

```dart
IsiOnboarding(
  judul: 'Akses di Mana Saja',
  keterangan: 'Lihat hasil analisis kapan pun.',
  ilustrasi: JenisIlustrasi.aksesPonsel,
),
```

Jumlah titik indikator mengikuti banyaknya data, jadi tidak perlu diubah.

Bentuk data dan isinya dipisah karena isinya nanti diambil dari server (PRD 7.7). Halaman onboarding tidak perlu tahu dari mana datanya berasal, asalkan bentuknya sama.

## Dua kelas penyimpanan

`PenyimpananOnboarding` hanya menyebutkan kemampuan yang dibutuhkan. `PenyimpananOnboardingLokal` adalah pelaksananya dengan package `shared_preferences`. Pemisahan ini membuat pengujian bisa memakai penyimpanan tiruan.
