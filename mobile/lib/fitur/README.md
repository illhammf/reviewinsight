# Fitur Aplikasi

Setiap fitur punya folder sendiri, sehingga kode yang saling berkaitan mudah ditemukan.

| Folder | Isi |
|---|---|
| [`pembuka/`](pembuka/README.md) | Splash dan onboarding |
| [`akun/`](akun/README.md) | Masuk, daftar, dan lupa kata sandi |
| [`beranda/`](beranda/README.md) | Beranda sementara dengan tombol Keluar |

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

## Membuat fitur baru

Buat folder dengan susunan berikut, lalu tambahkan README di setiap foldernya:

```text
fitur/analisis/
  model/
  tampilan/
  presenter/
```

Contoh nyata yang bisa ditiru ada di [`pembuka/`](pembuka/README.md).
