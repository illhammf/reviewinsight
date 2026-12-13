# Pengaturan Seluruh Aplikasi

Folder ini menyatukan bagian-bagian aplikasi. Perubahan di sini terasa di semua halaman.

| File atau folder | Penjelasan |
|---|---|
| `aplikasi.dart` | Widget paling luar. Memasang tema dan menghubungkan nama rute dengan halamannya |
| `rute.dart` | Daftar nama rute, yaitu alamat setiap halaman |
| `kerangka_utama.dart` | Halaman setelah masuk: menu bawah dan keempat tabnya |
| `konten_bawaan.dart` | Nama aplikasi, tagline, dan isi onboarding |
| `lisensi_font.dart` | Menyertakan lisensi font Inter di dalam aplikasi, karena diwajibkan oleh lisensinya |
| [`tema/`](tema/README.md) | Warna, font, dan ukuran teks |

## Mengganti nama, tagline, dan onboarding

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
| Isi halaman Tentang | Belum ada. Tambahkan ke `konten_bawaan.dart` saat halamannya dibuat |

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

Tab Profil masih berupa halaman sementara berisi data akun dan tombol Keluar.

Tiga hal yang perlu dipahami di file ini:

- **`IndexedStack`** menumpuk semua tab dan hanya memperlihatkan satu. Tab lain tetap tersimpan, sehingga kata pencarian dan posisi gulir tidak hilang saat berpindah.
- **`_pernahDibuka`** mencatat tab yang sudah pernah dibuka. Tab yang belum dibuka tidak dibuat dulu, agar aplikasi tidak mengambil data yang mungkin tidak dilihat.
- **`PopScope`** mengatur tombol kembali di HP. Dari tab lain, tombol itu membuka Beranda. Dari Beranda, aplikasi ditutup.

Setiap tab juga menerima `aktif`. Ketika nilainya berubah menjadi `true`, halaman memuat ulang datanya. Karena itu angka di Beranda langsung benar setelah sebuah analisis dihapus.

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

Rute `unggah` masih membuka `HalamanSementara`. Rute `detailAnalisis` membuka Detail Analisis jika analisisnya selesai, dan masih membuka `HalamanSementara` berjudul "Status Proses" jika belum. Pemilihannya memakai `switch` pada status:

```dart
return switch (analisis.status) {
  Selesai(:final hasil) => HalamanDetailAnalisis(...),
  _ => HalamanSementara(judul: 'Status Proses', ...),
};
```

`_` berarti "status lainnya". Saat halaman Status Proses selesai, cukup ganti baris itu.

## Mengirim data ke halaman lain

Beberapa halaman membutuhkan data. Beranda, misalnya, perlu tahu siapa yang masuk. Datanya dikirim lewat `arguments`:

```dart
Navigator.pushNamed(context, Rute.beranda, arguments: pengguna);
```

Di `aplikasi.dart`, data itu diambil dengan `_argumen<Pengguna>(context)`. Jika datanya lebih dari satu, kumpulkan dalam satu kelas. Jenis data yang diminta setiap rute ditulis pada komentarnya di `rute.dart`:

| Rute | Argumen | Isinya |
|---|---|---|
| `detailAnalisis` | `Analisis` | Analisis yang dibuka |
| `detailTopik` | `ArgumenDetailTopik` | Topik, persentasenya, dan analisis pemiliknya |
| `ulasanTopik` | `ArgumenUlasanTopik` | Topik dan analisis pemiliknya |
| `detailUlasan` | `ArgumenDetailUlasan` | Ulasan, nama aplikasinya, dan apakah datanya contoh |

Halaman yang membutuhkan layanan, seperti Ulasan Topik, juga menerima layanan dari `aplikasi.dart`, bukan membuatnya sendiri. Dengan begitu pengujian bisa memberi layanan palsu.
