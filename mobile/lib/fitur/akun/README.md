# Fitur Akun

Fitur ini menangani masuk, daftar, dan lupa kata sandi. Datanya masih contoh karena backend belum dibuat. Ubah nama, ubah kata sandi, dan keluar ada di [fitur profil](../profil/README.md), tetapi memakai layanan dan aturan isian dari fitur ini. Tombol "Masuk dengan Google" sudah tampil, tetapi baru memberi pesan bahwa fiturnya belum tersedia.

```text
Masuk ──> Beranda
├── Daftar ──(berhasil)──> Masuk, email sudah terisi
└── Lupa Kata Sandi ──> Atur Ulang Kata Sandi ──(berhasil)──> Masuk
```

## Akun untuk mencoba

| Email | Kata sandi | Kegunaan |
|---|---|---|
| `demo@contoh.com` | `demo12345` | Melihat analisis dengan semua status |
| `gagal@contoh.com` | `demo12345` | Mencoba keadaan gagal memuat dan tombol Coba lagi |

Kedua akun ini hanya ada di layanan contoh, jadi bukan rahasia. Akun yang Anda daftarkan sendiri belum punya analisis, dan hilang ketika aplikasi ditutup.

## Mencoba lupa kata sandi

1. Di halaman Masuk, tekan **Lupa kata sandi?**.
2. Isi `demo@contoh.com`, lalu tekan **Kirim kode verifikasi**.
3. Salin kode dari kotak "Mode contoh". Tidak ada email yang benar-benar dikirim.
4. Isi kode dan kata sandi baru, lalu tekan **Simpan kata sandi**.
5. Masuk dengan kata sandi baru.

## Pembagian kode

- [`model/`](model/README.md) menyediakan data akun dan aturan isian.
- [`presenter/`](presenter/README.md) menentukan langkah setelah tombol ditekan.
- [`tampilan/`](tampilan/README.md) menggambar keempat halaman.

## Kata sandi tidak disimpan aplikasi

Kata sandi hanya dipakai saat dikirim ke layanan, lalu tidak ditulis ke penyimpanan HP maupun log. "Ingat saya" hanya menyimpan email.

Pengelola kata sandi di HP, misalnya milik Google, tetap dapat mengisi dan menawarkan penyimpanan. Itu pilihan pengguna dan disimpan oleh HP, bukan oleh aplikasi ini.
