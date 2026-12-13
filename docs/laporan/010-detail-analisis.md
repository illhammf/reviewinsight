# Laporan 010: Detail Analisis dan Topik

Tanggal: 13 Desember 2026

Status: **Selesai dengan data contoh.** Belum terhubung ke backend dan belum dicoba di HP.

## Yang dikerjakan

Mobile Tahap 4 sesuai [rencana 009](009-rencana-detail-analisis.md), dengan keenam usulannya:

1. Topik keluhan mengikuti PRD 7.4: hanya dari ulasan negatif, dengan persentase "dari ulasan negatif". Angka contohnya baru, kartu "Lainnya" tidak dibuat, ikon diganti nomor urut, dan sisa ulasan negatif disebut dalam satu kalimat.
2. Tren sentimen memakai tiga garis dan keterangan warna. Jika ulasan tidak bertanggal, grafik diganti kalimat penjelasan.
3. Detail Topik sederhana: nama, jumlah dan persentase dari ulasan negatif, kata kunci, paling banyak lima contoh ulasan, dan catatan AI. Tombol "Lihat semua ulasan topik ini" menunggu tahap Daftar Ulasan.
4. Intisari disusun dari angka dengan aturan tetap, bukan oleh AI.
5. Grafik dibuat tanpa package: donat dan tren dengan `CustomPainter`, batang dengan `Container`.
6. Analisis contoh baru **Ulasan Flip** dengan 12 ulasan negatif, untuk mencoba keadaan topik tidak dibentuk.

Halaman yang sekarang ada:

- **Detail Analisis** dengan tab Ringkasan, Sentimen, Topik, dan Ulasan. Tab Ulasan masih penanda.
- **Detail Topik**, dibuka dari kartu topik.
- **Menu Topik** di menu bawah, berisi topik dari analisis selesai yang terbaru (PRD 6.1). Isinya memakai widget yang sama dengan tab Topik.

Setiap halaman punya keadaan memuat, gagal dengan tombol Coba lagi, dan ada data. Detail Analisis dan Detail Topik juga punya keadaan "tidak ditemukan" dengan tombol Kembali, misalnya jika analisisnya sudah dihapus. Menu Topik juga punya keadaan "Belum ada analisis" dan "Belum ada analisis yang selesai".

Tidak ada package baru.

## Perbaikan aturan intisari

Sesuai permintaan Anda, aturan intisari di rencana 009 diubah:

| Hal | Rencana 009 | Sekarang |
|---|---|---|
| Yang dibandingkan | Persentase | **Jumlah ulasan**. 1.001 positif dan 1.000 negatif sama-sama tertulis 40%, tetapi positif tetap terbanyak |
| "Lebih dari separuh" | Persentase di atas 50 | Jumlah dikali 2 lebih besar dari total. 501 dari 1.000 tetap "sebagian besar", walaupun tertulis 50% |
| Sama banyak | Dua sentimen mana pun | Hanya jika **dua sentimen tertinggi** sama. Positif 60, netral 20, negatif 20 tetap "Sebagian besar ulasan bernada positif" |
| Ketiganya sama | Belum diatur | "Ulasan positif, netral, dan negatif sama banyak." |
| Kalimat dua sentimen sama | "... sama banyak (40%)." | "Ulasan positif dan netral sama banyak, masing-masing 5 ulasan." Jumlah dipakai karena persentase hasil pembulatannya bisa berbeda satu, misalnya 5, 5, 3 menjadi 39%, 38%, 23% |
| Dua topik teratas sama | Belum diatur | "Keluhan yang paling sering muncul adalah A dan B, masing-masing N ulasan negatif." |

Semua kasus itu diuji di `intisari_test.dart`.

## Perubahan lain dari rencana

| Hal | Rencana 009 | Hasil |
|---|---|---|
| Catatan tanggal tren | "Dihitung dari 520 dari 650 ulasan yang memiliki tanggal." | "Dihitung dari 520 ulasan yang memiliki tanggal, dari total 650." Lebih mudah dibaca |
| Analisis tanpa ulasan negatif | Belum diatur | Kalimatnya sendiri: "Analisis ini tidak memiliki ulasan negatif, jadi tidak ada topik keluhan." Tanpa ini, tertulis "hanya 0" |
| `kartu_ulasan.dart` | Di `topik/tampilan/` | Di `analisis/tampilan/`, karena Daftar Ulasan nanti juga memakainya |
| Grafik batang | `CustomPainter` | `Container` biasa, karena cukup dan lebih mudah dipahami |
| File tambahan | | `pemuat_rincian.dart` dan `keadaan_rincian.dart` (cara memuat yang sama untuk Detail Analisis dan Detail Topik), `kepala_analisis.dart`, `tanda_warna.dart`, `inti/bilah_judul.dart`, `inti/catatan_ai.dart` |
| Tab Ringkasan dan Sentimen saat memuat | Kepala tampil, putaran di bawah tab | Sama. Ketiga tab berisi data menampilkan putaran, gagal, atau tidak ditemukan di tempat isinya |

PRD 5.4.3 yang bertentangan dengan 6.3 dan 5.5.3 diputuskan mengikuti 6.3 dan 5.5.3: unggah dari aplikasi, dan Flutter memakai GraphQL untuk ringkasan, sentimen, dan topik. Hal ini dicatat di [README model analisis](../../mobile/lib/fitur/analisis/model/README.md), bagian "Mengganti data contoh dengan API".

## Perbandingan dengan desain 09, 10, dan 11

Tangkapan layar di 393 x 852 dibandingkan dengan ketiga desain. Susunan, ukuran, dan warnanya mirip: kepala analisis, deretan tab bergaris bawah ungu, donat dengan keterangan di kanan, kotak intisari ungu pucat, tiga batang bergradasi, grafik tren dengan garis bantu, dan kartu topik putih.

Perbedaan yang disengaja:

| Bagian | Desain | Aplikasi | Alasan |
|---|---|---|---|
| Logo | Logo Gojek | Logo ReviewInsight | Data tidak berisi logo aplikasi yang diulas |
| Keterangan kepala | "1.250 ulasan • 20 Jun 2025" | "Gojek • 1.250 ulasan • 20 Jun 2025" | Sama dengan kartu Daftar Analisis |
| Batang sentimen | Persentase saja | Ditambah "775 ulasan" | PRD 7.3 meminta jumlah dan persentase |
| Tren | Dua garis, tanpa keterangan dan angka sumbu | Tiga garis, keterangan warna, angka 0 dan puncak | Usulan 2 |
| Topik | Ikon, persen dari semua ulasan, kartu Lainnya | Nomor urut, persen dari ulasan negatif, kalimat sisa | PRD 7.4, usulan 1 |
| Catatan AI | Tidak ada | Di tab Ringkasan, Sentimen, Topik, Detail Topik, dan menu Topik | PRD 9 |

Satu masalah ditemukan dari tangkapan layar dan sudah diperbaiki: di layar 393, tulisan tab "Ringkasan" terpotong. Penyebabnya, pemeriksaan lebar menjumlahkan semua nama tab, padahal setiap tab mendapat lebar yang sama. Sekarang yang diperiksa adalah nama tab terpanjang. Di layar 393 keempat tab muat dan sama lebar. Di layar 320 atau huruf 2x, deretan tab berubah menjadi bisa digeser.

## File yang dibuat/diubah

Di dalam `mobile/lib/`:

| Lokasi | Baru | Diubah |
|---|---|---|
| `fitur/analisis/model/` | `persentase.dart`, `rincian_analisis.dart`, `detail_topik.dart`, `ulasan.dart`, `data_contoh.dart` | `analisis.dart`, `layanan_analisis.dart`, `layanan_analisis_contoh.dart` |
| `fitur/analisis/presenter/` | `pemuat_rincian.dart`, `presenter_detail_analisis.dart`, `intisari.dart` | `pemuat_analisis.dart` |
| `fitur/analisis/tampilan/` | `halaman_detail_analisis.dart`, `kepala_analisis.dart`, `tab_ringkasan.dart`, `tab_sentimen.dart`, `grafik_donat.dart`, `grafik_batang.dart`, `grafik_tren.dart`, `tanda_warna.dart`, `kartu_ulasan.dart`, `keadaan_rincian.dart`, `kontrak_detail_analisis.dart` | `kontrak_analisis.dart` |
| `fitur/topik/` (folder baru) | `presenter/presenter_topik_terbaru.dart`, `presenter/presenter_detail_topik.dart`, `tampilan/halaman_topik.dart`, `tampilan/halaman_detail_topik.dart`, `tampilan/daftar_topik.dart`, `tampilan/kontrak_topik.dart` | |
| `fitur/beranda/` | | `presenter/presenter_beranda.dart`, `tampilan/halaman_beranda.dart` |
| `inti/` | `bilah_judul.dart`, `catatan_ai.dart` | `format.dart`, `halaman_sementara.dart` |
| `aplikasi/` | | `aplikasi.dart`, `rute.dart`, `kerangka_utama.dart`, `tema/tema.dart`, `tema/warna.dart` |

Di `mobile/test/` ada 5 file pengujian baru: `persentase_test.dart`, `intisari_test.dart`, `presenter_detail_analisis_test.dart`, `presenter_topik_test.dart`, dan `alur_detail_test.dart`. File `bantuan_uji.dart`, `analisis_test.dart`, `format_test.dart`, `layanan_analisis_contoh_test.dart`, dan `alur_analisis_test.dart` disesuaikan. Di `alur_analisis_test.dart`, pemeriksaan bahwa menu Topik masih penanda dihapus, karena menu Topik sekarang sudah berisi.

README baru dibuat untuk `fitur/topik/`, `fitur/topik/presenter/`, dan `fitur/topik/tampilan/`. README yang isinya berubah ikut diperbarui: root, `mobile/`, `lib/`, `aplikasi/`, `aplikasi/tema/`, `inti/`, `fitur/`, `fitur/analisis/` beserta ketiga subfoldernya, `fitur/beranda/presenter/`, dan `test/`.

Untuk belajar, bagian yang paling banyak menjelaskan konsep baru adalah:

- "Susunan Detail Analisis" dan "Menggambar grafik sendiri dengan CustomPainter" di [README tampilan analisis](../../mobile/lib/fitur/analisis/tampilan/README.md).
- "Pemuat kedua untuk halaman rincian" dan "Aturan intisari" di [README presenter analisis](../../mobile/lib/fitur/analisis/presenter/README.md).
- "Topik keluhan memakai sealed class juga" di [README model analisis](../../mobile/lib/fitur/analisis/model/README.md).
- [README fitur topik](../../mobile/lib/fitur/topik/README.md).

## Cara menjalankan

```bash
cd mobile
flutter pub get
flutter run
```

Masuk dengan `demo@contoh.com` dan kata sandi `demo12345`.

| Yang dicoba | Caranya |
|---|---|
| Detail lengkap dengan tren | Beranda, tekan kartu Ulasan Gojek |
| Tab Topik dan Detail Topik | Di Detail Analisis Gojek, tab Topik, lalu tekan Masalah Login |
| Tidak ada tanggal, sisa ulasan negatif | Tab Analisis, buka Ulasan Shopee, lihat tab Sentimen dan Topik |
| Sebagian ulasan bertanggal | Buka Ulasan Traveloka, tab Sentimen |
| Topik tidak dibentuk | Buka Ulasan Flip, tab Ringkasan dan Topik |
| Menu Topik | Tekan Topik di menu bawah |
| Menu Topik berpindah | Hapus Ulasan Gojek, lalu buka menu Topik. Isinya menjadi Shopee |
| Analisis belum selesai | Buka Ulasan DANA. Yang tampil masih penanda Status Proses |

## Hasil pengujian

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Tidak ada masalah |
| `flutter test -j 1` | 225 pengujian lulus, termasuk pengujian dari tahap sebelumnya |
| `flutter build apk --debug` | Berhasil |
| Perbandingan gambar dengan desain 09, 10, dan 11 | Mirip, dengan perbedaan yang disengaja di atas. Satu masalah tab terpotong ditemukan dan diperbaiki |
| Layar 320 x 568 (huruf 1x dan 1,3x), 360 x 800 (huruf 2x), dan 800 x 360 | Semua tab, Detail Topik, dan menu Topik dapat dipakai. Diuji di `alur_detail_test.dart` dan dilihat dari tangkapan layar |
| Audit README dan komentar | Semua folder punya README, semua file baru dijelaskan, semua class dan fungsi baru punya komentar `///` |
| Pemeriksaan ulang kode | Pembatasan posisi tanggal di grafik tren diamankan agar tidak error jika tulisan tanggal lebih lebar dari grafiknya |

Pengujian juga diperiksa dengan merusak salinan kode secara sengaja di 17 tempat. Contohnya: intisari membandingkan persen yang dibulatkan, sentimen yang sama di bawah tertinggi dianggap "sama banyak", jawaban lama dipakai, detail topik akun lain bisa dibuka, tren digambar tanpa tanggal, label "Data contoh" selalu tampil, dan menu Topik memakai analisis terlama. Pada percobaan pertama, 15 tertangkap dan 2 lolos:

| Kerusakan yang lolos | Penyebab | Perbaikan |
|---|---|---|
| Persen topik dihitung dari jumlah semua topik, bukan dari ulasan negatif | Pada Gojek keduanya sama, yaitu 325. Persen Shopee, yang punya sisa 30 ulasan, belum diperiksa | Tes baru di `persentase_test.dart`, dan tes Shopee di `alur_detail_test.dart` sekarang memeriksa "210 ulasan negatif (35%)" |
| Menu Topik tidak dimuat ulang saat dibuka lagi | Tes yang ada membuka menu Topik pertama kali setelah Gojek dihapus | Tes baru: buka menu Topik, hapus Gojek, lalu buka menu Topik lagi |

Setelah kedua tes itu ditambahkan, kedua kerusakan tersebut tertangkap. Salinan kode untuk percobaan ini sudah dihapus.

Pengujian awalnya ditulis lebih dulu dan dipastikan gagal, baru kemudian kodenya dibuat.

## Kendala

- Belum dicoba di HP atau emulator.
- Semua data masih contoh. Topik, kata kunci, dan contoh ulasan ditulis tangan, bukan hasil AI.
- Tab Ulasan, halaman Status Proses, dan halaman unggah masih berupa penanda.
- Perlindungan data milik pengguna lain baru ditiru di layanan contoh. Backend tetap harus memeriksa pemilik analisis dan topik pada setiap permintaan.
- File PRD 1.3 di `docs/` masih dimiliki `root`. Perintah untuk menyamakannya ada di [rencana 009](009-rencana-detail-analisis.md), bagian "Lain-lain".

Yang masih perlu diputuskan di PRD (sudah disebut di rencana 009):

- PRD 5.4.3 langkah 1, 7, dan 8 masih menulis unggah lewat web dan Flutter hanya memakai REST. Untuk sementara, aplikasi mengikuti 6.3 dan 5.5.3.
- PB-30 bernama "Aplikasi membuat konten saat offline". Kemungkinan maksudnya "memuat".
- Desain 13 menulis "Kategori" untuk topik. Dibahas saat tahap Daftar Ulasan.

## Langkah berikutnya

1. Coba di HP dengan langkah di atas.
2. Commit jika sudah sesuai.
3. Mobile Tahap 5: Daftar Ulasan dan Detail Ulasan (desain 12 dan 13), termasuk tab Ulasan dan tombol "Lihat semua ulasan topik ini" di Detail Topik.
