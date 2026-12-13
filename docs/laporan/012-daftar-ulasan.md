# Laporan 012: Daftar Ulasan dan Detail Ulasan

Tanggal: 13 Desember 2026

Status: **Selesai dengan data contoh.** Belum terhubung ke backend dan belum dicoba di HP.

## Yang dikerjakan

Mobile Tahap 5 sesuai [rencana 011](011-rencana-daftar-ulasan.md), dengan keenam usulannya dan dua penegasan Anda.

| Usulan | Hasil |
|---|---|
| 1. Fitur `ulasan/` dan halaman Ulasan Topik | Folder baru `lib/fitur/ulasan/`. "Lihat semua ulasan topik ini" di Detail Topik membuka halaman Ulasan Topik |
| 2. Tanpa tombol filter | Hanya chip Semua, Positif, Netral, Negatif |
| 3. Kartu mengikuti desain 12 | "★ 4", teks paling banyak 4 baris. Juga dipakai contoh ulasan di Detail Topik, yang sekarang bisa ditekan |
| 4. Skor sebagai keyakinan model | Baris "Keyakinan model 92%" di Detail Ulasan, disembunyikan jika kosong, dengan catatan bahwa angka itu bukan jaminan labelnya benar |
| 5. Pemuatan bertahap otomatis | 20 per halaman, diminta saat sisa daftar di bawah layar kurang dari 300 piksel. Satu permintaan dalam satu waktu. Gagal di halaman berikutnya tidak menghapus ulasan yang sudah tampil. Jeda 0,4 detik saat mengetik, tombol cari di keyboard langsung mengirim |
| 6. Ulasan contoh dibuat oleh kode | 4.520 ulasan untuk lima analisis selesai, jumlahnya sama dengan angka di tab lain |

Penegasan Anda:

- **Keyakinan model.** Artinya dijelaskan di [README fitur ulasan](../../mobile/lib/fitur/ulasan/README.md), bagian "Keyakinan model", lengkap dengan contoh mengapa model bisa yakin tetapi keliru.
- **Urutan.** Tanggal terbaru dulu, ulasan tanpa tanggal di akhir, lalu nomor (id) terkecil sebagai penentu kedua, juga untuk ulasan tanpa tanggal. Alasannya dijelaskan di README yang sama, bagian "Urutan ulasan". Pengujiannya ada di `layanan_analisis_contoh_test.dart`:
  - urutan seluruh ulasan setiap analisis selesai, diambil halaman demi halaman;
  - ulasan bertanggal sama diurutkan menurut nomor;
  - kata kunci dan sentimen tidak mengubah urutan;
  - tidak ada nomor ganda di antara semua halaman, dan jumlahnya sama dengan total, sehingga tidak ada yang terlewat.

Halaman yang sekarang ada:

- **Tab Ulasan** di Detail Analisis: kolom cari, chip sentimen, jumlah ulasan, kartu, dan bagian bawah (putaran, Coba lagi, atau "Semua ulasan sudah ditampilkan.").
- **Ulasan Topik**: nama topik, "Ulasan Gojek • 117 ulasan negatif", lalu daftar yang sama tanpa chip.
- **Detail Ulasan**: teks lengkap, sentimen, bintang, lalu baris Tanggal, Topik, Aplikasi, dan Keyakinan model. Baris yang datanya kosong tidak ditampilkan.

Daftar kosong dibedakan menjadi "Belum ada ulasan" (tanpa saringan pun kosong) dan "Tidak ada ulasan yang cocok" (karena kata kunci atau chip). Nama penulis ulasan tidak ditampilkan di mana pun (PRD 10). Tulisan "Kategori" tidak dipakai.

Tidak ada package baru.

## PRD 1.4

Saat Tahap 5 sedang dikerjakan, PRD di `docs/` berganti dari 1.3 ke 1.4. Isinya saya bandingkan dengan 1.3. Perubahan yang menyangkut tahap ini:

| Bagian | PRD 1.4 | Kode |
|---|---|---|
| 7.5 | Daftar ulasan mendukung filter sentimen **dan topik**, dan diurutkan dari tanggal terbaru | Sudah sesuai. Filter topik ada di layanan (`idTopik`) dan dipakai halaman Ulasan Topik |
| 8 | Kolom `skor` berisi probabilitas model pada label terpilih (0–1), bukan jaminan prediksi benar | Sudah sesuai dengan "Keyakinan model" |
| 5.4.3 | Aplikasi mobile mengunggah lewat REST API, lalu mengambil ringkasan, sentimen, dan topik lewat GraphQL | Sama dengan keputusan Tahap 4 |
| Iterasi 4 | Aplikasi memuat konten dari server dan memakai nilai bawaan saat offline | Belum dikerjakan, bukan bagian tahap ini |

Karena itu ketidakcocokan nomor 10 dan 12 di rencana 011 sudah selesai di PRD. README yang menyebut arti skor dan filter topik sudah merujuk ke PRD 1.4.

Git mencatat file PRD 1.3 terhapus dan file 1.4 belum dilacak. File 1.4 juga dimiliki `root`. Untuk menyamakan pemiliknya:

```bash
sudo chown ilhamfirmansyah:ilhamfirmansyah "docs/PRD_REVIEWINSIGHT (Sistem Analisis Ulasan Aplikasi Mobile Berbahasa Indonesia Berbasis Sentimen dan Topik Keluhan) 1-4 - Ilham Firmansyah.pdf"
```

## Ketidakcocokan yang tersisa

### PRD dengan desain

| Hal | PRD | Desain | Yang dibuat |
|---|---|---|---|
| Nama kelompok | Topik (7.4) | Desain 13 menulis "Kategori" | "Topik" |
| Tombol filter | Filter sentimen dan topik (7.5) | Desain 12 punya ikon filter tanpa penjelasan | Tidak dibuat. Sentimen lewat chip, topik lewat Detail Topik |
| Warna chip | Tidak diatur | Chip Positif yang tidak dipilih hijau muda | Semua chip yang tidak dipilih abu-abu, yang dipilih ungu |
| Skor | Ada (8) | Tidak ada di desain 13 | Baris Keyakinan model |
| Catatan AI | Wajib (9) | Tidak ada di desain 12 dan 13 | "Hasil prediksi AI dapat keliru." di bawah daftar dan di Detail Ulasan |
| Jumlah ulasan | Tidak diatur | Tidak ada | "1.250 ulasan" atau "325 ulasan ditemukan" di atas daftar |
| Ulasan Topik | Filter topik (7.5) | Tidak ada halamannya | Halaman sendiri, mengikuti gaya halaman lain |
| Keadaan selain ada data | Pemuatan bertahap (7.5) | Tidak digambar | Mengikuti gaya Tahap 3 dan 4 |

### Di dalam PRD

| Bagian | Masalah | Yang dipakai sementara |
|---|---|---|
| 5.5.1 | `/api/v1/reviews` belum punya parameter dan bentuk jawaban | Usulan di rencana 011: `analysis_id`, `q`, `sentiment`, `topic_id`, `page`, dijawab `data`, `total`, `has_more`. Ditulis juga di [README model analisis](../../mobile/lib/fitur/analisis/model/README.md) |
| 7.5 | Letak ulasan tanpa tanggal dan penentu urutan kedua tidak diatur | Ulasan tanpa tanggal di akhir, lalu nomor terkecil. Sebaiknya ditambahkan ke PRD agar backend mengikutinya |
| 7.5 | Ukuran halaman tidak diatur | 20. Aplikasi hanya membaca `adaLagi`, jadi ukurannya bisa diubah di server |

### Kode hasil Tahap 4

| Hal | Perubahan |
|---|---|
| `ArgumenDetailTopik` | Membawa data `Analisis`, bukan hanya namanya. `DaftarTopik` juga menerima `analisis` |
| Contoh ulasan di Detail Topik | Tidak lagi ditulis terpisah di `detailTopikContoh`. Sekarang lima ulasan pertama topik itu dari daftar ulasan, jadi selalu cocok |
| `kartu_ulasan.dart` | Pindah dari `analisis/tampilan/` ke `ulasan/tampilan/`. Lima bintang diganti "★ N" |
| Kolom cari | `_KolomCari` di Daftar Analisis pindah ke `inti/kolom_cari.dart`, dengan tambahan `saatSelesai` untuk tombol cari di keyboard |

## Perubahan lain dari rencana

| Hal | Rencana 011 | Hasil |
|---|---|---|
| Nama baris skor | "Keyakinan AI" | "Keyakinan model", sesuai penegasan Anda |
| Bahan kalimat topik | Contoh ulasan di `data_contoh.dart` | `topikContoh` di `data_contoh.dart`: kata kunci dan lima kalimat keluhan per topik. Ulasan negatif disusun dari kalimat itu |
| Analisis tanpa rating | Flip | Flip tanpa rating sama sekali, Shopee setiap ulasan ke-7, Traveloka setiap ulasan ke-9 (`tanpaRatingContoh`) |
| Syarat halaman berikutnya | Ditulis lima syarat | Empat. Syarat "halaman pertama belum datang" ternyata sudah tercakup oleh `adaLagi`, diketahui dari uji merusak kode di bawah |

## File yang dibuat/diubah

Di dalam `mobile/lib/`:

| Lokasi | Baru | Diubah | Dihapus |
|---|---|---|---|
| `fitur/ulasan/` (folder baru) | `presenter/presenter_daftar_ulasan.dart`, `tampilan/kontrak_ulasan.dart`, `tampilan/daftar_ulasan.dart`, `tampilan/kartu_ulasan.dart`, `tampilan/pilihan_sentimen.dart`, `tampilan/halaman_ulasan_topik.dart`, `tampilan/halaman_detail_ulasan.dart` | | |
| `fitur/analisis/model/` | `hasil_ulasan.dart`, `ulasan_contoh.dart` | `ulasan.dart`, `layanan_analisis.dart`, `layanan_analisis_contoh.dart`, `data_contoh.dart` | |
| `fitur/analisis/tampilan/` | | `halaman_detail_analisis.dart`, `halaman_daftar_analisis.dart` | `kartu_ulasan.dart` (pindah) |
| `fitur/topik/tampilan/` | | `halaman_detail_topik.dart`, `daftar_topik.dart`, `halaman_topik.dart` | |
| `inti/` | `kolom_cari.dart` | | |
| `aplikasi/` | | `rute.dart`, `aplikasi.dart` | |

Di `mobile/test/` ada 2 file baru, `presenter_ulasan_test.dart` dan `alur_ulasan_test.dart`. File `bantuan_uji.dart` mendapat `PermintaanUlasan` dan pengaturan ulasan di `LayananAnalisisPalsu`. File `layanan_analisis_contoh_test.dart` mendapat kelompok "daftar ulasan". Dari `alur_detail_test.dart`, pemeriksaan bahwa tab Ulasan masih penanda dihapus.

README baru dibuat untuk `fitur/ulasan/`, `fitur/ulasan/presenter/`, dan `fitur/ulasan/tampilan/`. README yang isinya berubah ikut diperbarui: root, `mobile/`, `lib/`, `aplikasi/`, `inti/`, `fitur/`, `fitur/analisis/` beserta ketiga subfoldernya, `fitur/topik/` dan `fitur/topik/tampilan/`, serta `test/`. Di `mobile/README.md`, jumlah analisis akun demo yang sudah usang ("Enam") ikut diperbaiki menjadi tujuh.

Untuk belajar, bagian yang paling banyak menjelaskan konsep baru:

- [README fitur ulasan](../../mobile/lib/fitur/ulasan/README.md): pemuatan bertahap, urutan dengan penentu kedua, dan arti keyakinan model.
- [README presenter ulasan](../../mobile/lib/fitur/ulasan/presenter/README.md): satu permintaan dalam satu waktu, debounce, dan jawaban lama yang dibuang.
- [README tampilan ulasan](../../mobile/lib/fitur/ulasan/tampilan/README.md): `extentAfter`, pemeriksaan setelah layar ditata, dan `AutomaticKeepAliveClientMixin`.
- [README model analisis](../../mobile/lib/fitur/analisis/model/README.md), bagian "Ulasan contoh dibuat oleh kode": benih pengacak dan susunan kalimat seperti odometer.
- [README test](../../mobile/test/README.md), bagian layanan tiruan dan waktu tiruan.

## Cara menjalankan

```bash
cd mobile
flutter pub get
flutter run
```

Masuk dengan `demo@contoh.com` dan kata sandi `demo12345`.

| Yang dicoba | Caranya |
|---|---|
| Daftar ulasan | Beranda, kartu Ulasan Gojek, tab Ulasan. Tertulis "1.250 ulasan" |
| Pemuatan bertahap | Gulir ke bawah. Putaran kecil muncul sebentar, lalu 20 ulasan berikutnya |
| Sampai habis | Ulasan Flip, tab Ulasan, gulir sampai "Semua ulasan sudah ditampilkan." (120 ulasan, 6 halaman) |
| Chip dan kata kunci | Chip Negatif ("325 ulasan ditemukan"), lalu ketik `otp` |
| Tidak cocok | Ketik `zzz` |
| Tab diingat | Ketik kata, pindah ke tab Ringkasan, lalu kembali ke tab Ulasan |
| Detail Ulasan | Tekan kartu ulasan negatif Gojek. Ada baris Topik dan Keyakinan model |
| Tanpa tanggal dan rating | Kartu Ulasan Flip tidak punya bintang dan tanggal |
| Ulasan Topik | Tab Topik, Masalah Login, lalu "Lihat semua ulasan topik ini" (117 ulasan) |
| Dari menu Topik | Menu Topik di menu bawah, tekan topik, lalu tombol yang sama |

## Hasil pengujian

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | Tidak ada masalah |
| `flutter test -j 1` | 290 pengujian lulus, termasuk pengujian dari tahap sebelumnya |
| `flutter build apk --debug` | Berhasil |
| Tiga file pengujian yang berubah di Tahap 5 | 81 lulus: 34 di `layanan_analisis_contoh_test.dart` (19 di antaranya kelompok baru "daftar ulasan"), 27 di `presenter_ulasan_test.dart`, dan 20 di `alur_ulasan_test.dart` |
| Perbandingan gambar dengan desain 12 dan 13 | Mirip setelah ukuran label sentimen, teks ulasan, tanggal, dan bintang disesuaikan. Perbedaan yang tersisa disengaja, lihat tabel ketidakcocokan |
| Layar 320 x 568, 360 x 800 dengan huruf 2x, 800 x 360, dan keyboard terbuka | Tab Ulasan, Ulasan Topik, dan Detail Ulasan dapat dipakai. Diuji di `alur_ulasan_test.dart` dan dilihat dari tangkapan layar |
| Audit README dan komentar | Semua folder punya README, semua tautan README berfungsi, semua class dan fungsi baru punya komentar `///`, dan tidak ada judul berbentuk pertanyaan |

Pengujian ditulis lebih dulu dan dipastikan gagal, baru kemudian kodenya dibuat.

Pengujian juga diperiksa dengan merusak salinan kode secara sengaja di 29 tempat. Contohnya: penentu kedua urutan dihapus, ulasan tanpa tanggal ditaruh di depan, kata kunci membedakan huruf besar, topik analisis lain diterima, halaman berikutnya dimuat dua kali, halaman yang gagal dicoba ulang otomatis, jawaban lama tidak dibuang, jeda cari dihapus, pemeriksaan setelah layar ditata dihapus, dan baris Topik selalu tampil. Pada percobaan pertama, 25 tertangkap dan 4 lolos:

| Kerusakan yang lolos | Penyebab | Perbaikan |
|---|---|---|
| `adaLagi` meleset satu (`<=` menggantikan `<`) | Halaman terakhir yang diuji tidak penuh. Bedanya baru terlihat jika jumlah ulasan tepat kelipatan 20 | Tes baru: 600 ulasan negatif Shopee, halaman 30 berisi 20 ulasan dan `adaLagi` bernilai `false` |
| Halaman 0 diterima | `skip(-20)` melempar `RangeError`, yang juga termasuk `ArgumentError`. Tesnya lulus karena kebetulan | Tes sekarang memeriksa bahwa kesalahannya menyebut parameter `halaman` |
| Tab Ulasan tidak disimpan saat berpindah tab | Kolom cari masih fokus setelah mengetik, dan `TextField` yang fokus menahan halamannya sendiri | Tes sekarang menekan tombol cari di keyboard dulu, dan memeriksa bahwa ulasan tidak diminta ulang |
| Syarat "halaman pertama belum datang" dihapus | Syarat itu berlebih, karena `muat()` selalu mengosongkan `adaLagi` lebih dulu | Syaratnya dihapus dari kode, diganti komentar |

Setelah perbaikan, ketiga kerusakan pertama diuji ulang di salinan baru dan semuanya tertangkap. Salinan kode untuk percobaan ini sudah dihapus.

## Kendala

- Belum dicoba di HP atau emulator.
- Semua ulasan masih contoh dan karangan, disusun dari potongan kalimat. Skor juga acak, bukan keluaran model.
- Halaman unggah dan Status Proses masih penanda.
- Perlindungan data milik pengguna lain baru ditiru di layanan contoh. Backend tetap wajib memeriksa pemilik analisis dan topik pada setiap permintaan ulasan.
- Tiga masalah teknis muncul saat membuat pemuatan bertahap, dan semuanya sudah diatasi:
  - `ScrollMetricsNotification` membawa ukuran daftar lama, sehingga halaman 2 diminta tepat setelah halaman 1 datang. Kabar itu juga tidak dikirim jika daftar tidak bisa digulir. Diganti pemeriksaan setelah layar ditata.
  - Putaran di bagian bawah ikut disusun walaupun tidak terlihat dan terus berputar. Sekarang putaran hanya tampil saat benar-benar memuat.
  - Di pengujian, chip yang digulir agar terlihat bisa tertutup deretan tab yang menempel. Pengujian menggulirnya ke tengah layar.

## Langkah berikutnya

1. Mencoba Tahap 5 di HP, terutama rasa gulir dan jeda 0,4 detik saat mengetik.
2. Memutuskan apakah tab Ulasan perlu pilihan topik sendiri. Sekarang saringan topik hanya lewat Detail Topik, sesuai desain 12 yang tidak punya pilihan topik.
3. Menambahkan ke PRD: parameter `/api/v1/reviews`, ukuran halaman, letak ulasan tanpa tanggal, dan penentu urutan kedua.
4. Tahap berikutnya sesuai urutan PRD, misalnya unggah file dan Status Proses.
