# Fitur Topik

Fitur ini menampilkan **topik keluhan**, yaitu kelompok ulasan negatif yang membahas hal yang sama, misalnya Masalah Login atau Pengiriman Lambat. Ada tiga tempat topik muncul:

| Tempat | Isinya |
|---|---|
| Tab Topik di Detail Analisis | Topik dari analisis yang sedang dibuka |
| Menu Topik di menu bawah | Topik dari analisis selesai yang terbaru (PRD 6.1) |
| Halaman Detail Topik | Kata kunci, contoh ulasan, dan tombol menuju semua ulasan topik itu |

Tab Topik dan menu Topik memakai widget yang sama, `DaftarTopik`, sehingga tampilannya selalu sama.

## Pembagian kode

- [`presenter/`](presenter/README.md) memilih analisis untuk menu Topik dan memuat Detail Topik.
- [`tampilan/`](tampilan/README.md) menggambar daftar topik, menu Topik, dan Detail Topik.

Folder `model/` tidak ada. Data topik adalah bagian dari hasil analisis, jadi bentuk datanya dan cara mengambilnya ada di [model analisis](../analisis/model/README.md): `TopikKeluhan`, `DetailTopik`, `ambilRincian()`, dan `ambilDetailTopik()`.

Daftar semua ulasan satu topik dibuat oleh [fitur ulasan](../ulasan/README.md), bukan di sini.

## Persentase dari ulasan negatif

Topik hanya dicari di antara ulasan negatif (PRD 7.4), jadi persentasenya juga dihitung dari jumlah ulasan negatif:

```text
Gojek: 1.250 ulasan, 325 di antaranya negatif.
Masalah Login: 117 ulasan negatif.

117 / 325 = 36%   ← yang ditampilkan, "dari ulasan negatif"
117 / 1.250 = 9%  ← tidak dipakai
```

Agar tidak keliru dibaca, halaman selalu menulis "Persentase dihitung dari ulasan negatif" atau "36% dari ulasan negatif".

## Contoh perjalanan menu Topik

1. Pengguna menekan **Topik** di menu bawah. `HalamanTopik` memanggil `presenter.muat()`.
2. Presenter memuat daftar analisis, sama seperti Beranda.
3. Dari daftar itu, presenter memilih analisis **Selesai** yang paling baru dengan `analisisSelesaiTerbaru()`. Untuk akun demo, hasilnya Ulasan Gojek.
4. Presenter meminta topik Gojek dengan `layanan.ambilRincian(4)`.
5. Halaman menampilkan "Dari Ulasan Gojek" dan keempat topiknya.

Jika Gojek dihapus, menu Topik memuat ulang saat dibuka lagi dan berpindah ke analisis selesai berikutnya, yaitu Shopee. Jika belum ada analisis yang selesai, halaman menulis "Belum ada analisis yang selesai".

## Detail Topik

Detail Topik berisi nama topik, jumlah dan persentasenya, kata kunci, paling banyak lima contoh ulasan, tombol **Lihat semua ulasan topik ini**, dan catatan bahwa hasil AI dapat keliru.

Contoh ulasan diambil dari ulasan analisis yang sama, yaitu lima ulasan pertama topik itu menurut urutan daftar ulasan (tanggal terbaru dulu). Karena sumbernya sama, contoh di Detail Topik pasti juga muncul di daftar ulasan, di urutan teratas. Kartu contoh bisa ditekan untuk membuka Detail Ulasan.

```text
Detail Topik: Masalah Login
├── kartu contoh ──────────────────> Detail Ulasan
└── Lihat semua ulasan topik ini ──> Ulasan Topik (117 ulasan, dimuat bertahap)
                                     └── kartu ulasan ──> Detail Ulasan
```

Ulasan Topik dibuat sebagai halaman sendiri, bukan dengan membuka tab Ulasan di Detail Analisis. Alasannya, Detail Topik juga bisa dibuka dari menu Topik, yang tidak punya tab Ulasan.
