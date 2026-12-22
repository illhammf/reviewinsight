# Pengaturan Seluruh Aplikasi

Folder ini menyatukan bagian-bagian aplikasi. Perubahan di sini terasa di semua halaman.

| File atau folder | Penjelasan |
|---|---|
| `aplikasi.dart` | Widget paling luar. Memasang tema dan menghubungkan nama rute dengan halamannya |
| `rute.dart` | Daftar nama rute, yaitu alamat setiap halaman, dan `pengamatRute` |
| `kerangka_utama.dart` | Halaman setelah masuk: menu bawah, keempat tabnya, dan data pengguna yang sedang masuk |
| `konten_bawaan.dart` | Nama aplikasi, tagline, isi onboarding, dan semua teks halaman Tentang Aplikasi |
| `versi_aplikasi.dart` | Versi aplikasi untuk halaman Tentang. Harus sama dengan `version:` di `pubspec.yaml`, dan pengujian gagal jika berbeda |
| `lisensi_font.dart` | Menyertakan lisensi font Inter di dalam aplikasi, karena diwajibkan oleh lisensinya |
| [`tema/`](tema/README.md) | Warna, font, dan ukuran teks |

## Mengganti nama, tagline, onboarding, dan isi Tentang

Teks tersebut hanya ditulis di `konten_bawaan.dart`. Halaman lain mengambilnya dari sana:

```dart
Text(KontenBawaan.nama)
```

Ubah satu baris di file itu, lalu splash, halaman akun, dan Beranda ikut berubah.

Menurut PRD 7.7, admin nantinya mengubah konten ini lewat panel admin dan aplikasi mengambilnya dari server. Bagian itu belum dikerjakan. Saat waktunya tiba, `KontenBawaan` tetap dipakai sebagai cadangan jika server tidak dapat dihubungi dan belum ada salinan di HP.

| Konten | Letaknya sekarang |
|---|---|
| Nama, tagline, dan onboarding | `konten_bawaan.dart` |
| Logo | `lib/inti/logo_aplikasi.dart`, digambar dengan kode |
| Isi halaman Tentang | `konten_bawaan.dart`, di `KontenBawaan.tentang` |
| Teks tetap halaman Tentang (kotak Mode contoh dan catatan AI) | `konten_bawaan.dart`, di `TeksTetapTentang`. Tidak diambil dari server |

`KontenBawaan.tentang` adalah teks biasa yang paragrafnya dipisah satu baris kosong (`\n\n`). Bentuk ini sama dengan kolom `pengaturan_aplikasi.tentang` di PRD 8, sehingga nanti teks dari server bisa langsung menggantikannya.

Isi Tentang hanya boleh memuat hal yang dapat dibuktikan. Bukti setiap kalimatnya ditulis di `docs/laporan/016-profil.md`. Jika teksnya diubah, perbarui juga daftar bukti itu.

## Versi aplikasi

Flutter tidak dapat membaca `pubspec.yaml` saat aplikasi berjalan tanpa package tambahan. Karena itu versinya ditulis ulang di `versi_aplikasi.dart`:

```dart
const versiAplikasi = '0.1.0+1'; // sama persis dengan baris version: di pubspec.yaml
versiTerbaca();                  // '0.1.0 (1)', yang tampil di Tentang
```

Saat menaikkan versi, ubah keduanya. Jika lupa, `test/versi_aplikasi_test.dart` gagal dan memberi tahu file mana yang harus disamakan.

Nama di menu HP, ikon aplikasi, dan layar awal Android diatur di folder `android/`. Ketiganya ikut terpasang bersama APK, jadi tidak bisa diubah dari server.

## Menu bawah

`KerangkaUtama` menampung empat tab. Daftarnya ada di `enum _Tab`, lengkap dengan tulisan dan ikonnya. Urutannya di layar mengikuti urutan di enum itu.

Halaman setiap tab dipilih di fungsi `_halaman()`. Contohnya tab Topik:

```dart
_Tab.topik => HalamanTopik(
  layanan: widget.layananAnalisis,
  aktif: _aktif == tab,
),
```

### Data pengguna yang sedang masuk

`KerangkaUtama` menerima `Pengguna` dari halaman Masuk, lalu menyimpannya sebagai `_pengguna`. Beranda (untuk sapaan "Halo, ...!") dan Profil memakai data ini.

Saat nama diubah di Edit Profil, Profil memanggil `saatPenggunaBerubah`, dan `KerangkaUtama` menjalankan `setState(() => _pengguna = baru)`. Kedua tab dibangun ulang dengan nama baru. Data yang dipakai beberapa halaman disimpan di induk bersama mereka, sehingga cukup diubah di satu tempat.

Tiga hal yang perlu dipahami di file ini:

- **`IndexedStack`** menumpuk semua tab dan hanya memperlihatkan satu. Tab lain tetap tersimpan, sehingga kata pencarian dan posisi gulir tidak hilang saat berpindah.
- **`_pernahDibuka`** mencatat tab yang sudah pernah dibuka. Tab yang belum dibuka tidak dibuat dulu, agar aplikasi tidak mengambil data yang mungkin tidak dilihat.
- **`PopScope`** mengatur tombol kembali di HP. Dari tab lain, tombol itu membuka Beranda. Dari Beranda, aplikasi ditutup.

Setiap tab juga menerima `aktif`. Ketika nilainya berubah menjadi `true`, halaman memuat ulang datanya. Karena itu angka di Beranda langsung benar setelah sebuah analisis dihapus.

### Memuat ulang setelah kembali dari halaman lain

Berpindah tab bukan satu-satunya saat data bisa berubah. Contohnya:

```text
Beranda ──Analisis Baru──> Unggah Dataset ──> Status Proses ──kembali──> Beranda
```

Selama pengguna di halaman lain, sebuah analisis baru dibuat. Saat kembali, Beranda tetap aktif, jadi `aktif` tidak berubah dan datanya tidak dimuat ulang. Analisis baru tidak muncul.

Untuk mengatasinya, `KerangkaUtama` memakai **`RouteObserver`**, yaitu pengamat yang dipasang di `MaterialApp` dan mencatat setiap halaman yang dibuka dan ditutup:

```dart
// rute.dart
final pengamatRute = RouteObserver<PageRoute<void>>();

// aplikasi.dart
MaterialApp(navigatorObservers: [pengamatRute], ...)
```

`KerangkaUtama` memakai `with RouteAware` dan mendaftar ke pengamat itu. Setiap kali halaman di atasnya ditutup dan `KerangkaUtama` terlihat lagi, pengamat memanggil `didPopNext()`. Di sana `_versiData` dinaikkan satu dan diteruskan ke Beranda, Daftar Analisis, dan Topik. Tab yang sedang aktif dan melihat `versiData` berubah akan memuat ulang datanya.

Jenis `PageRoute` dipilih agar hanya halaman penuh yang dihitung. Dialog konfirmasi hapus atau lembar pilihan topik yang ditutup tidak membuat data dimuat ulang.

Pendaftaran dilakukan di `didChangeDependencies()`, karena di `initState()` rute halaman belum bisa dibaca. Pendaftaran dilepas di `dispose()`.

## Menambah halaman baru

Halaman yang bukan tab dibuka lewat rute. Tambahkan namanya di `rute.dart`:

```dart
/// Kebijakan privasi aplikasi.
static const privasi = '/privasi';
```

Hubungkan dengan halamannya di `aplikasi.dart`:

```dart
Rute.privasi: (_) => const HalamanPrivasi(),
```

Setelah itu halaman dapat dibuka dari mana saja:

```dart
Navigator.pushNamed(context, Rute.privasi);
```

Rute `detailAnalisis` membuka Detail Analisis jika analisisnya selesai, dan Status Proses jika belum. Analisis yang gagal juga membuka Status Proses, agar alasan gagalnya terbaca dan tombol Unggah Ulang tersedia. Pemilihannya memakai `switch` pada status:

```dart
return switch (analisis.status) {
  Selesai(:final hasil) => HalamanDetailAnalisis(...),
  _ => HalamanStatusProses(...),
};
```

`_` berarti "status lainnya", yaitu Menunggu, Diproses, dan Gagal.

Semua rute sekarang punya halaman sungguhan. `HalamanSementara` sudah dihapus.

## Mengirim data ke halaman lain

Beberapa halaman membutuhkan data. Beranda, misalnya, perlu tahu siapa yang masuk. Datanya dikirim lewat `arguments`:

```dart
Navigator.pushNamed(context, Rute.beranda, arguments: pengguna);
```

Di `aplikasi.dart`, data itu diambil dengan `_argumen<Pengguna>(context)`. Jika datanya lebih dari satu, kumpulkan dalam satu kelas. Jenis data yang diminta setiap rute ditulis pada komentarnya di `rute.dart`:

| Rute | Argumen | Isinya |
|---|---|---|
| `unggah` | `ArgumenUnggah`, boleh tidak ada | Nama dan nama aplikasi yang sudah terisi, dipakai tombol Unggah Ulang |
| `detailAnalisis` | `Analisis` | Analisis yang dibuka |
| `detailTopik` | `ArgumenDetailTopik` | Topik, persentasenya, dan analisis pemiliknya |
| `ulasanTopik` | `ArgumenUlasanTopik` | Topik dan analisis pemiliknya |
| `detailUlasan` | `ArgumenDetailUlasan` | Ulasan, nama aplikasinya, dan apakah datanya contoh |
| `editProfil` | `Pengguna` | Nama dan email saat halaman dibuka |

`ubahSandi` dan `tentang` tidak memerlukan argumen. Halaman Tentang menerima dua tanda dari `aplikasi.dart`, yaitu apakah layanan akun dan layanan analisis masih contoh, agar kotak "Mode contoh" hanya muncul jika benar.

Beberapa halaman juga mengirim hasil balik saat ditutup, lewat `Navigator.pop(context, hasil)`. `editProfil` mengembalikan `Pengguna` yang baru, dan `ubahSandi` mengembalikan `true` jika berhasil. Halaman yang membukanya menunggu hasil itu dengan `await Navigator.pushNamed(...)`.

Halaman yang membutuhkan layanan, seperti Ulasan Topik, juga menerima layanan dari `aplikasi.dart`, bukan membuatnya sendiri. Dengan begitu pengujian bisa memberi layanan palsu. Hal yang sama berlaku untuk Unggah Dataset, yang menerima `pemilihBerkas` dan `pemeriksaBerkas`. Aplikasi memakai pemilih file Android dan pemeriksaan di isolate. Pengujian memakai pemilih tiruan dan pemeriksaan yang langsung selesai.
