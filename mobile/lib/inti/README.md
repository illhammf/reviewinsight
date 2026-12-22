# Widget dan Fungsi Bersama

Isi folder ini dipakai oleh beberapa halaman. Dengan satu sumber, tampilan tombol, kartu, dan tanggal di semua halaman tetap sama.

| File | Penjelasan |
|---|---|
| `tombol_utama.dart` | Tombol ungu bergradasi untuk aksi utama, misalnya "Lanjut" dan "Masuk". Dapat menampilkan putaran saat menunggu |
| `kolom_isian.dart` | Kolom isian putih dengan ikon, pesan kesalahan, tombol mata untuk kata sandi, dan pilihan hanya dibaca |
| `kolom_cari.dart` | Kolom cari dengan ikon kaca pembesar dan tombol hapus. Dipakai Daftar Analisis dan daftar ulasan |
| `kotak_keterangan.dart` | Kotak ungu pucat untuk keterangan penting. Jika diberi `saatDitekan`, muncul panah dan kotaknya dapat ditekan |
| `kartu_putih.dart` | Kartu putih bersudut bulat dengan bayangan tipis |
| `label_kecil.dart` | Tulisan singkat berlatar warna, misalnya "Selesai" atau "Data contoh" |
| `pesan_keadaan.dart` | Ikon, judul, penjelasan, dan tombol ketika tidak ada data yang bisa ditampilkan |
| `bilah_judul.dart` | Bilah judul berisi panah kembali dan judul di tengah, untuk halaman yang dibuka di atas halaman lain |
| `catatan_ai.dart` | Tulisan kecil "Hasil prediksi AI dapat keliru." di bawah hasil analisis (PRD 9) |
| `format.dart` | Menulis angka, tanggal, dan ukuran file sesuai kebiasaan Indonesia |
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

Untuk data yang hanya ditampilkan, misalnya email di Edit Profil, pakai `hanyaDibaca: true`. Latarnya menjadi abu-abu dan isinya tidak bisa diubah, tetapi tetap bisa disalin. Kolom seperti ini tidak memerlukan petunjuk, jadi isi `petunjukIsiOtomatis` dengan `const []`.

Contoh memakai kolom cari. `saatBerubah` dipanggil setiap huruf berubah, sedangkan `saatSelesai` dipanggil saat tombol cari di keyboard ditekan:

```dart
KolomCari(
  pengendali: _kataCari,
  petunjuk: 'Cari ulasan...',
  saatBerubah: presenter.cari,          // menunggu 0,4 detik dulu
  saatSelesai: presenter.cariSekarang,  // langsung dikirim
)
```

Tombol hapus di ujung kanan mengosongkan kolom, lalu memanggil `saatSelesai` dengan teks kosong agar daftar langsung kembali utuh. Jika `saatSelesai` tidak diisi, yang dipanggil `saatBerubah`.

Contoh memakai kartu. Tanpa `saatDitekan`, kartu hanya untuk dibaca:

```dart
KartuPutih(
  saatDitekan: () => Navigator.pushNamed(context, Rute.unggah),
  isi: const Text('Isi kartu'),
)
```

Contoh memakai format. Nama bulan ditulis sendiri di `format.dart`, sehingga tidak perlu package tambahan:

```dart
formatAngka(1250);                         // '1.250'
formatTanggal(DateTime(2025, 6, 20));      // '20 Jun 2025'
formatTanggalPendek(DateTime(2025, 6, 1)); // '1 Jun', untuk sumbu grafik
formatUkuran(1048);                        // '2 KB'
formatUkuran(5242881);                     // '5,1 MB'
```

`formatUkuran` membulatkan ke atas. File 5.242.881 byte, satu byte di atas batas 5 MB, tertulis "5,1 MB". Jika dibulatkan biasa, tertulis "5,0 MB" dan pengguna bingung mengapa ditolak.

Contoh memakai pesan keadaan. `teksTombol` dan `saatDitekan` diisi bersama, atau keduanya tidak diisi:

```dart
PesanKeadaan(
  ikon: Icons.cloud_off_outlined,
  judul: 'Data tidak dapat dimuat',
  penjelasan: 'Periksa internet Anda, lalu coba lagi.',
  teksTombol: 'Coba lagi',
  saatDitekan: presenter.muat,
)
```

Contoh memakai bilah judul dan catatan AI. `BilahJudul` dipasang di `appBar` milik `Scaffold`, karena ia memakai `PreferredSizeWidget`, yaitu widget yang memberi tahu tingginya sebelum digambar:

```dart
Scaffold(
  appBar: const BilahJudul(judul: 'Detail Topik'),
  body: ListView(children: [
    // ...isi halaman...
    const CatatanAi(tambahan: 'Periksa contoh ulasan untuk memastikan.'),
  ]),
)
```

Panah kembali di `BilahJudul` bertuliskan "Kembali" untuk pembaca layar, dan judulnya mengecil jika huruf diperbesar.

`HalamanSementara`, penanda untuk halaman yang belum dibuat, sudah dihapus pada Tahap 6 karena semua rute sudah punya halaman sungguhan.

Tambahkan widget ke sini hanya jika dipakai lebih dari satu fitur. Widget yang dipakai satu halaman saja lebih baik tetap berada di fiturnya.

Bentuk logo juga ditulis di `android/app/src/main/res/drawable/logo_pembuka.xml` untuk layar awal Android 12. Jika logo berubah, perbarui keduanya.
