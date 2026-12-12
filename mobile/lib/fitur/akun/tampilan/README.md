# Tampilan Akun

Halaman Masuk dan Daftar mengikuti `docs/design/05-Login.png` dan `06-Register.png`. Kolom pertama di halaman Masuk hanya menerima email, dan tautan "Lupa kata sandi?" ditambahkan karena tidak ada di desain mobile. Dua halaman lupa kata sandi mengikuti alur desain web 19 dan 20.

| File | Penjelasan |
|---|---|
| `halaman_masuk.dart` | Formulir masuk, "Ingat saya", dan tombol Google |
| `halaman_daftar.dart` | Formulir membuat akun |
| `halaman_lupa_sandi.dart` | Meminta kode lewat email |
| `halaman_atur_ulang_sandi.dart` | Mengisi kode dan kata sandi baru |
| `kerangka_akun.dart` | Susunan yang sama di semua halaman: panah kembali, judul, dan tautan |
| `keadaan_formulir.dart` | Menampilkan pesan kesalahan, putaran, dan pesan singkat di bawah layar |
| `kontrak_akun.dart` | Perintah yang boleh diberikan presenter kepada setiap halaman |
| `logo_google.dart` | Logo Google. Bentuk dan warnanya tidak boleh diubah |

Ubah file halaman jika susunan atau tulisannya berubah. Jika yang berubah berlaku untuk semua halaman akun, ubah `kerangka_akun.dart`.

## Menambah kolom pada formulir

Tambahkan namanya di `KolomAkun`, sesuai urutannya di layar, lalu pasang tiga hal pada `KolomIsian`:

```dart
KolomIsian(
  key: kunci(KolomAkun.email),
  kesalahan: kesalahan(KolomAkun.email),
  saatBerubah: () => hapusKesalahan(KolomAkun.email),
  // label, ikon, dan pengendali seperti biasa
)
```

`key` dipakai untuk menggulir layar ke kolom yang salah. `kesalahan` menampilkan pesannya. `saatBerubah` menghapus pesan ketika pengguna mulai memperbaiki.
