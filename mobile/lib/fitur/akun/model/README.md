# Model Akun

Bagian ini menyediakan data dan aturan akun, tanpa kode tampilan.

| File | Penjelasan |
|---|---|
| `pengguna.dart` | Nama dan email pengguna yang sedang masuk |
| `layanan_akun.dart` | Daftar kemampuan yang harus disediakan backend, beserta alasan penolakan |
| `layanan_akun_contoh.dart` | Pengganti backend untuk sementara. Datanya hanya ada di memori |
| `validasi_akun.dart` | Aturan isian dan pesan kesalahannya |
| `penyimpanan_email.dart` | Menyimpan email untuk "Ingat saya" |

## Mengubah aturan isian

Setiap fungsi di `validasi_akun.dart` mengembalikan pesan kesalahan, atau `null` jika isiannya benar:

```dart
periksaSandiBaru('1234567');  // 'Kata sandi minimal 8 karakter.'
periksaSandiBaru('12345678'); // null
```

## Pengguna yang sedang masuk

`LayananAkunContoh` mencatat siapa yang sedang masuk di `penggunaAktif`. Isinya berubah pada dua saat:

```dart
await layanan.masuk(email: email, sandi: sandi); // penggunaAktif terisi
await layanan.keluar();                          // penggunaAktif menjadi null
```

Layanan analisis contoh membaca catatan ini untuk memilih data milik pengguna tersebut. Setelah Keluar, isinya `null`, sehingga permintaan data ditolak. Pada backend sungguhan, peran ini digantikan oleh token.

## Mengganti data contoh dengan API

1. Buat kelas baru, misalnya `LayananAkunApi`, yang memakai `implements LayananAkun`.
2. Panggil REST API di setiap fungsinya. Jika server menolak, lempar `GagalAkun` dengan alasan yang sesuai.
3. Ganti `LayananAkunContoh()` di `lib/main.dart` dengan kelas tersebut.

Halaman dan presenter tidak perlu diubah. Kotak "Mode contoh" hilang dengan sendirinya, karena hanya muncul untuk layanan yang memakai `PunyaModeContoh`. Jangan memakai antarmuka itu pada layanan API.
