# Fitur Beranda

Beranda adalah tab pertama setelah pengguna masuk. Isinya ringkasan dari **satu** analisis, yaitu analisis selesai yang terbaru, mengikuti `docs/design/07-Dashboard.png`.

- [`presenter/`](presenter/README.md) memilih analisis yang diringkas.
- [`tampilan/`](tampilan/README.md) menggambar halamannya.

Folder `model/` tidak ada karena datanya sama dengan [fitur analisis](../analisis/README.md).

## Yang ditampilkan

| Bagian | Isi |
|---|---|
| Sapaan | Nama pengguna dan nama analisis yang diringkas |
| Empat kartu angka | Total ulasan, serta persentase dan jumlah setiap sentimen |
| Analisis Terbaru | Kartu untuk membuka detailnya |
| Baris "2 analisis belum selesai" | Membuka tab Analisis. Hilang jika semuanya sudah selesai |
| Analisis Baru | Membuka halaman unggah |

Label "Data contoh" di kanan atas hanya muncul selama aplikasi memakai layanan contoh.

## Contoh pemilihan analisis

Akun demo punya analisis berikut, diurutkan dari yang terbaru:

| Analisis | Status | Dipakai di Beranda |
|---|---|---|
| BRImo | Menunggu | Dihitung sebagai belum selesai |
| DANA | Diproses | Dihitung sebagai belum selesai |
| Gojek | Selesai | **Diringkas**, karena selesai dan paling baru |
| Shopee | Selesai | Tidak, karena lebih lama |

Jika Gojek dihapus, ringkasan berpindah ke Shopee. Jika belum ada yang selesai, Beranda menulis "Belum ada analisis yang selesai" dan tidak menampilkan angka 0%, karena 0% bisa dikira hasil sungguhan.
