# Fitur Analisis

Satu **analisis** adalah satu file ulasan yang diunggah pengguna beserta hasilnya. Fitur ini menampilkan daftarnya, mencari, menghapusnya, dan membuka hasil analisis yang selesai di halaman **Detail Analisis**. Beranda dan menu Topik juga mengambil data dari sini.

Datanya masih contoh karena backend belum dibuat. Analisis baru dibuat lewat [fitur unggah](../unggah/README.md), dan hasilnya ikut muncul di daftar ini.

## Pembagian kode

- [`model/`](model/README.md) berisi bentuk data analisis dan sumber datanya.
- [`presenter/`](presenter/README.md) memutuskan apa yang ditampilkan setelah data datang, dicari, atau dihapus, dan menyusun kalimat intisari.
- [`tampilan/`](tampilan/README.md) menggambar halaman Daftar Analisis, Detail Analisis, dan grafiknya.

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

## Isi Detail Analisis

Analisis yang **Selesai** dibuka di Detail Analisis, yang punya empat tab:

| Tab | Isinya | Dari mana datanya |
|---|---|---|
| Ringkasan | Diagram donat, persentase tiap sentimen, intisari, keterangan file, catatan AI | Jumlah sentimen dari daftar, ditambah topik untuk intisari |
| Sentimen | Grafik batang, grafik tren waktu jika ulasan bertanggal | Jumlah sentimen, ditambah tren dari `ambilRincian()` |
| Topik | Topik keluhan dari ulasan negatif | `ambilRincian()` |
| Ulasan | Semua ulasan, bisa dicari, disaring per sentimen dan topik, dan dimuat 20 demi 20 | `ambilUlasan()`, diatur oleh [fitur ulasan](../ulasan/README.md) |

Jumlah sentimen sudah ada di kartu daftar, jadi tidak diminta ulang. Yang diminta saat halaman dibuka hanya **rincian**, yaitu topik dan tren. Ulasan baru diminta saat tab Ulasan pertama kali dibuka.

Analisis yang belum selesai, atau gagal, membuka halaman Status Proses dari [fitur unggah](../unggah/README.md).

### Keterangan file

Analisis hasil unggahan membawa `KeteranganBerkas`: berapa ulasan diterima, dan berapa baris kosong, duplikat, rating tidak sesuai, serta tanggal tidak sesuai. Tab Ringkasan menampilkannya di atas catatan AI, misalnya:

```text
ⓘ 7 ulasan diterima.
  3 baris kosong dan 5 ulasan duplikat dilewati.
```

Analisis contoh bawaan tidak punya keterangan ini, jadi bagian itu tidak tampil untuk mereka.

## Aturan topik keluhan

Topik keluhan hanya dibentuk dari **ulasan negatif** (PRD 7.4). Karena itu persentasenya juga dihitung dari jumlah ulasan negatif, dan tulisan "dari ulasan negatif" selalu ditampilkan. Contohnya, Gojek punya 325 ulasan negatif dan 117 di antaranya membahas Masalah Login, jadi Masalah Login tertulis 36%, bukan 9% dari 1.250 ulasan.

Ada tiga hal yang perlu diingat:

- Jika ulasan negatifnya kurang dari 20, topik tidak dibentuk dan tab Topik menjelaskan alasannya. Analisis **Ulasan Flip** (12 ulasan negatif) dibuat untuk mencoba keadaan ini.
- Tidak semua ulasan negatif masuk topik. Sisanya disebut di bawah daftar, misalnya "30 ulasan negatif tidak masuk topik mana pun.", agar jumlah persentase yang kurang dari 100% tidak membingungkan.
- Desain 11 punya kartu "Lainnya". Kartu itu tidak dibuat, karena PRD tidak mengenal topik Lainnya. Sisanya cukup disebut dengan kalimat tadi.

Kartu topik membuka **Detail Topik**, yang kodenya ada di [fitur topik](../topik/README.md).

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
| `demo@contoh.com` | Tujuh analisis dengan semua status. Gojek punya tren, Shopee tidak bertanggal, Traveloka sebagian bertanggal, dan Flip tidak punya topik maupun rating |
| `gagal@contoh.com` | Keadaan gagal, lalu satu analisis setelah menekan Coba lagi |
| Akun yang Anda daftarkan sendiri | Keadaan kosong |

Kata sandi kedua akun contoh adalah `demo12345`. Analisis yang dihapus muncul lagi setelah aplikasi dibuka ulang.
