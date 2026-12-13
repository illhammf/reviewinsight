# Fitur Analisis

Satu **analisis** adalah satu file ulasan yang diunggah pengguna beserta hasilnya. Fitur ini menampilkan daftarnya, mencari, dan menghapusnya. Beranda juga mengambil data dari sini.

Datanya masih contoh karena backend belum dibuat. Halaman unggah dan detail analisis juga belum ada, jadi yang terbuka baru penanda.

## Pembagian kode

- [`model/`](model/README.md) berisi bentuk data analisis dan sumber datanya.
- [`presenter/`](presenter/README.md) memutuskan apa yang ditampilkan setelah data datang, dicari, atau dihapus.
- [`tampilan/`](tampilan/README.md) menggambar halaman Daftar Analisis.

Cara ketiganya bekerja sama dijelaskan di [README fitur](../README.md).

## Empat status analisis

| Status | Artinya | Yang terlihat di kartu |
|---|---|---|
| Menunggu | Sudah disimpan, belum giliran diproses | Nama aplikasi dan tanggal |
| Diproses | Sedang dikerjakan | Nama aplikasi dan tanggal |
| Selesai | Hasilnya siap dilihat | Ditambah jumlah ulasan |
| Gagal | Berhenti karena kesalahan | Ditambah alasan gagal |

Jumlah ulasan hanya ditulis setelah selesai, karena sebelum itu angkanya belum pasti.

## Empat keadaan halaman

Status di atas milik sebuah analisis. Halamannya sendiri juga punya empat keadaan, karena data dari internet tidak langsung tersedia:

| Keadaan | Penyebab | Yang terlihat |
|---|---|---|
| Memuat | Data belum datang | Putaran |
| Kosong | Data datang, tetapi tidak ada isinya | "Belum ada analisis" dan tombol Analisis Baru |
| Gagal | Data tidak bisa diambil | "Data tidak dapat dimuat" dan tombol Coba lagi |
| Ada data | Data datang dan ada isinya | Daftar kartu |

Kosong dan gagal sengaja dibedakan. Jika internet mati tetapi halaman menulis "Belum ada analisis", pengguna bisa mengira datanya hilang.

## Contoh perjalanan menghapus analisis

1. Pengguna menekan titik tiga pada kartu Gojek, lalu **Hapus**. Halaman memanggil `presenter.hapus(analisis)`.
2. Presenter meminta halaman bertanya dulu lewat `konfirmasiHapus()`. Jika jawabannya **Batal**, proses berhenti di sini.
3. Kartu menjadi pudar dan menampilkan putaran, sehingga tidak bisa ditekan lagi.
4. Presenter memanggil `layanan.hapus(4)`. Angka 4 adalah nomor analisis Gojek.
5. Kartu hilang dan muncul pesan "Analisis dihapus." Saat Beranda dibuka, datanya dimuat ulang sehingga angkanya ikut berubah.

Jika langkah 4 gagal, kartu kembali seperti semula dan muncul "Analisis gagal dihapus. Coba lagi."

## Akun untuk mencoba

| Email | Yang terlihat |
|---|---|
| `demo@contoh.com` | Enam analisis dengan semua status |
| `gagal@contoh.com` | Keadaan gagal, lalu satu analisis setelah menekan Coba lagi |
| Akun yang Anda daftarkan sendiri | Keadaan kosong |

Kata sandi kedua akun contoh adalah `demo12345`. Analisis yang dihapus muncul lagi setelah aplikasi dibuka ulang.
