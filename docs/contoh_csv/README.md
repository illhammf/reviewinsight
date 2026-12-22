# Contoh File CSV dan Aturan Membacanya

Folder ini punya dua kegunaan:

1. **File contoh** untuk mencoba halaman Unggah Dataset di aplikasi mobile. Setiap file sengaja dibuat benar atau salah dengan cara tertentu, dan hasil yang seharusnya muncul ditulis di tabel bawah.
2. **Acuan aturan** untuk backend. Aplikasi mobile sudah membaca CSV dengan aturan di bawah. Backend harus memakai aturan yang sama, agar file yang lolos di aplikasi tidak ditolak di server dengan alasan lain, dan sebaliknya. File yang sama nanti dipakai juga untuk menguji backend.

Pengujian `mobile/test/contoh_csv_test.dart` membaca setiap file di sini dan memastikan hasilnya sama dengan tabel. Jika file ditambah atau diubah, perbarui tabel dan pengujian itu. Pengujian akan gagal jika ada file contoh yang belum diuji.

## Daftar file

| File | Isinya | Hasil yang seharusnya |
|---|---|---|
| `benar_lengkap.csv` | 120 ulasan dengan rating dan tanggal 1 sampai 21 November 2026. Ada kolom tambahan `nama_pengguna` di depan | Diterima, 120 ulasan. Selesai dengan 40 positif, 20 netral, 60 negatif. Topik: Masalah Login 30, Performa Aplikasi 15, Pembayaran 8, Tampilan 5. Tren per hari, 21 titik. Kolom `nama_pengguna` diabaikan |
| `benar_hanya_ulasan.csv` | 40 ulasan, hanya kolom `ulasan` | Selesai dengan 20 positif, 10 netral, 10 negatif. Tanpa bintang, tanpa tren. Topik tidak dibentuk karena ulasan negatif kurang dari 20 |
| `benar_kosong_dan_duplikat.csv` | 15 baris data, 3 di antaranya kosong dan 5 duplikat | "7 ulasan diterima." dan "3 baris kosong dan 5 ulasan duplikat dilewati." "Bagus sekali" tetap tiga kali, karena rating atau tanggalnya berbeda |
| `benar_rating_tanggal_tidak_sesuai.csv` | 9 ulasan. Rating berisi `lima`, `4.5`, dan `0`. Tanggal berisi `01/11/2026`, `2026-02-30`, dan `kemarin` | Diterima, 9 ulasan. "3 rating tidak sesuai dianggap kosong." dan "3 tanggal tidak sesuai dianggap kosong." |
| `benar_tanda_kutip.csv` | Ulasan berisi koma, tanda kutip, dan baris baru di dalam tanda kutip | 5 ulasan, semuanya terbaca utuh |
| `benar_titik_koma.csv` | Dipisah titik koma, diawali BOM, judul berhuruf besar, akhir baris `\r\n`. Seperti simpanan Excel berbahasa Indonesia | Diterima, 4 ulasan |
| `gagal_hanya_emoji.csv` | 8 ulasan yang hanya berisi emoji atau tanda baca | Lolos pemeriksaan, lalu status **Gagal**: "Tidak ada teks yang dapat dianalisis setelah ulasan dibersihkan." |
| `salah_tanpa_kolom_ulasan.csv` | Judul kolomnya `komentar,rating` | "Kolom ulasan tidak ditemukan." |
| `salah_bukan_utf8.csv` | Disimpan dengan pengodean Windows-1252, berisi huruf é dan tanda kutip miring | "File bukan UTF-8." |
| `salah_lebih_5000_baris.csv` | 5.001 baris data, sekitar 200 KB | "File berisi 5.001 baris. Batasnya 5.000 baris." |
| `salah_hanya_judul.csv` | Hanya baris judul | "File tidak berisi baris ulasan." |
| `salah_semua_kosong.csv` | Tiga baris yang kolom ulasannya kosong | Lolos pemeriksaan aplikasi, lalu ditolak backend: "Tidak ada ulasan yang dapat dianalisis." |
| `salah_kutip_tidak_ditutup.csv` | Tanda kutip di baris 4 tidak ditutup | "Tanda kutip di baris 4 tidak ditutup." |
| `salah_bukan_csv.txt` | Isinya CSV, tetapi akhirannya `.txt` | "Pilih file berakhiran .csv." |
| `salah_lebih_5mb.csv` | 4.800 ulasan panjang, sekitar 5,4 MB. **Tidak ada di Git**, buat dengan skrip di bawah | "Ukuran file 5,4 MB. Batasnya 5 MB." |

Hasil sentimen dan topik di tabel adalah hasil **layanan contoh** di aplikasi, yang menebak dari daftar kata kecil. Model AI sungguhan akan memberi angka yang berbeda. Yang harus sama di backend adalah jumlah ulasan diterima, baris kosong, duplikat, rating dan tanggal tidak sesuai, serta semua pesan penolakan.

Semua ulasan di file contoh adalah karangan, bukan ulasan sungguhan. Kolom `nama_pengguna` juga hanya berisi `pengguna_001` dan seterusnya.

### File di atas 5 MB

File sebesar itu tidak disimpan di Git, karena setiap file yang pernah masuk Git tersimpan di riwayatnya selamanya, walaupun nanti dihapus. Sebagai gantinya, buat sendiri dengan:

```bash
python3 docs/contoh_csv/buat_berkas_besar.py
```

Skrip itu menulis `salah_lebih_5mb.csv` di folder ini. File `.gitignore` di folder ini membuat Git mengabaikannya. Jumlah barisnya sengaja di bawah 5.000, agar yang ditolak memang ukurannya.

Pengujian aplikasi untuk batas 5 MB tidak memakai file ini. Pengujian di `mobile/test/pemeriksa_berkas_test.dart` membuat data tepat 5.242.880 byte dan 5.242.881 byte di memori, sehingga tetap berjalan di komputer yang belum menjalankan skrip.

## Memindahkan file ke HP

Pemilih file Android hanya bisa memilih file yang ada di HP atau di penyimpanan awan yang terpasang. Pilih salah satu cara:

| Cara | Langkah |
|---|---|
| Kabel USB dan `adb` | Hubungkan HP dengan mode debugging USB menyala, lalu jalankan `adb push docs/contoh_csv/benar_lengkap.csv /sdcard/Download/`. File muncul di folder Download |
| Emulator Android | Seret file dari pengelola file komputer ke jendela emulator. File masuk ke folder Download |
| Google Drive | Unggah file ke Drive dari komputer. Di pemilih file HP, buka menu kiri lalu pilih Drive |
| Kabel USB tanpa `adb` | Pilih mode **Transfer file** di HP, lalu salin file ke folder Download lewat pengelola file komputer |

Untuk mencoba semuanya sekaligus dengan `adb`:

```bash
adb push docs/contoh_csv/. /sdcard/Download/contoh_csv/
```

## Aturan membaca CSV

Aturan ini dipakai di `mobile/lib/fitur/unggah/model/pembaca_csv.dart`. Backend harus mengikutinya.

### Pengodean dan BOM

File harus UTF-8. Jika ada urutan byte yang tidak sah dalam UTF-8, file ditolak. Excel yang menyimpan dengan pilihan "CSV UTF-8" menambahkan tiga byte `EF BB BF` di awal file, yang disebut **BOM** (*byte order mark*). BOM dibuang sebelum file dibaca. Tanpa itu, judul kolom pertama terbaca sebagai `﻿ulasan` dan dianggap bukan `ulasan`.

### Pemisah kolom

Pemisah ditentukan dari **baris judul** saja:

- Jika baris judul berisi titik koma dan **tidak** berisi koma (di luar tanda kutip), pemisahnya titik koma.
- Selain itu, pemisahnya koma.

Alasannya, Excel dengan pengaturan wilayah Indonesia memakai koma sebagai tanda desimal, sehingga menyimpan CSV dengan titik koma. Contoh:

```text
ulasan,rating,tanggal       → pemisah koma
Ulasan;Rating;Tanggal       → pemisah titik koma
ulasan                      → pemisah koma (tidak ada keduanya)
```

### Baris dan sel

- `\r\n`, `\n`, dan `\r` mengakhiri baris, kecuali di dalam tanda kutip.
- Baris baru di akhir file tidak menambah baris kosong.
- Baris kosong di tengah file tetap dihitung sebagai satu baris data, lalu dilewati sebagai baris kosong.
- Sel yang **diawali** tanda kutip boleh berisi pemisah dan baris baru. Di dalamnya, dua tanda kutip `""` berarti satu tanda kutip.
- Tanda kutip di tengah sel biasa, misalnya `Kata "bagus" saja`, dibaca apa adanya.
- Huruf sesudah tanda kutip penutup disambung ke sel yang sama. `"abc"def` menjadi `abcdef`.
- Jika tanda kutip pembuka tidak ditutup sampai akhir file, file ditolak dengan nomor baris tempat tanda kutip itu dibuka. Nomor ini adalah baris seperti yang terlihat di Notepad, dimulai dari 1 untuk baris judul.

Contoh sel berkutip dan hasil bacanya:

```text
"Bagus, cepat, dan murah"                 → Bagus, cepat, dan murah
"Kata CS-nya ""sabar ya kak"""            → Kata CS-nya "sabar ya kak"
"Baris pertama.                           → Baris pertama.
Baris kedua."                               Baris kedua.
```

### Judul kolom

- Baris pertama adalah judul kolom.
- Nama kolom dibandingkan tanpa membedakan huruf besar dan tanpa spasi di ujung. `Ulasan`, `ULASAN`, dan ` ulasan ` dianggap sama.
- Kolom yang dikenali hanya `ulasan` (wajib), `rating`, dan `tanggal`. Urutannya bebas.
- Kolom lain, termasuk nama penulis, diabaikan dan **tidak disimpan** (PRD 10).
- Jika ada dua kolom bernama sama, yang pertama dipakai.
- Baris yang selnya kurang dari jumlah kolom dianggap berisi kosong pada sel yang tidak ada. Sel lebih diabaikan.

## Urutan pemeriksaan

Pemeriksaan berhenti di kesalahan pertama. Urutannya disusun dari yang paling murah: akhiran dan ukuran bisa diketahui tanpa membaca isi file.

| Urutan | Syarat | Pesan jika gagal | Diperiksa di |
|---|---|---|---|
| 1 | Nama file berakhiran `.csv`, huruf besar atau kecil | Pilih file berakhiran .csv. | Aplikasi dan backend |
| 2 | Ukuran paling besar 5.242.880 byte (5 × 1.024 × 1.024) | Ukuran file 5,4 MB. Batasnya 5 MB. | Aplikasi dan backend |
| 3 | UTF-8 yang sah | File bukan UTF-8. | Aplikasi dan backend |
| 4 | Semua tanda kutip ditutup | Tanda kutip di baris 4 tidak ditutup. | Aplikasi dan backend |
| 5 | File tidak kosong | File kosong. | Aplikasi dan backend |
| 6 | Ada kolom `ulasan` | Kolom ulasan tidak ditemukan. | Aplikasi dan backend |
| 7 | Ada minimal 1 baris data | File tidak berisi baris ulasan. | Aplikasi dan backend |
| 8 | Paling banyak 5.000 baris data, dihitung **sebelum** baris kosong dan duplikat dibuang | File berisi 5.001 baris. Batasnya 5.000 baris. | Aplikasi dan backend |
| 9 | Setelah dibersihkan, masih ada minimal 1 ulasan | Tidak ada ulasan yang dapat dianalisis. | Backend |

Ukuran ditulis dengan pembulatan ke atas, satu angka di belakang koma, agar file 5.242.881 byte tertulis "5,1 MB" dan tidak "5,0 MB" yang membingungkan.

Nama analisis (wajib, paling banyak 100 karakter) dan nama aplikasi (wajib, paling banyak 50 karakter) diperiksa sesudah spasi di ujung dibuang. Panjangnya dihitung per huruf Unicode (*code point*), bukan per byte. Huruf é dihitung satu, walaupun dalam UTF-8 memakai dua byte.

## Pembersihan baris di backend

Setelah file lolos, setiap baris data diperiksa sesuai urutan di file:

1. **Baris kosong.** Jika teks ulasan kosong atau hanya spasi, baris dilewati dan dihitung sebagai baris kosong. Rating dan tanggalnya tidak dilihat lagi.
2. **Rating.** Spasi di ujung dibuang. Rating sah hanya satu angka bulat `1` sampai `5`. Yang kosong tetap kosong. Yang lain, misalnya `0`, `6`, `4.5`, `4,0`, atau `lima`, **dianggap kosong** dan dihitung sebagai rating tidak sesuai.
3. **Tanggal.** Spasi di ujung dibuang. Tanggal sah hanya berbentuk `YYYY-MM-DD` dan ada di kalender. `2026-02-30`, `01/11/2026`, dan `kemarin` dianggap kosong dan dihitung sebagai tanggal tidak sesuai.
4. **Duplikat.** Baris adalah duplikat jika **teks ulasan, rating, dan tanggal** bersihnya sama dengan baris yang sudah diterima. Teks dibandingkan tanpa membedakan huruf besar, dan spasi berlebih di tengah dianggap satu spasi. Baris pertama yang diterima, berikutnya dilewati.
5. Rating dan tanggal tidak sesuai **hanya dihitung pada baris yang diterima**, agar satu kesalahan yang muncul di baris duplikat tidak terhitung dua kali.

Contoh duplikat:

```text
Bagus sekali,5,2026-11-01       diterima
BAGUS SEKALI,5,2026-11-01       duplikat (huruf besar tidak dibedakan)
Bagus    sekali ,5,2026-11-01   duplikat (spasi berlebih)
Bagus sekali,4,2026-11-01       diterima, rating berbeda
Bagus sekali,5,2026-11-02       diterima, tanggal berbeda
```

Teks ulasan yang disimpan adalah teks asli tanpa spasi di ujung. Huruf besar dan spasi di tengah tidak diubah.

Ulasan yang hanya berisi emoji atau tanda baca **tidak** dianggap kosong pada tahap ini. Ulasan itu baru habis saat teksnya dibersihkan untuk model AI (PRD 9). Jika semua ulasan seperti itu, analisis berakhir **Gagal**, bukan ditolak saat unggah.

## Usulan jawaban API

PRD 5.5.1 belum menulis bentuk permintaan dan jawabannya. Usulan berikut sudah dipakai oleh aplikasi mobile:

```text
POST /api/v1/datasets          multipart/form-data: nama, nama_aplikasi, file

201 Created
{
  "analysis": { "id": 101, "status": "menunggu", ... },
  "jumlah_ulasan": 7,
  "baris_kosong": 3,
  "ulasan_duplikat": 5,
  "rating_tidak_sesuai": 0,
  "tanggal_tidak_sesuai": 0
}

422 Unprocessable Entity
{ "pesan": "Kolom ulasan tidak ditemukan.",
  "petunjuk": "Baris pertama harus berisi judul kolom, misalnya ulasan,rating,tanggal." }

GET /api/v1/analyses/{id}      status, pesan gagal, dan kelima angka di atas
```

Kelima angka itu disimpan di tabel `analisis`, sesuai PRD 1.6 bagian 8: `jumlah_ulasan`, `baris_kosong`, `ulasan_duplikat`, `rating_tidak_sesuai`, dan `tanggal_tidak_sesuai`. Aplikasi menampilkannya di Status Proses dan di tab Ringkasan, dengan kalimat seperti:

```text
7 ulasan diterima.
3 baris kosong dan 5 ulasan duplikat dilewati.
3 rating tidak sesuai dianggap kosong. Rating harus angka bulat 1 sampai 5.
3 tanggal tidak sesuai dianggap kosong. Tanggal harus berbentuk YYYY-MM-DD, misalnya 2025-06-20.
```

Kalimat dengan angka 0 tidak ditampilkan.
