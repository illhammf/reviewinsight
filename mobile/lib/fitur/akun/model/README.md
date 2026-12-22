# Model Akun

Bagian ini menyediakan data dan aturan akun, tanpa kode tampilan.

| File | Penjelasan |
|---|---|
| `pengguna.dart` | Nama dan email pengguna yang sedang masuk |
| `layanan_akun.dart` | Daftar kemampuan yang harus disediakan backend (masuk, daftar, lupa kata sandi, ubah nama, ubah kata sandi, keluar), beserta alasan penolakan |
| `layanan_akun_contoh.dart` | Pengganti backend untuk sementara. Datanya hanya ada di memori |
| `validasi_akun.dart` | Aturan isian dan pesan kesalahannya |
| `penyimpanan_email.dart` | Menyimpan email untuk "Ingat saya" |

## Mengubah aturan isian

Setiap fungsi di `validasi_akun.dart` mengembalikan pesan kesalahan, atau `null` jika isiannya benar:

```dart
periksaSandiBaru('1234567');  // 'Kata sandi minimal 8 karakter.'
periksaSandiBaru('12345678'); // null
periksaNama('a' * 101);       // 'Nama lengkap paling banyak 100 karakter.'
periksaSandiPengganti('rahasia123', 'rahasia123');
// 'Kata sandi baru harus berbeda dari kata sandi lama.'
```

Panjang nama dihitung per karakter Unicode (`runes`), bukan dengan `length`. Emoji seperti "😀" memakai dua satuan kode, sehingga `length` menghitungnya dua padahal yang terlihat hanya satu.

`KolomAkun` menyebut kolom dari atas ke bawah. Urutan ini dipakai halaman untuk menggulir ke kolom salah yang paling atas, jadi `sandiLama` diletakkan sebelum `sandi`.

## Alasan penolakan

| `JenisGagalAkun` | Kapan | Pesan yang tampil |
|---|---|---|
| `kredensialSalah` | Email atau kata sandi salah saat masuk | "Email atau kata sandi salah." Sengaja tidak menyebut bagian yang salah |
| `emailTerpakai` | Daftar dengan email yang sudah dipakai | Di bawah kolom email |
| `kodeTidakBerlaku` | Kode atur ulang salah, kedaluwarsa, atau sudah dipakai | Di bawah kolom kode |
| `sandiLamaSalah` | Kata sandi lama di Ubah Kata Sandi tidak cocok | "Kata sandi lama salah." di bawah kolomnya |
| `belumMasuk` | Ubah nama atau kata sandi tanpa sesi. Pada backend ini jawaban 401 | Pesan agar keluar lalu masuk lagi |

## Pengguna yang sedang masuk

`LayananAkunContoh` mencatat siapa yang sedang masuk di `penggunaAktif`. Isinya berubah saat pengguna masuk, mengganti nama, dan keluar:

```dart
await layanan.masuk(email: email, sandi: sandi); // penggunaAktif terisi
await layanan.ubahNama('Nama Baru');             // nama di penggunaAktif ikut berganti
await layanan.keluar();                          // penggunaAktif menjadi null
```

`ubahNama` dan `ubahSandi` tidak menerima email. Layanan memakai akun milik `penggunaAktif`, sama seperti backend yang mengenali pemilik token. Tanpa sesi, keduanya ditolak dengan `belumMasuk`.

Ubah kata sandi tidak mengubah `penggunaAktif`, jadi pengguna tetap masuk di HP ini.

Layanan analisis contoh membaca catatan ini untuk memilih data milik pengguna tersebut. Setelah Keluar, isinya `null`, sehingga permintaan data ditolak. Pada backend sungguhan, peran ini digantikan oleh token.

## Mengganti data contoh dengan API

1. Buat kelas baru, misalnya `LayananAkunApi`, yang memakai `implements LayananAkun`.
2. Panggil REST API di setiap fungsinya. Jika server menolak, lempar `GagalAkun` dengan alasan yang sesuai.
3. Ganti `LayananAkunContoh()` di `lib/main.dart` dengan kelas tersebut.

Halaman dan presenter tidak perlu diubah. Kotak "Mode contoh" hilang dengan sendirinya, karena hanya muncul untuk layanan yang memakai `PunyaModeContoh`. Jangan memakai antarmuka itu pada layanan API.
