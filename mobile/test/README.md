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
| `format_test.dart` | Titik ribuan dan nama bulan |
| `analisis_test.dart` | Total dan persentase, yang jumlahnya harus selalu 100 |
| `layanan_analisis_contoh_test.dart` | Data contoh memenuhi aturan PRD, dan data akun lain tidak bisa dilihat atau dihapus |
| `presenter_analisis_test.dart` | Keputusan Beranda dan Daftar Analisis: memuat, kosong, gagal, cari, dan hapus |
| `presenter_profil_test.dart` | Tombol Keluar, termasuk saat layanan bermasalah |
| `alur_analisis_test.dart` | Menu bawah, Beranda, dan Daftar Analisis di layar, termasuk layar kecil dan huruf besar |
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

## Dua jenis pengujian

File `presenter_` dan `layanan_` memeriksa keputusan tanpa layar, jadi selesai dalam sekejap. File `alur_` membuka aplikasi di layar tiruan, menekan tombol, lalu memeriksa tulisannya. Yang kedua lebih lambat, tetapi menangkap masalah tata letak:

```dart
testWidgets('akun baru melihat keadaan kosong', (tester) async {
  await bukaBeranda(tester, analisis: LayananAnalisisPalsu());

  expect(find.text('Belum ada analisis'), findsOneWidget);
});
```

`find.text` mencari tulisan di layar, dan `findsOneWidget` berarti harus ditemukan tepat satu kali.

## Layanan tiruan

Internet tidak bisa diatur untuk gagal pada saat yang tepat. Karena itu pengujian memakai `LayananAnalisisPalsu` yang perilakunya dapat ditentukan:

```dart
layanan.kesalahan = TimeoutException('server lambat'); // permintaan gagal
layanan.penahan = Completer();                         // jawaban ditahan
layanan.penahan!.complete();                           // jawaban dikirim
```

## Menjalankan sebagian pengujian

```bash
flutter test test/presenter_splash_test.dart   # satu file
flutter test --plain-name 'keadaan kosong'     # yang namanya memuat kata ini
flutter test -j 1                              # satu per satu
```

Pakai pilihan terakhir jika memori komputer terbatas dan pengujian berhenti di tengah jalan.
