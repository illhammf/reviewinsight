# Fitur Ulasan

Fitur ini menampilkan ulasan satu per satu, lengkap dengan hasil prediksi AI untuk setiap ulasan. Ada tiga tempat ulasan muncul:

| Tempat | Isinya | Desain |
|---|---|---|
| Tab Ulasan di Detail Analisis | Semua ulasan satu analisis, bisa dicari dan disaring per sentimen dan per topik | 12, ditambah tombol filter topik |
| Halaman Ulasan Topik | Semua ulasan satu topik keluhan, dibuka dari tombol "Lihat semua ulasan topik ini" di Detail Topik | Tidak ada di desain |
| Halaman Detail Ulasan | Satu ulasan utuh, tanggal, topik, aplikasi, dan keyakinan model | 13 |

Tab Ulasan dan Ulasan Topik memakai widget yang sama, `DaftarUlasan`. Bedanya hanya `idTopik`: jika diisi, yang diambil hanya ulasan topik itu.

## Pembagian kode

- [`presenter/`](presenter/README.md) memutuskan halaman mana yang diminta, kapan kata kunci dikirim, dan apa yang ditampilkan di bagian bawah daftar.
- [`tampilan/`](tampilan/README.md) menggambar kartu ulasan, chip sentimen, daftar, dan kedua halaman.

Folder `model/` tidak ada. Ulasan adalah bagian dari hasil analisis, jadi bentuk datanya (`Ulasan`, `HasilUlasan`) dan cara mengambilnya (`ambilUlasan()`) ada di [model analisis](../analisis/model/README.md).

## Pemuatan bertahap

Satu analisis bisa berisi ribuan ulasan. Gojek saja punya 1.250. Mengambil semuanya sekaligus membuat pengguna menunggu lama dan memboroskan kuota, padahal biasanya hanya beberapa yang dibaca. Karena itu ulasan diambil **per halaman**, masing-masing 20 ulasan (PRD 7.5).

```text
Halaman 1  ulasan 1-20      diminta saat tab dibuka
Halaman 2  ulasan 21-40     diminta saat daftar digulir mendekati bawah
Halaman 3  ulasan 41-60     ...
...
Halaman 63 ulasan 1.241-1.250, adaLagi = false
```

Setiap jawaban berbentuk `HasilUlasan`, yang berisi tiga hal:

- `daftar`: paling banyak 20 ulasan di halaman itu.
- `total`: jumlah **semua** ulasan yang cocok, bukan hanya halaman ini. Angka ini yang ditulis di atas daftar, misalnya "1.250 ulasan".
- `adaLagi`: apakah masih ada halaman sesudahnya. Jika `false`, bagian bawah menulis "Semua ulasan sudah ditampilkan."

Tidak ada tombol "Muat lagi". Halaman berikutnya diminta sendiri saat sisa daftar di bawah layar tinggal kurang dari 300 piksel, sehingga ulasan baru biasanya sudah datang sebelum pengguna sampai di ujung.

## Urutan ulasan

Ulasan diurutkan dari **tanggal terbaru** (PRD 7.5). PRD tidak mengatur ulasan tanpa tanggal, jadi ulasan itu diletakkan di akhir. Jika dua ulasan bertanggal sama, atau sama-sama tidak bertanggal, yang **nomornya (id) lebih kecil** didahulukan.

Penentu kedua ini penting untuk pemuatan bertahap. Bayangkan 30 ulasan bertanggal 1 Juni, tanpa aturan tambahan:

```text
Permintaan halaman 1: server mengurutkan 30 ulasan itu dengan satu cara,
                      lalu memberi 20 pertama, termasuk ulasan A.
Permintaan halaman 2: server mengurutkan lagi, kali ini sedikit berbeda,
                      lalu memberi ulasan ke-21 sampai 30.
                      Ulasan A ternyata berada di posisi 25, jadi muncul dua kali.
                      Ulasan B yang tadinya di posisi 25 pindah ke posisi 5,
                      jadi tidak pernah tampil.
```

Database tidak menjamin urutan yang sama untuk nilai yang sama. Dengan id sebagai penentu kedua, setiap ulasan punya tempat yang pasti, sehingga tidak ada ulasan ganda atau terlewat antarhalaman. Aturan ini juga berlaku untuk ulasan tanpa tanggal, yang semuanya punya "tanggal" sama, yaitu kosong.

Kata kunci dan sentimen hanya **menyaring**, tidak mengubah urutan. Ulasan yang cocok tetap muncul dengan urutan yang sama seperti di daftar lengkap.

## Filter topik

Di tab Ulasan, di samping kolom cari ada tombol **filter topik** (ikon garis bertingkat). Tombol ini membuka lembar dari bawah berisi "Semua topik" dan setiap topik keluhan beserta jumlah ulasannya. Topik yang dipilih tampil sebagai chip "Topik: Masalah Login" yang bisa dihapus dengan tanda silang.

```text
┌──────────────────────────────┬────┐
│ 🔍 Cari ulasan...            │ ☰  │   ← tombol filter topik
└──────────────────────────────┴────┘
[Semua] [Positif] [Netral] [Negatif]
[Topik: Masalah Login ✕]
117 ditemukan
```

Topik keluhan hanya dibentuk dari ulasan negatif (PRD 7.4). Karena itu filter topik dan chip sentimen saling menyesuaikan:

| Tindakan | Akibatnya |
|---|---|
| Memilih topik | Chip sentimen pindah ke **Negatif** |
| Memilih Positif atau Netral | Topik dihapus, karena tidak ada ulasan positif atau netral di topik mana pun |
| Memilih Semua | Topik tetap. Hasilnya sama dengan Negatif, karena semua ulasan topik memang negatif |
| Menghapus chip topik | Kembali ke semua topik. Sentimen tidak berubah |

Tanpa aturan ini, pengguna bisa memilih Positif dan Masalah Login sekaligus, lalu mendapat daftar kosong tanpa tahu sebabnya.

Tombol filter hanya tampil jika topik dibentuk dan sudah selesai dimuat. Analisis yang negatifnya kurang dari 20, seperti Ulasan Flip, tidak punya tombol ini. Halaman Ulasan Topik juga tidak, karena topiknya sudah pasti.

## Belum ada ulasan dan tidak cocok

Daftar kosong punya dua arti, dan keduanya dibedakan:

| Keadaan | Penyebab | Yang terlihat |
|---|---|---|
| Belum ada ulasan | Tanpa kata kunci dan tanpa sentimen, daftarnya tetap kosong | "Belum ada ulasan" |
| Tidak cocok | Kata kunci atau sentimen yang dipilih tidak menemukan apa pun | "Tidak ada ulasan yang cocok" dan saran mengganti kata |

Yang kedua bisa diatasi pengguna sendiri, jadi kolom cari dan chip tetap tampil.

## Keyakinan model

Detail Ulasan menampilkan baris **Keyakinan model**, misalnya 92%. Angka ini berasal dari kolom `skor`, yaitu **probabilitas** yang diberikan model AI untuk label yang dipilihnya (PRD 8). Contohnya model membaca sebuah ulasan, lalu menghitung peluang setiap sentimen:

```text
positif 92%   ← dipilih, jadi labelnya Positif dan keyakinannya 92%
netral   6%
negatif  2%
```

Angka 92% **bukan** jaminan bahwa labelnya benar, dan bukan berarti 92 dari 100 ulasan seperti ini pasti benar. Model bisa sangat yakin tetapi keliru, misalnya pada ulasan bernada sindiran seperti "Mantap, aplikasinya error terus". Karena itu catatan di bawahnya menulis "Keyakinan model adalah peluang yang diberikan model untuk label ini, bukan jaminan labelnya benar."

Jika model tidak mengirim angkanya, baris ini tidak ditampilkan sama sekali, bukan ditulis 0%.

## Ulasan tanpa nama penulis

Kartu dan Detail Ulasan tidak menampilkan nama atau akun penulis ulasan (PRD 10). Yang ditampilkan hanya isi ulasan, sentimen, rating, tanggal, dan topik.

## Data contoh

Ulasan contoh dibuat oleh kode di [`ulasan_contoh.dart`](../analisis/model/README.md), bukan ditulis satu per satu. Jumlahnya selalu sama dengan angka di tab lain: Gojek punya 1.250 ulasan, 325 di antaranya negatif, dan 117 masuk topik Masalah Login. Cara mencobanya:

| Yang ingin dicoba | Caranya |
|---|---|
| Pemuatan bertahap sampai habis | Buka tab Ulasan di Ulasan Flip (120 ulasan, enam halaman) |
| Ulasan tanpa rating | Semua ulasan Flip tidak punya bintang, seperti file yang hanya berisi kolom ulasan. Shopee dan Traveloka sebagian |
| Ulasan tanpa tanggal | Ulasan Shopee tidak bertanggal, Traveloka sebagian |
| Ulasan Topik | Detail Topik Masalah Login, lalu "Lihat semua ulasan topik ini" |
| Tidak cocok | Ketik kata yang tidak ada, misalnya "zzz" |
