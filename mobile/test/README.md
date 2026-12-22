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
| `validasi_akun_test.dart` | Aturan email, nama (wajib, paling banyak 100 karakter, emoji dihitung satu), kata sandi, konfirmasi, kode, dan kata sandi baru yang harus berbeda dari yang lama |
| `layanan_akun_contoh_test.dart` | Masuk, daftar, dan aturan kode: 15 menit, sekali pakai, kode lama batal. Juga ubah nama dan ubah kata sandi: sesi tetap berjalan, kata sandi lama yang salah ditolak, dan permintaan tanpa sesi ditolak |
| `penyimpanan_email_test.dart` | Email "Ingat saya" tersimpan, terbaca, dan terhapus |
| `presenter_akun_test.dart` | Keputusan setiap halaman akun, termasuk ketukan ganda dan gangguan |
| `alur_akun_test.dart` | Alur akun di layar, isi otomatis, mode contoh, layar kecil, dan keyboard |
| `format_test.dart` | Titik ribuan, nama bulan, tanggal pendek untuk grafik, dan ukuran file yang dibulatkan ke atas |
| `persentase_test.dart` | `bagiPersen()`: jumlahnya 100, atau kurang jika ada sisa yang tidak masuk topik |
| `analisis_test.dart` | Total dan persentase sentimen, serta pemilihan analisis selesai terbaru |
| `intisari_test.dart` | Kalimat intisari, termasuk sentimen yang sama banyak dan angka yang mirip setelah dibulatkan |
| `layanan_analisis_contoh_test.dart` | Data contoh memenuhi aturan PRD, dan data akun lain tidak bisa dilihat, dihapus, atau dibuka rinciannya. Juga ulasan contoh: jumlahnya cocok dengan tab lain, urutannya, pembagian halaman, dan pencariannya |
| `presenter_analisis_test.dart` | Keputusan Beranda dan Daftar Analisis: memuat, kosong, gagal, cari, dan hapus |
| `presenter_profil_test.dart` | Keluar dengan konfirmasi: Batal tidak mengeluarkan, ketukan ganda hanya bertanya sekali, dan layanan bermasalah tetap membuka halaman Masuk |
| `presenter_edit_profil_test.dart` | Keputusan Edit Profil: nama dirapikan, nama sama tidak dikirim, nama kosong atau terlalu panjang ditolak, dan gangguan layanan |
| `presenter_ubah_sandi_test.dart` | Keputusan Ubah Kata Sandi: semua isian diperiksa sekaligus, kata sandi lama salah tampil di kolomnya, dan kata sandi tidak ikut tampil di pesan |
| `alur_profil_test.dart` | Profil, Edit Profil, Ubah Kata Sandi, Tentang Aplikasi, dan Keluar di layar. Termasuk nama baru yang langsung tampil di Beranda, kotak Mode contoh yang hanya muncul saat memakai layanan contoh, layar kecil, layar mendatar, huruf besar, dan keyboard |
| `versi_aplikasi_test.dart` | Versi di `versi_aplikasi.dart` sama dengan baris `version:` di `pubspec.yaml` |
| `presenter_detail_analisis_test.dart` | Keputusan Detail Analisis: memuat, gagal, tidak ditemukan, jawaban basi, dan kapan tren ditampilkan |
| `presenter_topik_test.dart` | Keputusan menu Topik dan Detail Topik, termasuk analisis yang dihapus dan gagal memuat ulang |
| `alur_analisis_test.dart` | Menu bawah, Beranda, dan Daftar Analisis di layar, termasuk layar kecil dan huruf besar |
| `alur_detail_test.dart` | Detail Analisis, tab Ringkasan, Sentimen, dan Topik, Detail Topik, dan menu Topik di layar, termasuk layar kecil, layar mendatar, dan huruf besar |
| `presenter_ulasan_test.dart` | Keputusan daftar ulasan: halaman pertama dan berikutnya, satu permintaan dalam satu waktu, jeda mengetik, jawaban basi, belum ada dan tidak cocok, serta filter topik yang menyesuaikan sentimen |
| `alur_ulasan_test.dart` | Tab Ulasan, chip, pencarian, filter topik, gulir sampai habis, gagal dan Coba lagi, Ulasan Topik, Detail Ulasan, layar kecil, layar mendatar, dan keyboard |
| `pembaca_csv_test.dart` | Pembaca CSV: koma dan titik koma, BOM, tanda kutip, baris baru di dalam kutip, akhir baris Windows, dan tanda kutip yang tidak ditutup |
| `pemeriksa_berkas_test.dart` | Urutan pemeriksaan file dan pesannya, batas tepat 5.242.880 byte dan 5.000 baris (dibuat di memori), serta pemeriksaan di isolate |
| `validasi_unggah_test.dart` | Nama analisis dan nama aplikasi: wajib, batas panjang, dan spasi di ujung |
| `unggahan_contoh_test.dart` | Tiruan backend unggahan: baris kosong, duplikat (teks, rating, dan tanggal), rating dan tanggal tidak sesuai, perubahan status, tebakan sentimen, topik, dan tren |
| `kalimat_berkas_test.dart` | Kalimat keterangan file, termasuk angka nol yang tidak disebut |
| `presenter_unggah_test.dart` | Keputusan Unggah Dataset: memilih dan batal, hasil pemeriksaan terlambat, semua kesalahan isian, penolakan backend, dan gangguan |
| `presenter_status_proses_test.dart` | Polling Status Proses: setiap 3 detik, berhenti di Selesai atau Gagal, jeda di latar belakang, gangguan sementara, dan analisis yang dihapus |
| `alur_unggah_test.dart` | Unggah Dataset dan Status Proses di layar, dari Analisis Baru sampai Lihat Hasil dan Unggah Ulang, termasuk layar kecil, layar mendatar, huruf besar, dan keyboard |
| `contoh_csv_test.dart` | Setiap file di `docs/contoh_csv/` memberi hasil sesuai README folder itu |
| `bantuan_uji.dart` | Penyimpanan dan layanan tiruan untuk file lain, serta langkah bersama seperti `keluarDariAkun()`. Bukan pengujian |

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
layanan.rincian[1] = RincianAnalisis(topik: ...);      // isi Detail Analisis
layanan.kesalahanRincian = TimeoutException('lambat'); // rincian gagal dimuat
```

Jika `rincian` untuk sebuah analisis tidak diisi, layanan tiruan menjawab "tidak ditemukan", sama seperti analisis yang sudah dihapus.

Untuk daftar ulasan, ada tiga pengaturan tambahan:

```dart
layanan.ulasan[4] = buatUlasan(45);    // 45 ulasan "Ulasan 1" sampai "Ulasan 45"
layanan.ukuranHalaman = 2;             // halaman kecil, agar layar tidak penuh
layanan.tahanUlasan = true;            // setiap permintaan ditahan dulu
layanan.permintaanUlasan.last.lepas(); // jawaban permintaan terakhir dikirim
layanan.permintaanUlasan.last.gagalkan(TimeoutException('lambat')); // atau dibuat gagal
```

`permintaanUlasan` mencatat setiap permintaan, misalnya `4 "otp" negatif - h2` untuk analisis 4, kata "otp", sentimen negatif, tanpa topik, halaman 2. Dengan catatan ini, pengujian bisa memastikan bahwa mengetik "otp" hanya mengirim satu permintaan, atau bahwa halaman 3 tidak diminta sebelum halaman 2 datang.

## Waktu tiruan

Jeda 0,4 detik pada pencarian tidak perlu ditunggu sungguhan. Di dalam `testWidgets`, waktu dimajukan dengan `pump`:

```dart
await tester.enterText(find.byType(TextField), 'otp');
await tester.pump(const Duration(milliseconds: 400)); // waktu maju 0,4 detik
```

Pengujian presenter memakai `jedaCari` yang lebih pendek, atau `Duration.zero`.

Status Proses bertanya setiap 3 detik, dan layanan contoh mengubah status menurut umur unggahan. Keduanya diuji tanpa menunggu sungguhan. Jarak bertanya dimajukan dengan `pump`, sedangkan jam layanan contoh diganti dengan variabel biasa:

```dart
var waktu = DateTime(2026, 12, 13, 10);
await bukaAplikasi(tester, pemilih: pemilih, sekarang: () => waktu);
// ...unggah file...
waktu = waktu.add(const Duration(seconds: 3));        // jam layanan maju
await tester.pump(const Duration(seconds: 3));        // pewaktu polling maju
```

## Pemilih file tiruan

Pemilih file Android tidak bisa dibuka di pengujian. `PemilihBerkasPalsu` langsung mengembalikan file buatan, atau bisa diatur untuk batal, ditahan, atau gagal:

```dart
final pemilih = PemilihBerkasPalsu(buatBerkas('ulasan\nBagus\n'));
pemilih.berkas = null;                       // pengguna batal memilih
pemilih.kesalahan = Exception('rusak');      // pemilih gagal dibuka
```

`buatBerkas()` mengubah teks menjadi `BerkasCsv` bernama `ulasan.csv`. File besar, misalnya 5 MB lebih satu byte, juga dibuat di memori, bukan dibaca dari disk, agar pengujian tetap berjalan di komputer mana pun.

## File contoh dari folder docs

`contoh_csv_test.dart` membaca file sungguhan dari `../docs/contoh_csv/`. Jalurnya dimulai dengan `..` karena `flutter test` berjalan dari folder `mobile/`. Pengujian ini juga gagal jika ada file contoh baru yang belum diberi pemeriksaan, agar tabel di README folder itu tidak tertinggal.

## Mencari grafik di layar

Grafik digambar dengan `CustomPainter`, jadi tidak ada tulisan yang bisa dicari dengan `find.text`. Pengujian mencarinya lewat kalimat untuk pembaca layar:

```dart
final semantik = tester.ensureSemantics();
expect(
  find.bySemanticsLabel(RegExp(r'^Tren sentimen\. 1 Jun: positif 130')),
  findsOneWidget,
);
semantik.dispose();
```

`ensureSemantics()` menyalakan pembaca layar tiruan selama pengujian. Dengan cara ini, pengujian sekaligus memastikan grafiknya dapat dibacakan.

## Langkah bersama: keluar dari akun

Banyak pengujian perlu keluar dari akun lalu masuk lagi, misalnya untuk memastikan data akun lain tidak terlihat. Sejak Tahap 7, Keluar ada di bagian bawah menu Profil dan meminta konfirmasi. Agar langkahnya tidak ditulis ulang di setiap file, `bantuan_uji.dart` menyediakan:

```dart
await keluarDariAkun(tester);
```

Fungsi ini membuka tab Profil, menggulir sampai baris Keluar terlihat, mengetuknya, lalu memilih Keluar di kotak konfirmasi. Ada dua hal yang mungkin tidak langsung terlihat:

- Daftar menu Profil dibangun sedikit demi sedikit saat digulir. Di layar mendatar, baris Keluar belum ada di pohon widget sebelum digulir, sehingga `find.text('Keluar')` tidak menemukannya. Karena itu dipakai `scrollUntilVisible`.
- Pesan singkat di bawah layar (SnackBar), misalnya "Analisis dihapus.", bisa menutupi baris Keluar saat huruf diperbesar. Fungsi ini menunggu 5 detik waktu tiruan sampai pesan itu hilang, sama seperti pengguna yang menunggu sebentar.

## Menekan tombol di keyboard

Kadang tombol di halaman tidak bisa diketuk dalam pengujian karena keyboard menutupi layar. Contohnya Edit Profil di layar kecil dengan keyboard terbuka. Untuk kasus seperti ini, pengujian menekan tombol Selesai di keyboard, sama seperti pengguna mengirim formulir dari keyboard:

```dart
await tester.testTextInput.receiveAction(TextInputAction.done);
```

## Menjalankan sebagian pengujian

```bash
flutter test test/presenter_splash_test.dart   # satu file
flutter test --plain-name 'keadaan kosong'     # yang namanya memuat kata ini
flutter test -j 1                              # satu per satu
```

Pakai pilihan terakhir jika memori komputer terbatas dan pengujian berhenti di tengah jalan.
