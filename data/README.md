# Data Ulasan

Folder ini menyimpan dataset ulasan yang akan dipakai untuk melatih dan menguji model AI, beserta skrip untuk memeriksanya. Belum ada backend atau model di sini. Tahap ini baru mengenali isi setiap dataset, menyiapkan berkas contoh untuk diunggah di aplikasi, dan menyiapkan data latih, validasi, dan uji untuk model nanti.

## Isi folder

| Folder | Isinya | Masuk Git |
|---|---|---|
| `mentah/` | Dataset asli, apa adanya. Jangan diubah | Tidak |
| `olahan/` | Hasil skrip: profil dataset, berkas contoh unggahan, daftar baris yang gagal dikonversi, dan data latih di `olahan/siap/` | Tidak |
| `skrip/` | Skrip Python untuk membuat profil, mengonversi, dan menyiapkan dataset, beserta pengujiannya | Ya |
| `pengaturan_dataset.toml` | Satu-satunya tempat nama berkas dan nama kolom dataset latih ditulis | Ya |

`mentah/` dan `olahan/` diabaikan Git lewat `.gitignore` di root. Ada tiga alasan:

- Ukurannya besar. Berkas yang pernah masuk Git tersimpan di riwayat selamanya, walaupun nanti dihapus.
- Lisensi setiap dataset belum diperiksa, jadi belum jelas boleh disebarkan atau tidak.
- Isinya ulasan orang sungguhan.

Akibatnya, orang lain yang mengambil repository ini tidak mendapat datasetnya. Mereka perlu menaruh berkas yang sama di `data/mentah/` sendiri. Nama berkasnya tercatat di `skrip/profil_dataset.py`, di daftar `SUMBER`.

## Sumber data

Diperiksa pada 23 Desember 2026, dengan membaca halaman sumbernya. Tidak ada berkas yang diunduh. Lisensi ditulis persis seperti yang tertera di sumber. Jika sumber tidak menyebutkannya, ditulis "belum diperiksa".

| Berkas di `mentah/` | Nama dataset | Halaman sumber | Lisensi | Kecocokan dengan berkas lokal |
|---|---|---|---|---|
| `PRDECT-ID Dataset.csv` | Product Reviews Dataset for Emotions Classification Tasks - Indonesian (PRDECT-ID) Dataset, versi 1 | [Mendeley Data, DOI 10.17632/574v66hf2v.1](https://data.mendeley.com/datasets/574v66hf2v/1) | CC BY 4.0 | Nama berkas sama. Halaman tidak menampilkan ukuran berkas, jadi ukurannya belum bisa dibandingkan |
| `Edelweiss Hospital Google Maps Reviews .xlsx` | Edelweiss Hospital Google Review Dataset, versi 1 | [Mendeley Data, DOI 10.17632/6r3m2r8m65.1](https://data.mendeley.com/datasets/6r3m2r8m65/1) | CC BY 4.0 | Halaman menyebut data RAW dan CLEAN dalam bentuk CSV, serta 1.445 ulasan. Berkas lokal berbentuk XLSX dengan lembar `RAW` dan `CLEAN`, dan lembar RAW berisi 1.445 baris berteks. Ukuran belum bisa dibandingkan |
| `Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv` | Multilabel multiclass sentiment and emotion dataset from Indonesian mobile application review | Artikel [Data in Brief, DOI 10.1016/j.dib.2023.109576](https://doi.org/10.1016/j.dib.2023.109576). Repository yang disebut artikel: [Zenodo, DOI 10.5281/zenodo.8268213](https://doi.org/10.5281/zenodo.8268213) | **Belum diperiksa.** Lisensi CC BY di artikel hanya berlaku untuk artikelnya. Rekaman Zenodo berlisensi "Other (Open)", tetapi isinya kode, bukan CSV dataset. Artikel menyatakan data hanya untuk penelitian nirlaba dan tidak boleh diperjualbelikan | Nama berkas sama dengan judul repository. Dari mana tepatnya CSV ini diambil belum diketahui |
| `Example Dataset For Review (Indo-English).csv` | Belum diketahui | Belum diperiksa. Pencarian dengan nama berkas ini tidak menemukan sumbernya | Belum diperiksa | 268 dari 300 teksnya juga ada di berkas Multilabel (lihat laporan 017) |
| `train_preprocess.tsv`, `valid_preprocess.tsv`, `test_preprocess.tsv`, `test_preprocess_masked_label.tsv`, `vocab.txt`, `vocab_uncased.txt` | SmSA dari IndoNLU, folder `dataset/smsa_doc-sentiment-prosa` | [github.com/IndoNLP/indonlu](https://github.com/IndoNLP/indonlu) | **Belum diperiksa untuk datasetnya.** GitHub mencatat lisensi repository sebagai Apache License 2.0. README repository belum terbaca, jadi belum diketahui apakah ada ketentuan lain untuk dataset | Keenam nama berkas dan ukurannya dalam byte sama persis dengan isi folder itu |

Hal yang perlu diingat:

- **CC BY 4.0** membolehkan data dipakai, diubah, dan dibagikan, asalkan pembuatnya disebut. Karena itu, PRDECT-ID dan Edelweiss harus dicantumkan sumbernya di laporan akhir.
- **Multilabel** belum boleh dianggap bebas dipakai. Lisensi datanya belum ditemukan, dan artikelnya membatasi penggunaan untuk penelitian nirlaba.
- **Sebelum dataset dipilih** (PRD 5.2, Iterasi 1), baris yang masih "belum diperiksa" perlu dipastikan dulu dari pemiliknya atau dari README repository-nya.

## Menjalankan skrip

Semua skrip hanya memakai modul bawaan Python 3.11 ke atas (`tomllib` baru ada sejak 3.11). Tidak perlu `pip install`. Jalankan dari folder root project:

```bash
python3 data/skrip/profil_dataset.py        # profil semua berkas di mentah/
python3 data/skrip/konversi_unggahan.py     # berkas contoh unggahan
python3 data/skrip/siapkan_data.py          # data latih, validasi, uji
python3 -m unittest discover -s data/skrip  # pengujian skrip
```

Hasilnya ditulis ke `data/olahan/`. Menjalankan ulang akan menimpa hasil lama dengan isi yang sama, karena contoh acaknya memakai benih tetap.

## Isi folder skrip

| File | Kegunaan |
|---|---|
| `pembaca.py` | Membaca CSV, TSV, dan XLSX. Pembatas kolom dan cara membaca tanda kutip dipilih dari isi berkas, bukan dari akhiran namanya |
| `profil_dataset.py` | Menghitung jumlah baris, kolom, pembatas, pengodean, sebaran label, baris kosong, duplikat, panjang teks, dan 10 contoh acak per label. Hasilnya `olahan/profil_dataset.md` |
| `konversi_unggahan.py` | Mengubah PRDECT-ID dan Edelweiss menjadi CSV berkolom `ulasan,rating,tanggal`. Hasilnya `olahan/prdect_id_1.csv`, `prdect_id_2.csv`, `edelweiss.csv`, `gagal_konversi.csv`, dan `ringkasan_konversi.json` |
| `siapkan_data.py` | Membaca kolom teks dan label sesuai `pengaturan_dataset.toml`, memetakan label, membuang teks kosong, duplikat, dan label yang bertentangan, lalu membagi data. Hasilnya `olahan/siap/latih.csv`, `validasi.csv`, `uji.csv`, dan `ringkasan.json` |
| `test_pembaca.py` | Pengujian pembaca berkas |
| `test_konversi.py` | Pengujian aturan konversi |
| `test_siapkan_data.py` | Pengujian alur data latih |

### Membaca berkas tanpa menebak dari namanya

Berkas berakhiran `.csv` di `mentah/` ada yang dipisah tab, bukan koma. Karena itu, `pembaca.py` mencoba koma, tab, dan titik koma, lalu memilih yang membuat jumlah kolom setiap baris paling seragam.

Tanda kutip juga perlu diperhatikan. Dalam CSV biasa, tanda kutip membungkus sel yang berisi koma atau baris baru:

```text
"Bagus, cepat",positif      → sel pertama: Bagus, cepat
```

Di salah satu dataset yang dipisah tab, tanda kutip adalah bagian dari teks ulasan. Bentuknya seperti contoh karangan ini (`⇥` adalah tab):

```text
"Mantap min" update lancar⇥Positive
"Mantap"" min update lancar⇥Positive
Masih sering keluar sendiri⇥Negative
```

Jika dibaca dengan cara CSV biasa, terjadi dua hal:

- Baris pertama terbaca `Mantap min update lancar`. Tanda kutipnya hilang tanpa pesan apa pun.
- Pada baris kedua, `""` dianggap tanda kutip di dalam sel, sehingga sel belum dianggap selesai. Baris kedua dan ketiga tergabung menjadi satu sel: `Mantap" min update lancar⇥Positive` lalu baris baru dan `Masih sering keluar sendiri⇥Negative`. Satu ulasan hilang, dan labelnya ikut masuk ke teks. Jadi tanda kutip hanya dianggap pembungkus jika seluruh berkas sah menurut aturan CSV yang ketat (`strict=True` di modul `csv`).

### Membaca XLSX tanpa package

XLSX sebenarnya adalah berkas ZIP berisi beberapa XML. Teks setiap sel disimpan sekali di `xl/sharedStrings.xml`, lalu sel di lembar kerja hanya menyimpan nomor urut teks itu. `pembaca.py` membuka ZIP-nya dengan modul `zipfile` dan membaca XML-nya dengan `xml.etree`, jadi tidak perlu package seperti `openpyxl` atau `pandas`. Angka dikembalikan apa adanya, misalnya bintang 5 terbaca `5.0`.

### Aturan konversi ke berkas unggahan

Berkas hasil mengikuti aturan di [`docs/contoh_csv/README.md`](../docs/contoh_csv/README.md): UTF-8 tanpa BOM, pemisah koma, dan judul `ulasan,rating,tanggal`.

- **Teks ulasan** hanya dibuang spasinya di ujung. Isinya tidak diubah, karena membersihkan ulasan adalah tugas aplikasi dan backend.
- **Teks kosong** tidak ditulis dan dicatat di `gagal_konversi.csv` bersama nomor barisnya.
- **Rating** menjadi `1` sampai `5`. Angka Excel seperti `5.0` diterima. Rating lain dikosongkan dan dicatat.
- **Tanggal** selalu kosong, karena kedua dataset tidak punya kolom tanggal.
- **Kolom lain** tidak ditulis, termasuk nama pengulas (PRD 10).
- **Batas unggahan** paling banyak 5.000 baris data dan 5 MB (PRD 7.2). Dataset yang lebih besar dipecah menjadi `nama_1.csv`, `nama_2.csv`, dan seterusnya.

Contoh satu baris berbentuk PRDECT-ID sebelum dan sesudah konversi. Isinya karangan, tetapi bentuknya sama: ulasan dua baris yang berisi koma dan tanda kutip.

```text
Category,Product Name,...,Customer Rating,Customer Review,Sentiment,Emotion
Elektronik,"Papan Ketik Contoh",...,4,"Barang sampai dengan aman.
Kata penjualnya ""ditunggu ulasannya"", oke deh.",Positive,Happy

ulasan,rating,tanggal
"Barang sampai dengan aman.
Kata penjualnya ""ditunggu ulasannya"", oke deh.",4,
```

Baris baru di dalam ulasan dipertahankan, dan sel dibungkus tanda kutip karena berisi koma, tanda kutip, dan baris baru. Di dalamnya, `""` berarti satu tanda kutip. Aplikasi membacanya kembali menjadi dua baris teks yang utuh.

### Alur data latih yang hanya bergantung pada dua kolom

Setiap dataset menamai kolomnya sendiri-sendiri. Multilabel memakai `content` dan `Sentiment`, PRDECT-ID memakai `Customer Review` dan `Sentiment`, dan berkas SmSA tidak punya judul kolom sama sekali. Jika nama-nama itu ditulis di banyak tempat dalam kode, mengganti dataset berarti mencari dan mengubah semuanya.

Karena itu, nama berkas dan nama kolom hanya ditulis di `pengaturan_dataset.toml`. `siapkan_data.py` membaca dua kolom itu saja, lalu menulis hasil dengan nama kolom tetap `teks,label`. Langkah berikutnya, misalnya pelatihan model, cukup membaca `teks` dan `label`, sehingga tidak ikut berubah saat dataset diganti.

```text
pengaturan_dataset.toml ─┐
dataset di mentah/ ──────┴→ siapkan_data.py → olahan/siap/latih.csv     (teks,label)
                                             olahan/siap/validasi.csv
                                             olahan/siap/uji.csv
                                             olahan/siap/ringkasan.json
```

Isi berkas pengaturan dibagi tiga bagian:

- **`[dataset]`** berisi jalur berkas (dihitung dari folder `data/`), `kolom_teks`, dan `kolom_label`. Untuk berkas tanpa judul, isi `ada_judul = false` dan pakai nama `"kolom 1"`, `"kolom 2"`, dan seterusnya. Untuk XLSX, isi juga `lembar`.
- **`[label]`** memetakan label di berkas ke label aplikasi (`positif`, `netral`, `negatif`). Huruf besar dan kecil tidak dibedakan, jadi `Negative` dan `negative` sama. Label yang tidak tercantum dibuang dan dihitung, bukan ditebak.
- **`[pembagian]`** berisi perbandingan latih, validasi, dan uji (jumlahnya harus 1), serta benih acak supaya hasilnya selalu sama.

Contoh mengganti ke SmSA, yang tidak punya baris judul:

```toml
[dataset]
berkas = "mentah/train_preprocess.tsv"
kolom_teks = "kolom 1"
kolom_label = "kolom 2"
ada_judul = false
```

Jika nama kolom salah, skrip berhenti dan menyebutkan kolom yang tersedia, misalnya `Kolom 'ulasan' tidak ada di PRDECT-ID Dataset.csv. Kolom yang tersedia: ['Category', ..., 'Customer Review', 'Sentiment', 'Emotion']`.

Pembersihan yang dilakukan:

- **Duplikat** adalah teks yang sama setelah diubah ke huruf kecil dan spasi berlebihnya dirapikan, cara yang sama dengan aplikasi. Bedanya, aplikasi juga membandingkan rating dan tanggal (PRD 7.2), sedangkan data latih hanya punya teks. Kemunculan pertama disimpan.
- **Label bertentangan**, yaitu teks yang sama tetapi berlabel berbeda, dibuang semua kemunculannya, karena tidak diketahui label mana yang benar.
- **Pembagian** dilakukan per label, supaya perbandingan positif, netral, dan negatif di ketiga bagian sama dengan keseluruhan data.

Jumlah baris yang dibuang dan sebaran label setiap bagian dicatat di `olahan/siap/ringkasan.json`.

## Kapan diubah

- **Dataset baru** ditaruh di `mentah/`, lalu ditambahkan ke `SUMBER` di `profil_dataset.py` beserta nama kolom teks dan labelnya.
- **Dataset baru yang perlu dijadikan berkas unggahan** ditambahkan ke `SUMBER` di `konversi_unggahan.py`.
- **Dataset latih diganti**: ubah `pengaturan_dataset.toml` saja. Periksa dulu lisensinya di bagian [Sumber data](#sumber-data).
- **Aturan unggahan di PRD berubah**: ubah `BATAS_BARIS`, `BATAS_BYTE`, atau `rapikan_rating()`, lalu sesuaikan pengujiannya.

Hasil profil terakhir dan pembahasannya ada di [`docs/laporan/017-profil-dataset.md`](../docs/laporan/017-profil-dataset.md). Hasil alur data latih ada di [`docs/laporan/018-alur-data-latih.md`](../docs/laporan/018-alur-data-latih.md).
