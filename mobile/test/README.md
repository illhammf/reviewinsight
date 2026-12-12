# Pengujian Otomatis

Kode di sini memeriksa aplikasi tanpa perlu mencobanya satu per satu di HP. Jalankan setiap selesai mengubah kode:

```bash
flutter test
```

Jika semuanya benar, baris terakhir berbunyi `All tests passed!`.

## Yang diperiksa

| File | Penjelasan |
|---|---|
| `presenter_splash_test.dart` | Splash menunggu cukup lama, memilih halaman yang benar, dan berhenti jika ditutup |
| `presenter_onboarding_test.dart` | Tombol Lanjut, Lewati, dan Mulai, termasuk ketukan ganda |
| `penyimpanan_onboarding_test.dart` | Status onboarding tersimpan dan terbaca kembali |
| `alur_pembuka_test.dart` | Alur dari splash sampai halaman masuk, pada beberapa ukuran layar dan huruf |
| `validasi_akun_test.dart` | Aturan email, kata sandi, konfirmasi, dan kode |
| `layanan_akun_contoh_test.dart` | Masuk, daftar, dan aturan kode: 15 menit, sekali pakai, kode lama batal |
| `penyimpanan_email_test.dart` | Email "Ingat saya" tersimpan, terbaca, dan terhapus |
| `presenter_akun_test.dart` | Keputusan setiap halaman akun, termasuk ketukan ganda dan gangguan |
| `alur_akun_test.dart` | Alur akun di layar, isi otomatis, mode contoh, layar kecil, dan keyboard |
| `bantuan_uji.dart` | Penyimpanan dan layanan tiruan untuk file lain. Bukan pengujian |

Tambahkan pengujian setiap ada fitur atau perilaku baru. Nama filenya harus berakhiran `_test.dart` agar dibaca Flutter.

## Membaca sebuah pengujian

```dart
test('lewati dari halaman pertama menyimpan status lalu masuk', () async {
  await presenter.lewati();

  expect(penyimpanan.selesai, isTrue);
  expect(tampilan.perintah, ['masuk']);
});
```

Pengujian ini menekan Lewati, lalu memastikan dua hal: status tersimpan dan halaman masuk dibuka. `expect` berarti "seharusnya".

Untuk menjalankan satu file saja:

```bash
flutter test test/presenter_splash_test.dart
```
