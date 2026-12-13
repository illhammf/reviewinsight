# Fitur Aplikasi

Setiap fitur punya folder sendiri, sehingga kode yang saling berkaitan mudah ditemukan.

| Folder | Isi |
|---|---|
| [`pembuka/`](pembuka/README.md) | Splash dan onboarding |
| [`akun/`](akun/README.md) | Masuk, daftar, dan lupa kata sandi |
| [`beranda/`](beranda/README.md) | Ringkasan analisis selesai yang terbaru |
| [`analisis/`](analisis/README.md) | Daftar analisis, pencarian, hapus, dan Detail Analisis |
| [`topik/`](topik/README.md) | Daftar topik keluhan, menu Topik, dan Detail Topik |
| [`profil/`](profil/README.md) | Data akun dan tombol Keluar (sementara) |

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

Beranda meringkas data analisis, jadi ia mengambil model dari folder `analisis/`. Fitur topik juga begitu: topik adalah bagian dari hasil analisis, jadi `topik/` tidak punya folder `model/` sendiri. Fitur yang membutuhkan data lain boleh mengambil `model/` milik fitur tersebut. Widget yang dipakai beberapa fitur sebaiknya dipindahkan ke `inti/`, kecuali jika widget itu memang khusus untuk analisis.

## Membuat fitur baru

Buat folder dengan susunan berikut, lalu tambahkan README di setiap foldernya:

```text
fitur/ulasan/
  model/
  tampilan/
  presenter/
```

Folder `model/` boleh tidak dibuat jika datanya sudah ada di fitur lain, seperti `topik/`.

Contoh paling sederhana ada di [`pembuka/`](pembuka/README.md). Contoh yang memuat data ada di [`analisis/`](analisis/README.md).
