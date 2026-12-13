# Fitur Profil

Profil menampilkan nama dan email pengguna, lalu tombol **Keluar**. Halaman ini masih sementara. Edit profil, ubah kata sandi, dan tentang aplikasi dibuat pada tahap berikutnya sesuai `docs/design/14-Profil.png`.

- [`presenter/`](presenter/README.md) mengatur proses keluar.
- [`tampilan/`](tampilan/README.md) menggambar halamannya.

Folder `model/` belum ada, karena data pengguna dan fungsi `keluar()` masih diambil dari [fitur akun](../akun/README.md).

## Yang terjadi saat Keluar ditekan

1. Halaman memanggil `presenter.keluar()`.
2. Layanan akun melupakan pengguna yang sedang masuk. Sejak saat itu data analisisnya tidak bisa diambil lagi.
3. Halaman Masuk dibuka, dan semua halaman sebelumnya ditutup.

Langkah 3 penting untuk HP yang dipakai bergantian. Beranda dan Daftar Analisis milik pengguna lama ikut tertutup, sehingga pengguna berikutnya tidak melihat datanya.
