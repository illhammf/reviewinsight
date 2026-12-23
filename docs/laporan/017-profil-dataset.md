# Laporan 017: Profil Dataset dan Berkas Contoh Unggahan

Tanggal: 23 Desember 2026

Status: **Selesai. Belum di-commit.** Tidak ada yang diunduh dari internet. Backend belum disentuh.

## Yang dikerjakan

1. `data/mentah/` dan `data/olahan/` ditambahkan ke `.gitignore` di root, bersama `__pycache__/`. Setelah itu dipastikan tidak ada berkas data yang ter-stage (`git diff --cached` kosong). `git check-ignore` menunjukkan kedua folder diabaikan, sedangkan `data/skrip/` tidak.
2. Membuat tiga skrip Python di `data/skrip/` yang hanya memakai modul bawaan, beserta 21 pengujian.
3. Membuat profil kesepuluh berkas di `data/mentah/`. Semua angka di laporan ini disalin dari keluaran skrip.
4. Mengubah PRDECT-ID dan Edelweiss ke format unggahan aplikasi (`ulasan,rating,tanggal`), lalu memeriksa hasilnya dengan kode pemeriksa CSV aplikasi.

## Cara membaca angka

Supaya angka tidak ditafsirkan berbeda, ini arti setiap istilah di tabel profil:

| Istilah | Artinya |
|---|---|
| Baris fisik | Jumlah baris seperti yang terlihat di editor teks |
| Baris data | Jumlah rekaman, tanpa baris judul. Bisa lebih kecil dari baris fisik jika ada sel yang berisi baris baru |
| Baris kosong | Teks ulasan kosong atau hanya spasi |
| Duplikat teks | Baris yang teksnya sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang. Huruf besar dan kecil dibedakan |
| Duplikat seluruh baris | Semua kolomnya sama dengan baris sebelumnya |
| Teks sama, label berbeda | Banyaknya teks yang muncul lebih dari sekali dengan label sentimen berbeda |
| Panjang teks | Karakter dihitung per huruf Unicode. Kata dihitung dari pemisahan dengan spasi |
| Persen | Dari jumlah baris data berkas itu |
| Nilai label | Ditulis persis seperti di berkas. `Negative` dan `negative` dihitung terpisah |

Berkas tanpa baris judul diberi nama kolom `kolom 1`, `kolom 2`, dan seterusnya. Kolom teks dan label setiap berkas ditentukan setelah isinya dilihat, dan dicatat di daftar `SUMBER` di `profil_dataset.py`.

## Ringkasan

| Berkas | Baris data | Label sentimen | Rating | Tanggal |
|---|---|---|---|---|
| Example Dataset For Review (Indo-English).csv | 300 | `Negative` 150, `Positive` 100, `Neutral` 50 | Tidak ada | Tidak ada |
| Multilabel ... Mobile Application Review.csv | 21.697 | `Negative` 7.715, `Neutral` 7.453, `Positive` 6.523, `negative` 6 | Tidak ada | Tidak ada |
| PRDECT-ID Dataset.csv | 5.400 | `Negative` 2.821, `Positive` 2.579 | `Customer Rating` 1 sampai 5 | Tidak ada |
| train_preprocess.tsv | 11.000 | `positive` 6.416, `negative` 3.436, `neutral` 1.148 | Tidak ada | Tidak ada |
| valid_preprocess.tsv | 1.260 | `positive` 735, `negative` 394, `neutral` 131 | Tidak ada | Tidak ada |
| test_preprocess.tsv | 500 | `positive` 208, `negative` 204, `neutral` 88 | Tidak ada | Tidak ada |
| test_preprocess_masked_label.tsv | 500 | `neutral` 500 | Tidak ada | Tidak ada |
| Edelweiss ... .xlsx, lembar RAW | 2.228 | Kolom `Sentiment Labeling` kosong semua | `stars` 1.0 sampai 5.0 | Tidak ada |
| Edelweiss ... .xlsx, lembar CLEAN | 1.422 | `positive` 1.083, `negative` 335, `Negative` 2, `Positive` 2 | `stars` 1.0 sampai 5.0 | Tidak ada |
| vocab.txt | 19.521 entri | Bukan ulasan | - | - |
| vocab_uncased.txt | 19.520 entri | Bukan ulasan | - | - |

Semua berkas teks adalah UTF-8 yang sah tanpa BOM. Rinciannya ada di bagian "Profil per berkas".

## Yang tidak cocok dengan PRD

| No | Hal | PRD | Yang ditemukan di berkas |
|---|---|---|---|
| 1 | **Kelas netral** | 7.3: label positif, netral, atau negatif | PRDECT-ID hanya punya `Negative` dan `Positive`. Edelweiss CLEAN hanya `positive` dan `negative`, dan lembar RAW tidak berlabel sama sekali. Yang punya tiga kelas: Example, Multilabel, dan ketiga berkas `*_preprocess.tsv` |
| 2 | **Jenis ulasan** | 1.2: ulasan aplikasi mobile | Kolom PRDECT-ID berisi kategori, nama, dan harga produk (`Category`, `Product Name`, `Price`). Edelweiss berisi `title` "Edelweiss Hospital" dan tautan Google Maps. Contoh acak berkas `*_preprocess.tsv` berisi ulasan tempat makan, judul berita, dan komentar politik. Hanya nama berkas Multilabel yang menyebut ulasan aplikasi mobile, dan contoh acak Example serta Multilabel memang membahas aplikasi dan game |
| 3 | **Tanggal** | 7.2: kolom tanggal boleh ada; 7.5: tren ditampilkan jika ada tanggal | Tidak satu pun berkas punya kolom tanggal. Analisis dari berkas ini tidak akan menampilkan tren |
| 4 | **Penulisan label** | Label berbahasa Indonesia: positif, netral, negatif | Label berbahasa Inggris dengan huruf besar yang tidak seragam: `negative` 6 baris di Multilabel, serta `Negative` 2 dan `Positive` 2 di Edelweiss CLEAN. Perlu dipetakan sebelum dipakai |
| 5 | **Batas unggahan** | 7.2: paling banyak 5.000 baris | PRDECT-ID 5.400 baris dan Multilabel 21.697 baris. PRDECT-ID dipecah menjadi dua berkas |
| 6 | **Lisensi** | 1.1, 5.2, 9, dan 12: dataset dipakai setelah sumber dan lisensinya diperiksa | Tidak ada berkas lisensi atau keterangan sumber di `data/mentah/`, dan isi berkas tidak menyebutkannya. Lisensi tidak ditebak di laporan ini |
| 7 | **Rating dan label** | 7.3: rating tidak dipakai untuk menentukan label prediksi | Di PRDECT-ID, tidak ada ulasan `Positive` dengan rating 1 atau 2, dan hanya 5 ulasan `Negative` dengan rating 5. Berkas tidak menjelaskan cara labelnya dibuat, jadi tidak bisa disimpulkan apakah label diturunkan dari rating. Ini perlu diketahui sebelum PRDECT-ID dipakai untuk melatih model yang tidak boleh bergantung pada rating |
| 8 | **Nama pengulas** | 10: nama penulis ulasan tidak disimpan | PRDECT-ID tidak punya kolom nama pengulas. Di Edelweiss, kolom `name` dan `reviewUrl` kosong di kedua lembar. Jadi tidak ada nama yang perlu dibuang, dan berkas hasil hanya berisi tiga kolom |

## Catatan lain dari angka

- **Tanda kutip di Multilabel.** Berkas ini dipisah tab, dan tanda kutip adalah bagian dari teks, misalnya teks yang diawali `"Mantap min" update ...` (contoh karangan dengan bentuk yang sama). Jika dibaca dengan aturan CSV biasa, dua baris tergabung dan tanda kutipnya hilang. Pembaca di `data/skrip/pembaca.py` sudah menangani ini.
- **Berkas berakhiran `.csv` yang dipisah tab.** Example dan Multilabel berakhiran `.csv`, tetapi pembatasnya tab. Aplikasi hanya mengenali koma dan titik koma, jadi kedua berkas ini tidak bisa diunggah langsung.
- **Example dan Multilabel tumpang tindih.** 268 dari 300 teks Example juga ada di Multilabel. Jika keduanya dipakai, Example tidak bisa menjadi data uji yang terpisah.
- **Data latih dan validasi tumpang tindih.** 14 teks ada di `train_preprocess.tsv` dan juga di `valid_preprocess.tsv`. `train_preprocess.tsv` juga punya 67 baris yang sama persis.
- **`test_preprocess_masked_label.tsv`** berisi 500 teks yang sama dengan `test_preprocess.tsv`, tetapi semua labelnya `neutral`. Labelnya tidak bisa dipakai.
- **Duplikat dengan label berbeda.** Multilabel punya 10 teks yang muncul dengan label sentimen berbeda.
- **Edelweiss RAW dan CLEAN.** RAW punya 2.228 baris, 783 di antaranya tanpa teks. CLEAN punya 1.422 baris berlabel. Hanya 883 teks yang sama persis di kedua lembar, dari 1.395 teks unik di RAW dan 1.374 di CLEAN, jadi teks di CLEAN sudah diubah. Di CLEAN, baris Excel 839 punya isi `thx` di luar kolom yang berjudul.
- **`vocab.txt` dan `vocab_uncased.txt`** adalah daftar kata, bukan ulasan. Keduanya berbeda satu entri.

## Berkas contoh unggahan

Kedua dataset diubah oleh `data/skrip/konversi_unggahan.py`. Aturannya dijelaskan di [`data/README.md`](../../data/README.md). Untuk Edelweiss dipakai lembar **RAW**, karena berisi semua ulasan sebelum diolah. Label tidak ikut ditulis, karena berkas unggahan memang tidak punya kolom label.

Setiap berkas hasil diperiksa dengan kode aplikasi sendiri, yaitu `periksaBerkas()` dan `bersihkanBaris()`, lewat pengujian sementara yang dihapus lagi setelah dijalankan:

| Berkas | Baris data | Ukuran | Pemeriksaan aplikasi | Ulasan diterima | Duplikat dilewati |
|---|---|---|---|---|---|
| `data/olahan/prdect_id_1.csv` | 5.000 | 535.983 byte | Lolos | 4.902 | 98 |
| `data/olahan/prdect_id_2.csv` | 400 | 51.723 byte | Lolos | 399 | 1 |
| `data/olahan/edelweiss.csv` | 1.445 | 294.456 byte | Lolos | 1.385 | 60 |

Tidak ada baris kosong, rating tidak sesuai, atau tanggal tidak sesuai di ketiga berkas.

Jumlah duplikat di sini berbeda dari profil, karena aplikasi membandingkan teks tanpa membedakan huruf besar dan spasi berlebih, dan ikut membandingkan rating. Duplikat yang terbelah di dua berkas PRDECT-ID tidak terdeteksi, karena setiap berkas diunggah sebagai analisis terpisah.

### Baris yang gagal dikonversi

| Sumber | Baris sumber | Ditulis | Gagal | Alasan |
|---|---|---|---|---|
| PRDECT-ID | 5.400 | 5.400 | 0 | - |
| Edelweiss, lembar RAW | 2.228 | 1.445 | 783 | Semuanya "teks ulasan kosong" |

Rating asli dari 783 baris Edelweiss yang gagal: `1.0` 20, `2.0` 4, `3.0` 4, `4.0` 13, `5.0` 742. Jadi baris-baris ini adalah penilaian bintang tanpa ulasan tertulis. Nomor barisnya dimulai dari baris Excel 3, 6, 7, 8, 10, 11, 12, dan seterusnya. Daftar lengkapnya ada di `data/olahan/gagal_konversi.csv`.

Tidak ada rating yang dikosongkan di kedua dataset. Rating Edelweiss `5.0` ditulis menjadi `5`.

## Profil per berkas

### Example Dataset For Review (Indo-English).csv

| Hal | Hasil |
|---|---|
| Ukuran berkas | 83.164 byte |
| Format | Teks berpembatas |
| Pembatas | tab; tanda kutip dibaca sebagai pembungkus sel (CSV biasa) |
| Pengodean | UTF-8 sah, tanpa BOM |
| Akhir baris | LF 301 |
| Baris fisik | 301 |
| Baris judul | ada |
| Baris data | 300 |
| Jumlah kolom | 5: (kosong), `Original Data (Indonesian)`, `Translated Data Into English`, `Sentiment`, `Emotion` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Baris yang selnya lebih sedikit dari jumlah kolom judul | 0 |
| Kolom teks | `Original Data (Indonesian)` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 0 |
| Duplikat seluruh baris (semua kolom sama) | 0 |
| Teks sama dengan label `Sentiment` berbeda | 0 teks |
| Panjang teks, karakter (min / median / maks) | 3 / 85,5 / 499 |
| Panjang teks, kata (min / median / maks) | 1 / 13 / 86 |

Kolom yang terisi:

| Kolom | Terisi | Kosong |
|---|---|---|
| (kosong) | 300 | 0 |
| `Original Data (Indonesian)` | 300 | 0 |
| `Translated Data Into English` | 300 | 0 |
| `Sentiment` | 300 | 0 |
| `Emotion` | 300 | 0 |

Sebaran label `Sentiment`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `Negative` | 150 | 50,0% |
| `Positive` | 100 | 33,3% |
| `Neutral` | 50 | 16,7% |

Sebaran label `Emotion`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `Anger` | 50 | 16,7% |
| `Fear` | 50 | 16,7% |
| `Happy` | 50 | 16,7% |
| `Love` | 50 | 16,7% |
| `Neutral` | 50 | 16,7% |
| `Sad` | 50 | 16,7% |


### Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv

| Hal | Hasil |
|---|---|
| Ukuran berkas | 2.377.115 byte |
| Format | Teks berpembatas |
| Pembatas | tab; tanda kutip dibaca sebagai bagian dari teks, bukan pembungkus sel |
| Pengodean | UTF-8 sah, tanpa BOM |
| Akhir baris | CRLF 21.698 |
| Baris fisik | 21.698 |
| Baris judul | ada |
| Baris data | 21.697 |
| Jumlah kolom | 3: `content`, `Sentiment`, `Emotion` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Baris yang selnya lebih sedikit dari jumlah kolom judul | 0 |
| Kolom teks | `content` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 97 |
| Duplikat seluruh baris (semua kolom sama) | 45 |
| Teks sama dengan label `Sentiment` berbeda | 10 teks |
| Panjang teks, karakter (min / median / maks) | 1 / 53 / 1.085 |
| Panjang teks, kata (min / median / maks) | 1 / 9 / 151 |

Kolom yang terisi:

| Kolom | Terisi | Kosong |
|---|---|---|
| `content` | 21.697 | 0 |
| `Sentiment` | 21.697 | 0 |
| `Emotion` | 21.697 | 0 |

Sebaran label `Sentiment`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `Negative` | 7.715 | 35,6% |
| `Neutral` | 7.453 | 34,4% |
| `Positive` | 6.523 | 30,1% |
| `negative` | 6 | 0,0% |

Sebaran label `Emotion`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `Neutral` | 7.453 | 34,4% |
| `Happy` | 6.330 | 29,2% |
| `Sad` | 3.753 | 17,3% |
| `Anger` | 2.697 | 12,4% |
| `Fear` | 1.271 | 5,9% |
| `Love` | 193 | 0,9% |


### PRDECT-ID Dataset.csv

| Hal | Hasil |
|---|---|
| Ukuran berkas | 1.262.177 byte |
| Format | Teks berpembatas |
| Pembatas | koma; tanda kutip dibaca sebagai pembungkus sel (CSV biasa) |
| Pengodean | UTF-8 sah, tanpa BOM |
| Akhir baris | CRLF 5.400 |
| Baris fisik | 5.401 |
| Baris judul | ada |
| Baris data | 5.400 |
| Jumlah kolom | 11: `Category`, `Product Name`, `Location`, `Price`, `Overall Rating`, `Number Sold`, `Total Review`, `Customer Rating`, `Customer Review`, `Sentiment`, `Emotion` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Baris yang selnya lebih sedikit dari jumlah kolom judul | 0 |
| Kolom teks | `Customer Review` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 95 |
| Duplikat seluruh baris (semua kolom sama) | 7 |
| Teks sama dengan label `Sentiment` berbeda | 0 teks |
| Panjang teks, karakter (min / median / maks) | 3 / 78 / 1.058 |
| Panjang teks, kata (min / median / maks) | 1 / 12 / 184 |

Kolom yang terisi:

| Kolom | Terisi | Kosong |
|---|---|---|
| `Category` | 5.400 | 0 |
| `Product Name` | 5.400 | 0 |
| `Location` | 5.400 | 0 |
| `Price` | 5.400 | 0 |
| `Overall Rating` | 5.400 | 0 |
| `Number Sold` | 5.400 | 0 |
| `Total Review` | 5.400 | 0 |
| `Customer Rating` | 5.400 | 0 |
| `Customer Review` | 5.400 | 0 |
| `Sentiment` | 5.400 | 0 |
| `Emotion` | 5.400 | 0 |

Sebaran label `Sentiment`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `Negative` | 2.821 | 52,2% |
| `Positive` | 2.579 | 47,8% |

Sebaran label `Emotion`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `Happy` | 1.770 | 32,8% |
| `Sadness` | 1.202 | 22,3% |
| `Fear` | 920 | 17,0% |
| `Love` | 809 | 15,0% |
| `Anger` | 699 | 12,9% |

Sebaran rating `Customer Rating`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `1` | 1.832 | 33,9% |
| `2` | 561 | 10,4% |
| `3` | 462 | 8,6% |
| `4` | 395 | 7,3% |
| `5` | 2.150 | 39,8% |

Label `Sentiment` dibandingkan rating:

| Label | `1` | `2` | `3` | `4` | `5` |
|---|---|---|---|---|---|
| `Negative` | 1.832 | 561 | 405 | 18 | 5 |
| `Positive` | 0 | 0 | 57 | 377 | 2.145 |


### train_preprocess.tsv

| Hal | Hasil |
|---|---|
| Ukuran berkas | 2.186.718 byte |
| Format | Teks berpembatas |
| Pembatas | tab; tanda kutip dibaca sebagai pembungkus sel (CSV biasa) |
| Pengodean | UTF-8 sah, tanpa BOM |
| Akhir baris | LF 11.000 |
| Baris fisik | 11.000 |
| Baris judul | tidak ada, baris pertama sudah berisi data |
| Baris data | 11.000 |
| Jumlah kolom | 2: `kolom 1`, `kolom 2` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Baris yang selnya lebih sedikit dari jumlah kolom judul | 0 |
| Kolom teks | `kolom 1` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 67 |
| Duplikat seluruh baris (semua kolom sama) | 67 |
| Teks sama dengan label `kolom 2` berbeda | 0 teks |
| Panjang teks, karakter (min / median / maks) | 3 / 160 / 567 |
| Panjang teks, kata (min / median / maks) | 1 / 28 / 110 |

Kolom yang terisi:

| Kolom | Terisi | Kosong |
|---|---|---|
| `kolom 1` | 11.000 | 0 |
| `kolom 2` | 11.000 | 0 |

Sebaran label `kolom 2`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `positive` | 6.416 | 58,3% |
| `negative` | 3.436 | 31,2% |
| `neutral` | 1.148 | 10,4% |


### valid_preprocess.tsv

| Hal | Hasil |
|---|---|
| Ukuran berkas | 246.974 byte |
| Format | Teks berpembatas |
| Pembatas | tab; tanda kutip dibaca sebagai pembungkus sel (CSV biasa) |
| Pengodean | UTF-8 sah, tanpa BOM |
| Akhir baris | LF 1.260 |
| Baris fisik | 1.260 |
| Baris judul | tidak ada, baris pertama sudah berisi data |
| Baris data | 1.260 |
| Jumlah kolom | 2: `kolom 1`, `kolom 2` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Baris yang selnya lebih sedikit dari jumlah kolom judul | 0 |
| Kolom teks | `kolom 1` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 0 |
| Duplikat seluruh baris (semua kolom sama) | 0 |
| Teks sama dengan label `kolom 2` berbeda | 0 teks |
| Panjang teks, karakter (min / median / maks) | 4 / 156 / 554 |
| Panjang teks, kata (min / median / maks) | 1 / 28 / 100 |

Kolom yang terisi:

| Kolom | Terisi | Kosong |
|---|---|---|
| `kolom 1` | 1.260 | 0 |
| `kolom 2` | 1.260 | 0 |

Sebaran label `kolom 2`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `positive` | 735 | 58,3% |
| `negative` | 394 | 31,3% |
| `neutral` | 131 | 10,4% |


### test_preprocess.tsv

| Hal | Hasil |
|---|---|
| Ukuran berkas | 75.949 byte |
| Format | Teks berpembatas |
| Pembatas | tab; tanda kutip dibaca sebagai pembungkus sel (CSV biasa) |
| Pengodean | UTF-8 sah, tanpa BOM |
| Akhir baris | LF 500 |
| Baris fisik | 500 |
| Baris judul | tidak ada, baris pertama sudah berisi data |
| Baris data | 500 |
| Jumlah kolom | 2: `kolom 1`, `kolom 2` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Baris yang selnya lebih sedikit dari jumlah kolom judul | 0 |
| Kolom teks | `kolom 1` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 0 |
| Duplikat seluruh baris (semua kolom sama) | 0 |
| Teks sama dengan label `kolom 2` berbeda | 0 teks |
| Panjang teks, karakter (min / median / maks) | 21 / 123 / 477 |
| Panjang teks, kata (min / median / maks) | 5 / 22 / 90 |

Kolom yang terisi:

| Kolom | Terisi | Kosong |
|---|---|---|
| `kolom 1` | 500 | 0 |
| `kolom 2` | 500 | 0 |

Sebaran label `kolom 2`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `positive` | 208 | 41,6% |
| `negative` | 204 | 40,8% |
| `neutral` | 88 | 17,6% |


### test_preprocess_masked_label.tsv

| Hal | Hasil |
|---|---|
| Ukuran berkas | 75.537 byte |
| Format | Teks berpembatas |
| Pembatas | tab; tanda kutip dibaca sebagai pembungkus sel (CSV biasa) |
| Pengodean | UTF-8 sah, tanpa BOM |
| Akhir baris | LF 500 |
| Baris fisik | 500 |
| Baris judul | tidak ada, baris pertama sudah berisi data |
| Baris data | 500 |
| Jumlah kolom | 2: `kolom 1`, `kolom 2` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Baris yang selnya lebih sedikit dari jumlah kolom judul | 0 |
| Kolom teks | `kolom 1` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 0 |
| Duplikat seluruh baris (semua kolom sama) | 0 |
| Teks sama dengan label `kolom 2` berbeda | 0 teks |
| Panjang teks, karakter (min / median / maks) | 21 / 123 / 477 |
| Panjang teks, kata (min / median / maks) | 5 / 22 / 90 |

Kolom yang terisi:

| Kolom | Terisi | Kosong |
|---|---|---|
| `kolom 1` | 500 | 0 |
| `kolom 2` | 500 | 0 |

Sebaran label `kolom 2`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `neutral` | 500 | 100,0% |


### Edelweiss Hospital Google Maps Reviews .xlsx (lembar RAW)

| Hal | Hasil |
|---|---|
| Ukuran berkas | 369.912 byte |
| Format | XLSX, lembar: `RAW`, `CLEAN` |
| Pengodean | XML di dalam XLSX, dinyatakan UTF-8 |
| Pembatas | Tidak berlaku (lembar kerja) |
| Baris di lembar | 2.229 |
| Baris judul | ada |
| Baris data | 2.228 |
| Jumlah kolom | 7: `title`, `url`, `stars`, `name`, `reviewUrl`, `text`, `Sentiment Labeling` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Kolom teks | `text` |
| Baris kosong (teks kosong atau hanya spasi) | 783 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 50 |
| Duplikat seluruh baris (semua kolom sama) | 827 |
| Teks sama dengan label `Sentiment Labeling` berbeda | 0 teks |
| Panjang teks, karakter (min / median / maks) | 1 / 100 / 3.676 |
| Panjang teks, kata (min / median / maks) | 1 / 15 / 612 |

Kolom yang terisi:

| Kolom | Terisi | Kosong |
|---|---|---|
| `title` | 2.228 | 0 |
| `url` | 2.228 | 0 |
| `stars` | 2.228 | 0 |
| `name` | 0 | 2.228 |
| `reviewUrl` | 0 | 2.228 |
| `text` | 1.445 | 783 |
| `Sentiment Labeling` | 0 | 2.228 |

Sebaran label `Sentiment Labeling`:

| Nilai | Jumlah | Persen |
|---|---|---|
| (kosong) | 2.228 | 100,0% |

Sebaran rating `stars`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `1.0` | 233 | 10,5% |
| `2.0` | 68 | 3,1% |
| `3.0` | 53 | 2,4% |
| `4.0` | 71 | 3,2% |
| `5.0` | 1.803 | 80,9% |

Label `Sentiment Labeling` dibandingkan rating:

| Label | `1.0` | `2.0` | `3.0` | `4.0` | `5.0` |
|---|---|---|---|---|---|
| (kosong) | 233 | 68 | 53 | 71 | 1.803 |


### Edelweiss Hospital Google Maps Reviews .xlsx (lembar CLEAN)

| Hal | Hasil |
|---|---|
| Ukuran berkas | 369.912 byte |
| Format | XLSX, lembar: `RAW`, `CLEAN` |
| Pengodean | XML di dalam XLSX, dinyatakan UTF-8 |
| Pembatas | Tidak berlaku (lembar kerja) |
| Baris di lembar | 1.423 |
| Baris judul | ada |
| Baris data | 1.422 |
| Jumlah kolom | 8: `No`, `title`, `url`, `stars`, `name`, `reviewUrl`, `text`, `sentiment_label` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 1 (baris Excel 839) |
| Kolom teks | `text` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 48 |
| Duplikat seluruh baris (semua kolom sama) | 0 |
| Teks sama dengan label `sentiment_label` berbeda | 0 teks |
| Panjang teks, karakter (min / median / maks) | 2 / 104 / 3.718 |
| Panjang teks, kata (min / median / maks) | 1 / 15 / 612 |

Kolom yang terisi:

| Kolom | Terisi | Kosong |
|---|---|---|
| `No` | 1.422 | 0 |
| `title` | 1.422 | 0 |
| `url` | 1.422 | 0 |
| `stars` | 1.422 | 0 |
| `name` | 0 | 1.422 |
| `reviewUrl` | 0 | 1.422 |
| `text` | 1.422 | 0 |
| `sentiment_label` | 1.422 | 0 |

Sebaran label `sentiment_label`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `positive` | 1.083 | 76,2% |
| `negative` | 335 | 23,6% |
| `Negative` | 2 | 0,1% |
| `Positive` | 2 | 0,1% |

Sebaran rating `stars`:

| Nilai | Jumlah | Persen |
|---|---|---|
| `1.0` | 212 | 14,9% |
| `2.0` | 64 | 4,5% |
| `3.0` | 47 | 3,3% |
| `4.0` | 56 | 3,9% |
| `5.0` | 1.043 | 73,3% |

Label `sentiment_label` dibandingkan rating:

| Label | `1.0` | `2.0` | `3.0` | `4.0` | `5.0` |
|---|---|---|---|---|---|
| `Negative` | 2 | 0 | 0 | 0 | 0 |
| `Positive` | 0 | 0 | 0 | 0 | 2 |
| `negative` | 190 | 56 | 32 | 16 | 41 |
| `positive` | 20 | 8 | 15 | 40 | 1.000 |


### vocab.txt

| Hal | Hasil |
|---|---|
| Ukuran berkas | 155.885 byte |
| Format | Teks, satu entri per baris |
| Pembatas | Tidak ada (satu kolom) |
| Pengodean | UTF-8 sah, tanpa BOM |
| Akhir baris | LF 19.521 |
| Baris fisik | 19.521 |
| Baris judul | tidak ada, baris pertama sudah berisi data |
| Baris data | 19.521 |
| Jumlah kolom | 1: `kolom 1` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Baris yang selnya lebih sedikit dari jumlah kolom judul | 0 |
| Kolom teks | `kolom 1` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 0 |
| Panjang teks, karakter (min / median / maks) | 1 / 7 / 27 |
| Panjang teks, kata (min / median / maks) | 1 / 1 / 3 |

Tidak ada kolom label.


### vocab_uncased.txt

| Hal | Hasil |
|---|---|
| Ukuran berkas | 155.877 byte |
| Format | Teks, satu entri per baris |
| Pembatas | Tidak ada (satu kolom) |
| Pengodean | UTF-8 sah, tanpa BOM |
| Akhir baris | LF 19.520 |
| Baris fisik | 19.520 |
| Baris judul | tidak ada, baris pertama sudah berisi data |
| Baris data | 19.520 |
| Jumlah kolom | 1: `kolom 1` |
| Baris yang selnya lebih banyak dari jumlah kolom judul | 0 |
| Baris yang selnya lebih sedikit dari jumlah kolom judul | 0 |
| Kolom teks | `kolom 1` |
| Baris kosong (teks kosong atau hanya spasi) | 0 |
| Duplikat teks (sama persis dengan baris sebelumnya, setelah spasi di ujung dibuang) | 0 |
| Panjang teks, karakter (min / median / maks) | 1 / 7 / 27 |
| Panjang teks, kata (min / median / maks) | 1 / 1 / 3 |

Tidak ada kolom label.

## Tumpang tindih antarberkas

Banyaknya teks unik yang sama persis di dua berkas. Pasangan yang tidak punya teks sama tidak ditulis.

| Berkas A | Berkas B | Teks unik yang sama |
|---|---|---|
| Example Dataset For Review (Indo-English).csv | Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv | 268 dari 300 dan 21.600 |
| Example Dataset For Review (Indo-English).csv | train_preprocess.tsv | 1 dari 300 dan 10.933 |
| Example Dataset For Review (Indo-English).csv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar RAW) | 2 dari 300 dan 1.395 |
| Example Dataset For Review (Indo-English).csv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar CLEAN) | 2 dari 300 dan 1.374 |
| Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv | PRDECT-ID Dataset.csv | 21 dari 21.600 dan 5.305 |
| Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv | train_preprocess.tsv | 12 dari 21.600 dan 10.933 |
| Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv | valid_preprocess.tsv | 1 dari 21.600 dan 1.260 |
| Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar RAW) | 29 dari 21.600 dan 1.395 |
| Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar CLEAN) | 29 dari 21.600 dan 1.374 |
| PRDECT-ID Dataset.csv | train_preprocess.tsv | 5 dari 5.305 dan 10.933 |
| PRDECT-ID Dataset.csv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar RAW) | 5 dari 5.305 dan 1.395 |
| PRDECT-ID Dataset.csv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar CLEAN) | 5 dari 5.305 dan 1.374 |
| train_preprocess.tsv | valid_preprocess.tsv | 14 dari 10.933 dan 1.260 |
| train_preprocess.tsv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar RAW) | 4 dari 10.933 dan 1.395 |
| train_preprocess.tsv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar CLEAN) | 4 dari 10.933 dan 1.374 |
| valid_preprocess.tsv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar RAW) | 1 dari 1.260 dan 1.395 |
| valid_preprocess.tsv | Edelweiss Hospital Google Maps Reviews .xlsx (lembar CLEAN) | 1 dari 1.260 dan 1.374 |
| test_preprocess.tsv | test_preprocess_masked_label.tsv | 500 dari 500 dan 500 |
| Edelweiss Hospital Google Maps Reviews .xlsx (lembar RAW) | Edelweiss Hospital Google Maps Reviews .xlsx (lembar CLEAN) | 883 dari 1.395 dan 1.374 |

`vocab.txt` dan `vocab_uncased.txt`: 19.520 entri sama, 1 hanya di `vocab.txt`, 0 hanya di `vocab_uncased.txt`.

## File yang dibuat/diubah

| File | Isi |
|---|---|
| `.gitignore` (root) | `/data/mentah/`, `/data/olahan/`, dan `__pycache__/` |
| `data/README.md` | Penjelasan folder data, skrip, dan aturan konversi |
| `data/skrip/pembaca.py` | Pembaca CSV, TSV, dan XLSX tanpa package tambahan |
| `data/skrip/profil_dataset.py` | Skrip profil |
| `data/skrip/konversi_unggahan.py` | Skrip konversi ke format unggahan |
| `data/skrip/test_pembaca.py`, `test_konversi.py` | 21 pengujian |
| `README.md` (root) | Folder `data/` di tabel struktur, dan baris Data di tabel perkembangan |
| `docs/laporan/017-profil-dataset.md` | Laporan ini |

Dibuat di `data/olahan/`, tidak masuk Git: `profil_dataset.md`, `prdect_id_1.csv`, `prdect_id_2.csv`, `edelweiss.csv`, `gagal_konversi.csv`, `ringkasan_konversi.json`.

## Cara menjalankan

Dari folder root project:

```bash
python3 -m unittest discover -s data/skrip   # pengujian
python3 data/skrip/profil_dataset.py         # menulis data/olahan/profil_dataset.md
python3 data/skrip/konversi_unggahan.py      # menulis berkas unggahan di data/olahan/
```

Untuk mencoba berkas hasil di HP, kirim seperti contoh CSV lain, misalnya `adb push data/olahan/edelweiss.csv /sdcard/Download/`.

## Hasil pengujian

Semua perintah ini benar-benar dijalankan:

| Pemeriksaan | Hasil |
|---|---|
| Pengujian skrip, sebelum kode ditulis | 21 gagal |
| Pengujian skrip, setelah kode ditulis | 21 lolos, tanpa peringatan berkas yang tidak ditutup |
| `python3 data/skrip/profil_dataset.py` | Berhasil untuk kesepuluh berkas, sekitar 4 detik |
| `python3 data/skrip/konversi_unggahan.py` | Berhasil, tiga berkas unggahan |
| Pemeriksa CSV aplikasi pada ketiga berkas | Ketiganya lolos (tabel di atas) |
| `git diff --cached --name-only` | Kosong. Tidak ada berkas yang ter-stage |
| `git status` | Hanya `.gitignore`, `README.md`, `data/` (skrip dan README saja), dan laporan ini |

Satu pengujian sempat gagal setelah kode pertama ditulis: berkas TSV dengan tanda kutip di awal sel. Ternyata modul `csv` Python tidak selalu menggabungkan baris; kadang hanya membuang tanda kutipnya tanpa pesan apa pun. Cara memilihnya lalu diganti menjadi pembacaan CSV mode ketat (lihat [`data/README.md`](../../data/README.md)).

## Kendala

- **Beberapa berkas milik root.** Folder `data/`, `data/mentah/` beserta isinya, dan PDF PRD 1.7 di `docs/` sudah ada sebelum tahap ini dimulai, dan semuanya milik root. Selama begitu, akun Anda tidak bisa menambah berkas di `data/mentah/`. Untuk memperbaikinya, jalankan dari folder root project:

  ```bash
  sudo chown -R ilhamfirmansyah:ilhamfirmansyah data docs
  ```

  `data/skrip/` dan `data/olahan/` sudah saya jadikan milik akun Anda.
- **Lisensi tidak bisa diperiksa dari berkas.** Tidak ada keterangan sumber atau lisensi di `data/mentah/`. Pemeriksaannya perlu dilakukan dari halaman asal setiap dataset.
- **Contoh acak berisi teks sungguhan dari dataset, apa adanya.** Di antaranya ada nomor telepon, nama orang, ulasan rumah sakit, dan satu kalimat kebencian bernada SARA. Karena itu contoh acak hanya disimpan di `data/olahan/profil_dataset.md`, yang tidak masuk Git, dan tidak dimuat di laporan ini.
- **PRD di `docs/` sudah versi 1.7.** Laporan ini memakai PRD 1.7. Bagian yang dikutip di atas sama dengan versi 1.6.

## Langkah berikutnya

1. Periksa sumber dan lisensi setiap dataset dari halaman asalnya, lalu catat di `docs/`. Ini syarat PRD sebelum dataset dipilih.
2. Tentukan cara menangani kelas netral. Usulan saya: Multilabel menjadi calon utama, karena satu-satunya yang nama berkasnya menyebut ulasan aplikasi mobile dan punya tiga kelas. PRDECT-ID dan Edelweiss cukup dipakai sebagai berkas uji unggahan, karena tidak punya kelas netral dan jenis ulasannya berbeda. Keputusannya menunggu hasil pemeriksaan lisensi.
3. Sebelum melatih model: seragamkan penulisan label, buang duplikat, dan pastikan tidak ada teks yang sama di data latih dan data uji.
4. Iterasi 2 sesuai PRD 5.2: baseline TF-IDF dengan Logistic Regression.

## Contoh acak

Sepuluh contoh acak per label tidak dimuat di laporan ini, karena berisi teks asli dataset. Contoh itu ada di `data/olahan/profil_dataset.md`, yang tidak masuk Git; buat ulang dengan `python3 data/skrip/profil_dataset.py`.
