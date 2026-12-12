# Model Pembuka

Bagian ini menyediakan data. Tidak ada kode tampilan di sini.

- `isi_onboarding.dart` berisi judul, keterangan, dan pilihan ilustrasi ketiga halaman. Ubah file ini jika kalimat onboarding berubah.
- `penyimpanan_onboarding.dart` mencatat di HP bahwa onboarding sudah selesai. Ubah jika cara menyimpannya berubah.

## Mengubah isi onboarding

Cukup ubah data di `daftarIsiOnboarding`:

```dart
IsiOnboarding(
  judul: 'Akses di Mana Saja',
  keterangan: 'Lihat hasil analisis kapan pun.',
  ilustrasi: JenisIlustrasi.aksesPonsel,
),
```

Jumlah titik indikator mengikuti banyaknya data, jadi tidak perlu diubah.

## Dua kelas penyimpanan

`PenyimpananOnboarding` hanya menyebutkan kemampuan yang dibutuhkan. `PenyimpananOnboardingLokal` adalah pelaksananya dengan package `shared_preferences`. Pemisahan ini membuat pengujian bisa memakai penyimpanan tiruan.
