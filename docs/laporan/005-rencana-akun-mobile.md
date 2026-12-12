# Laporan 005: Rencana Halaman Akun Mobile

Tanggal: 12 Desember 2026

Status: **Menunggu persetujuan.** Belum ada kode yang ditulis.

## Yang dikerjakan

Menyusun rencana Mobile Tahap 2 berdasarkan PRD bagian 6.1, 7.1, dan 10, desain mobile 05 dan 06, serta desain web 17 sampai 21.

## Alur halaman

```text
Masuk ──> Beranda sementara ──(Keluar)──> Masuk
├── Daftar ──(berhasil)──> Masuk, email sudah terisi
└── Lupa Kata Sandi ──> Atur Ulang Kata Sandi ──(berhasil)──> Masuk
```

| Halaman | Isi | Acuan |
|---|---|---|
| Masuk | Email, kata sandi, "Ingat saya", "Lupa kata sandi?", tombol Google, tautan Daftar | Desain 05 dan 17 |
| Daftar | Nama lengkap, email, kata sandi, konfirmasi | Desain 06 |
| Lupa Kata Sandi | Email, tombol "Kirim kode verifikasi" | Desain 19 |
| Atur Ulang Kata Sandi | Kode 6 digit, kata sandi baru, konfirmasi, "Kirim ulang kode" | Desain 20 |
| Beranda sementara | Sapaan nama dan tombol Keluar | Diganti pada tahap Beranda |

Lupa Kata Sandi dibuat dua halaman karena PRD 6.1 dan desain web juga memisahkannya.

## Susunan kode

```text
lib/inti/
  kolom_isian.dart           kolom teks dengan ikon, pesan kesalahan, dan tombol mata
  kotak_keterangan.dart      kotak ungu pucat untuk informasi
  tombol_utama.dart          ditambah keadaan sedang memproses
lib/fitur/akun/
  model/
    pengguna.dart            nama dan email, tanpa kata sandi
    layanan_akun.dart        antarmuka dan daftar jenis kegagalan
    layanan_akun_contoh.dart data contoh, nanti diganti API
    validasi_akun.dart       aturan isian
    penyimpanan_email.dart   menyimpan email jika "Ingat saya" dicentang
  presenter/                 masuk, daftar, lupa_sandi, atur_ulang_sandi
  tampilan/                  empat halaman, empat kontrak, dan logo Google
lib/fitur/beranda/
  presenter/                 keluar dari akun
  tampilan/                  halaman sementara dan kontraknya
```

Antarmuka `LayananAkun` menyediakan `masuk`, `daftar`, `mintaKode`, `aturUlangSandi`, dan `keluar`. Pelaksananya dipilih di `main.dart`. Saat backend siap, cukup dibuat pelaksana baru yang memanggil REST API. Presenter dan halaman tidak perlu diubah.

Tidak ada package baru.

## Aturan isian dan pesan

| Keadaan | Pesan |
|---|---|
| Nama kosong | Nama lengkap wajib diisi. |
| Email kosong atau salah format | Masukkan email yang benar, misalnya nama@contoh.com. |
| Kata sandi kosong di halaman Masuk | Kata sandi wajib diisi. |
| Kata sandi kurang dari 8 karakter | Kata sandi minimal 8 karakter. |
| Konfirmasi berbeda | Konfirmasi kata sandi tidak sama. |
| Kode bukan 6 angka | Kode terdiri dari 6 angka. |
| Gagal masuk | Email atau kata sandi salah. |
| Email sudah terdaftar | Email sudah digunakan. |
| Kode salah, kedaluwarsa, atau sudah dipakai | Kode tidak berlaku. Minta kode baru. |
| Gangguan lain | Terjadi gangguan. Coba lagi. |

- Spasi di ujung email dihapus dan huruf besar disamakan menjadi huruf kecil.
- Batas 8 karakter diperiksa saat membuat kata sandi, yaitu di Daftar dan Atur Ulang. Halaman Masuk hanya memeriksa bahwa kata sandi terisi.
- Pesan kesalahan muncul setelah tombol ditekan, lalu hilang saat isian diperbaiki.
- Lupa Kata Sandi memberi jawaban yang sama untuk email terdaftar maupun tidak, agar orang lain tidak bisa menebak siapa yang punya akun.

## Keamanan kata sandi

- Kata sandi tidak ditulis ke penyimpanan HP maupun log.
- Layanan contoh menyimpan akun di memori saja. Akun baru hilang saat aplikasi ditutup.
- "Ingat saya" hanya menyimpan email.
- Isi otomatis dimatikan untuk kolom kata sandi, agar HP tidak menawarkan untuk menyimpannya. Akibatnya, pengelola kata sandi tidak bisa membantu mengisi.

## Data contoh

- Satu akun contoh tersedia. Email dan kata sandinya ditulis di README fitur akun dan bukan rahasia.
- Tidak ada email yang benar-benar dikirim. Halaman Atur Ulang menampilkan kotak "Mode contoh" berisi kode yang bisa dipakai.
- Kode contoh tetap mengikuti PRD: berlaku 15 menit dan hanya sekali pakai.

## Pilihan untuk tombol Google

| Pilihan | Kelebihan | Kekurangan |
|---|---|---|
| A. Disembunyikan | Tidak ada tombol yang belum berfungsi | Tampilan berbeda dari desain |
| B. Ditampilkan, memberi pesan "belum tersedia" | Sesuai desain dan jujur kepada pengguna | Fungsinya menyusul |
| C. Disimulasikan dengan akun palsu | Halaman Lengkapi Akun bisa dibuat sekarang | Terlihat seolah-olah berfungsi, dan sebagian kodenya dibuang |
| D. Login Google sungguhan | Fitur langsung jadi | Perlu package baru, pendaftaran di Google Cloud, dan backend untuk memeriksa token |

Rekomendasi: **B**. Login Google berprioritas Medium di PRD dan baru aman jika token diperiksa backend.

## Daftar pengujian

Ditulis sebelum kodenya.

**Validasi**

- Email benar, salah format, kosong, serta berisi spasi dan huruf besar.
- Kata sandi 7 dan 8 karakter.
- Konfirmasi sama dan berbeda.
- Kode 5 angka, 6 angka, dan berisi huruf.

**Layanan contoh**

- Masuk berhasil. Email salah dan kata sandi salah menghasilkan kegagalan yang sama.
- Email yang sudah terdaftar ditolak, termasuk jika hanya berbeda huruf besar.
- Kode berlaku sebelum 15 menit, ditolak setelahnya, dan ditolak pada pemakaian kedua.
- Kode lama tidak berlaku setelah kode baru diminta.
- Setelah diatur ulang, kata sandi lama ditolak dan yang baru diterima.

**Presenter**

- Isian salah tidak memanggil layanan.
- Ketukan ganda hanya mengirim satu permintaan.
- Tombol aktif kembali setelah gagal.
- Halaman yang sudah ditutup tidak diperintah lagi.
- Kegagalan tidak terduga menampilkan pesan umum.

**Penyimpanan**

- "Ingat saya" menyimpan email saja, dan menghapusnya jika tidak dicentang.
- Setelah daftar, masuk, dan atur ulang, kata sandi tidak ditemukan di penyimpanan HP.

**Alur layar**

- Daftar, masuk, Beranda, lalu keluar.
- Lupa kata sandi sampai masuk dengan kata sandi baru.
- Tombol kembali dari Beranda tidak membuka halaman Masuk.
- Tombol mata menampilkan dan menyembunyikan kata sandi.
- Semua halaman dapat dipakai di layar 320 x 568, huruf 1,3x, dan saat keyboard terbuka.

Setelah itu dijalankan `flutter analyze`, `flutter test`, build APK, dan perbandingan gambar dengan desain 05 dan 06.

## File yang dibuat/diubah

Pada tahap rencana ini hanya laporan ini yang dibuat.

Saat dikerjakan, README berikut dibuat atau diperbarui: `lib/`, `lib/aplikasi/`, `lib/inti/`, `lib/fitur/`, `lib/fitur/akun/` dan ketiga subfoldernya, `lib/fitur/beranda/` dan kedua subfoldernya, `lib/fitur/pembuka/`, `test/`, `mobile/`, dan README utama. Hasilnya dicatat di `006-halaman-akun-mobile.md`.

## Cara menjalankan

Tidak ada perubahan pada aplikasi.

## Hasil pengujian yang benar-benar dijalankan

Tidak ada, karena belum ada kode.

## Kendala dan temuan

- Desain mobile 05 tidak punya tautan "Lupa kata sandi?". Usulan: sejajar dengan "Ingat saya" di sebelah kanan.
- Desain mobile 05 menulis "Email atau Username". Sesuai keputusan, kolomnya menjadi "Email".
- PRD 5.5.1 belum mencantumkan alamat API untuk akun, padahal bagian 5.5.3 menyebut akun memakai REST. Perlu ditambahkan saat tahap backend.
- Pembatasan percobaan masuk (PRD bab 10) dikerjakan di backend, karena pembatasan di aplikasi mudah dilewati.

## Langkah berikutnya

1. Pemilik repo menyetujui atau mengoreksi rencana ini, terutama pilihan tombol Google dan arti "Ingat saya".
2. Mengerjakan Mobile Tahap 2.
