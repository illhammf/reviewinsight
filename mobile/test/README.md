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
| `bantuan_uji.dart` | Alat bantu untuk file lain. Bukan pengujian |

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
