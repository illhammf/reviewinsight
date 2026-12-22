# Fitur Aplikasi

Setiap fitur punya folder sendiri, sehingga kode yang saling berkaitan mudah ditemukan.

| Folder | Isi |
|---|---|
| [`pembuka/`](pembuka/README.md) | Splash dan onboarding |
| [`akun/`](akun/README.md) | Masuk, daftar, dan lupa kata sandi |
| [`beranda/`](beranda/README.md) | Ringkasan analisis selesai yang terbaru |
| [`analisis/`](analisis/README.md) | Daftar analisis, pencarian, hapus, dan Detail Analisis |
| [`topik/`](topik/README.md) | Daftar topik keluhan, menu Topik, dan Detail Topik |
| [`ulasan/`](ulasan/README.md) | Daftar ulasan yang bisa dicari, disaring per sentimen dan topik, dan dimuat bertahap. Juga Ulasan Topik dan Detail Ulasan |
| [`unggah/`](unggah/README.md) | Unggah Dataset (memilih dan memeriksa file CSV) dan Status Proses |
| [`profil/`](profil/README.md) | Profil, Edit Profil (nama), Ubah Kata Sandi, Tentang Aplikasi, dan Keluar |

## Pola Model-View-Presenter

Kode setiap fitur dibagi menjadi tiga bagian. Bayangkan sebuah restoran:

- **Model** adalah dapur. Tugasnya menyediakan data.
- **Tampilan** (*View*) adalah meja pelanggan. Tugasnya menampilkan sesuatu dan menerima sentuhan.
- **Presenter** adalah pelayan. Ia menerima permintaan dari meja, mengambilnya dari dapur, lalu mengantarkan hasilnya.

```text
Pengguna menekan tombol
        │
        v
    Tampilan ──────> Presenter ──────> Model
        ^                │
        └── perintah ────┘
```

Presenter tidak mengenal layar secara langsung. Ia hanya mengenal **kontrak**, yaitu daftar perintah yang bisa dijalankan tampilan. Karena itu, logikanya dapat diuji tanpa membuka aplikasi.

## Urutan membaca kode

Cara termudah memahami sebuah fitur adalah mengikuti satu perjalanan data. Contohnya Daftar Analisis:

1. `analisis/model/analisis.dart` memperlihatkan bentuk datanya.
2. `analisis/model/layanan_analisis.dart` menyebutkan apa saja yang bisa diminta.
3. `analisis/tampilan/kontrak_analisis.dart` menyebutkan apa saja yang bisa ditampilkan.
4. `analisis/presenter/presenter_daftar_analisis.dart` menghubungkan keduanya.
5. `analisis/tampilan/halaman_daftar_analisis.dart` menggambar hasilnya.

Setelah itu buka `test/presenter_analisis_test.dart`. Setiap pengujian di sana adalah contoh singkat cara presenter bekerja.

## Memakai kode dari fitur lain

Beranda meringkas data analisis, jadi ia mengambil model dari folder `analisis/`. Profil juga begitu: datanya milik fitur akun, jadi `profil/` memakai `akun/model/` dan dasar formulir dari `akun/presenter/`. Fitur topik dan ulasan juga begitu: topik dan ulasan adalah bagian dari hasil analisis, jadi `topik/` dan `ulasan/` tidak punya folder `model/` sendiri. Fitur yang membutuhkan data lain boleh mengambil `model/` milik fitur tersebut. Widget umum yang dipakai beberapa fitur dipindahkan ke `inti/`. Contohnya kolom cari, yang dipakai Daftar Analisis dan daftar ulasan, ada di `inti/kolom_cari.dart`. Widget yang khusus untuk satu jenis data tetap di fitur pemiliknya, walaupun dipakai fitur lain. Contohnya `KartuUlasan` ada di `ulasan/tampilan/`, dan Detail Topik mengimpornya dari sana.

## Membuat fitur baru

Buat folder dengan susunan berikut, lalu tambahkan README di setiap foldernya:

```text
fitur/<nama>/
  model/
  tampilan/
  presenter/
```

Folder `model/` boleh tidak dibuat jika datanya sudah ada di fitur lain, seperti `topik/` dan `ulasan/`.

Contoh paling sederhana ada di [`pembuka/`](pembuka/README.md). Contoh yang memuat data ada di [`analisis/`](analisis/README.md). Contoh yang bekerja dengan file dan waktu, yaitu memeriksa file di latar dan bertanya status berkala, ada di [`unggah/`](unggah/README.md).
