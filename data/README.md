# Data Ulasan

Folder ini menyimpan dataset ulasan yang akan dipakai untuk melatih dan menguji model AI, beserta skrip untuk memeriksanya. Belum ada backend atau model di sini. Tahap ini baru mengenali isi setiap dataset, menyiapkan berkas contoh untuk diunggah di aplikasi, dan menyiapkan data latih, validasi, dan uji untuk model nanti.

## Isi folder

| Folder | Isinya | Masuk Git |
|---|---|---|
| `mentah/` | Dataset asli, apa adanya. Jangan diubah | Tidak |
| `olahan/` | Hasil skrip: profil dataset, berkas contoh unggahan, daftar baris yang gagal dikonversi, data latih di `olahan/siap/`, dan kamus normalisasi unduhan di `olahan/kamus/` | Tidak |
| `skrip/` | Skrip Python untuk membuat profil, mengonversi, dan menyiapkan dataset, beserta pengujiannya | Ya |
| `pengaturan_dataset.toml` | Satu-satunya tempat nama berkas dan nama kolom dataset latih ditulis | Ya |

`mentah/` dan `olahan/` diabaikan Git lewat `.gitignore` di root. Ada tiga alasan:

- Ukurannya besar. Berkas yang pernah masuk Git tersimpan di riwayat selamanya, walaupun nanti dihapus.
- Lisensi sebagian dataset belum terpastikan (lihat [Sumber data](#sumber-data)), jadi belum jelas boleh disebarkan atau tidak.
- Isinya ulasan orang sungguhan.

Akibatnya, orang lain yang mengambil repository ini tidak mendapat datasetnya. Mereka perlu menaruh berkas yang sama di `data/mentah/` sendiri. Nama berkasnya tercatat di `skrip/profil_dataset.py`, di daftar `SUMBER`.

## Sumber data

Semua berkas dataset di `mentah/` diunduh sendiri oleh pemilik repo dari sumber di kolom "Asal berkas". Claude tidak mengunduh berkas dataset apa pun. Claude hanya membaca halaman dan API sumbernya, terakhir pada 23 Desember 2026 (laporan 023). Rekaman Zenodo Multilabel dibaca ulang lewat API pada 24 Desember 2026 (laporan 024). Berkas `LICENSE` di repo GitHub penulis Multilabel dibaca lewat GitHub API pada 24 Desember 2026 (laporan 027). Satu-satunya yang diunduh Claude adalah kamus normalisasi (lihat [Kamus normalisasi](#kamus-normalisasi)). Lisensi ditulis persis seperti yang tertera di sumber. Jika belum bisa dipastikan, hal itu ditulis terang-terangan.

| Berkas di `mentah/` | Nama dataset | Asal berkas | Lisensi | Kecocokan dengan berkas lokal |
|---|---|---|---|---|
| `PRDECT-ID Dataset.csv` | Product Reviews Dataset for Emotions Classification Tasks - Indonesian (PRDECT-ID) Dataset, versi 1 | [data.mendeley.com/datasets/574v66hf2v](https://data.mendeley.com/datasets/574v66hf2v) (DOI 10.17632/574v66hf2v.1) | CC BY 4.0 | Nama berkas sama. Halaman tidak menampilkan ukuran berkas, jadi ukurannya belum bisa dibandingkan |
| `Edelweiss Hospital Google Maps Reviews .xlsx` | Edelweiss Hospital Google Review Dataset, versi 1, terbit 29 Januari 2026 | [data.mendeley.com/datasets/6r3m2r8m65/1](https://data.mendeley.com/datasets/6r3m2r8m65/1) (DOI 10.17632/6r3m2r8m65.1) | CC BY 4.0 | Deskripsi dataset menyebut dua berkas CSV, `RAW.csv` dan `CLEAN.csv`, serta 1.445 ulasan. Berkas yang diunduh pemilik repo berbentuk XLSX dengan dua lembar, RAW dan CLEAN. Daftar berkas di halaman tidak terbaca. API Mendeley (`public-api/datasets/6r3m2r8m65`) hanya mencantumkan satu berkas, `Edelweiss Hospital Google Maps Reviews .xlsx` berukuran 369.912 byte, sama persis dengan berkas lokal. Lembar RAW berisi 1.445 baris berteks. Cara pemberian label di lembar CLEAN tidak dinyatakan (lihat laporan 021) |
| `Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv` | Multilabel multiclass sentiment and emotion dataset from Indonesian mobile application review | [Zenodo, DOI 10.5281/zenodo.8268213](https://doi.org/10.5281/zenodo.8268213), rekaman yang disebut artikel [Data in Brief, DOI 10.1016/j.dib.2023.109576](https://doi.org/10.1016/j.dib.2023.109576) | **Lisensi dataset belum terpastikan.** Berkas `LICENSE` di repo GitHub penulis ([github.com/Ricco48/Multilabel-Sentiment-and-Emotion-Dataset-from-Indonesian-Mobile-Application-Review](https://github.com/Ricco48/Multilabel-Sentiment-and-Emotion-Dataset-from-Indonesian-Mobile-Application-Review), diakses 24 Desember 2026) berisi teks CC BY-NC-ND 4.0. Rekaman Zenodo 8268213 menulis hak "Other (Open)" tanpa keterangan lanjutan. Artikel Data in Brief menyatakan lisensi CC BY hanya untuk artikelnya | Rekaman Zenodo bertipe *Software* (versi "CreateCodeForPaper", 21 Agustus 2023) dan berisi satu zip berukuran 826.155 byte. Menurut pratinjau Zenodo, zip itu tidak hanya berisi kode. Isinya folder `Data Scrapping Code/` (notebook pengambilan data), `LICENSE`, dua README, folder bernama sama dengan dataset yang memuat CSV ini (2,4 MB), dan folder `Partial Example Data from Main Dataset for Review/`. Berkas lokal berukuran 2.377.115 byte, cocok dengan angka 2,4 MB yang dibulatkan. Kesamaan isi per byte belum diperiksa, karena Zenodo hanya memberi checksum untuk zip-nya |
| `Example Dataset For Review (Indo-English).csv` | Belum diketahui | **Asal belum diketahui.** Pencarian dengan nama berkas ini belum menemukan sumbernya. Catatan: zip Zenodo Multilabel di atas memuat berkas bernama sama (83,2 kB menurut pratinjau), dan berkas lokal berukuran 83.164 byte. Belum dipastikan bahwa berkas lokal berasal dari zip itu | Belum diketahui, karena asalnya belum diketahui | 268 dari 300 teksnya juga ada di berkas Multilabel (lihat laporan 017) |
| `train_preprocess.tsv`, `valid_preprocess.tsv`, `test_preprocess.tsv`, `test_preprocess_masked_label.tsv`, `vocab.txt`, `vocab_uncased.txt` | SmSA dari IndoNLU | Folder [`dataset/smsa_doc-sentiment-prosa/`](https://github.com/IndoNLP/indonlu/tree/master/dataset/smsa_doc-sentiment-prosa) di [github.com/IndoNLP/indonlu](https://github.com/IndoNLP/indonlu) | **Belum diperiksa untuk datasetnya.** GitHub mencatat lisensi repository sebagai Apache License 2.0. README repository belum terbaca, jadi belum diketahui apakah ada ketentuan lain untuk dataset | Keenam nama berkas dan ukurannya dalam byte sama persis dengan isi folder itu |

Hal yang perlu diingat:

- **CC BY 4.0** membolehkan data dipakai, diubah, dan dibagikan, asalkan pembuatnya disebut. Karena itu, PRDECT-ID dan Edelweiss harus dicantumkan sumbernya di laporan akhir.
- **Multilabel** belum boleh dianggap bebas dipakai. Lisensi datasetnya belum terpastikan: berkas `LICENSE` di repo GitHub penulis berisi teks CC BY-NC-ND 4.0, rekaman Zenodo 8268213 hanya menulis hak "Other (Open)" tanpa keterangan lanjutan, dan CC BY di artikel Data in Brief hanya berlaku untuk artikelnya. Baseline dan IndoBERT sama-sama dilatih dari data ini. Perlakuan proyek terhadap data ini:
  - data mentah dan olahannya tidak dibagikan dan tidak ada di Git (`/data/mentah/` dan `/data/olahan/` ada di `.gitignore`);
  - folder Google Drive yang dipakai untuk Colab tidak punya tautan berbagi;
  - bobot model tidak dipublikasikan (`/ai-service/keluaran/` ada di `.gitignore`).
- **Sebelum dataset dipilih** (PRD 5.2, Iterasi 1), baris yang masih "belum diperiksa" perlu dipastikan dulu dari pemiliknya atau dari README repository-nya.

### Kamus normalisasi

Normalisasi kata tidak baku (PRD 9) memakai kamus dari IndoCollex. Kamus ini **diunduh** ke `olahan/kamus/indocollex/`, sehingga tidak masuk Git, dan tidak di-commit. Isi folder `dict/` diambil dari commit yang dikunci, supaya isinya selalu sama.

| Hal | Isi |
|---|---|
| Repository | [github.com/haryoa/indo-collex](https://github.com/haryoa/indo-collex), folder `dict/` |
| Commit | `df626e812cd5924794fabf40003368a69f4e953c` (10 Agustus 2021, commit terakhir cabang `main` saat diunduh pada 23 Desember 2026) |
| `inforformal-formal-Indonesian-dictionary.tsv` | 39.167 byte, SHA-256 `62fbe4d1aeb191736b7a6811058e26db443ee6ea86a1ec489e1a3847b7983951` |
| `README.md` (milik folder `dict/`) | 235 byte, SHA-256 `c61057a247b2f8d7d711cc39b57167583626a304b541a64ad46e98556e01bd8a` |
| Isi | 2.623 baris berjudul `informal` dan `formal`. Menurut README-nya, kamus disusun dengan menganotasi kata tidak baku yang paling sering muncul di Twitter |

Hash blob Git kedua berkas sama dengan yang dicatat GitHub API untuk commit itu, jadi isinya tidak berubah saat diunduh.

**Status lisensi: belum terpastikan.** Dua temuan dicatat apa adanya:

1. **Repository penulis** menampilkan lisensi **MIT** (berkas `LICENSE`, "Copyright (c) 2021 Haryo Akbarianto Wibowo"). Halaman repository tidak menjelaskan apakah MIT itu hanya untuk kode atau juga untuk data dan kamusnya.
2. **Katalog SEACrowd** mencatat dataset yang sama dengan lisensi **CC BY-SA 4.0** (`_LICENSE = "CC BY-SA 4.0"` di `seacrowd/sea_datasets/indocollex/indocollex.py`, repository [SEACrowd/seacrowd-datahub](https://github.com/SEACrowd/seacrowd-datahub), commit terakhir berkas itu `2e7509b8ff3a338d06682a8b91f4200a62765ab6`). Alamat data di berkas itu menunjuk ke folder `data/` IndoCollex. Folder `dict/` tidak disebut.

Karena kedua catatan itu berbeda, kamus ini belum boleh dianggap bebas dipakai dan dibagikan. Selama belum dipastikan ke penulis, kamus hanya dipakai untuk eksperimen, tidak disebarkan, dan selalu disitasi:

> Haryo Akbarianto Wibowo, Made Nindyatama Nityasya, Afra Feyza Akyürek, Suci Fitriany, Alham Fikri Aji, Radityo Eko Prasojo, dan Derry Tanti Wijaya. 2021. IndoCollex: A Testbed for Morphological Transformation of Indonesian Word Colloquialism. *Findings of the Association for Computational Linguistics: ACL-IJCNLP 2021*, hlm. 3170–3183. DOI [10.18653/v1/2021.findings-acl.280](https://doi.org/10.18653/v1/2021.findings-acl.280).

Cara mengunduh ulang dari folder root project:

```bash
mkdir -p data/olahan/kamus/indocollex
for f in README.md inforformal-formal-Indonesian-dictionary.tsv; do
  curl -sSf -o "data/olahan/kamus/indocollex/$f" \
    "https://raw.githubusercontent.com/haryoa/indo-collex/df626e812cd5924794fabf40003368a69f4e953c/dict/$f"
done
sha256sum data/olahan/kamus/indocollex/*   # harus sama dengan tabel di atas
```

`siapkan_data.py` mencatat SHA-256 kamus di `ringkasan.json`. `ai-service/latih_baseline.py` menolak berjalan jika kamusnya berbeda.

**Pembagian data bergantung pada kamus ini.** Kunci ulasan (`[kunci_ulasan]`) memakai kamus untuk menentukan teks mana yang dianggap sama. Kunci itu menentukan duplikat yang dibuang, label yang dianggap bertentangan, dan isi `latih.csv`, `validasi.csv`, `uji.csv`, serta set lintas domain. Akibatnya:

- Lisensi kamus belum pasti. Jika ternyata kamus tidak boleh dipakai, `kamus` harus dihapus dari `[kunci_ulasan]` dan `siapkan_data.py` dijalankan ulang. Isi ketiga bagian akan berubah, jadi semua model harus dilatih ulang dan dinilai ulang. Angka di laporan 020 dan sesudahnya tidak berlaku lagi.
- Hal yang sama terjadi jika berkas kamus diganti versinya, walaupun hanya satu baris.
- Orang lain yang mengambil repository ini hanya bisa mendapat pembagian yang sama persis jika mengunduh kamus dari commit yang sama, dengan SHA-256 yang sama seperti di tabel di atas.

## Menjalankan skrip

Semua skrip hanya memakai modul bawaan Python 3.11 ke atas (`tomllib` baru ada sejak 3.11). Tidak perlu `pip install`. `siapkan_data.py` juga memakai `ai-service/prapemrosesan.py`, yang hanya memakai modul bawaan, dan membutuhkan kamus di `olahan/kamus/` (lihat [Kamus normalisasi](#kamus-normalisasi)). Jalankan dari folder root project:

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
| `siapkan_data.py` | Membaca kolom teks dan label sesuai `pengaturan_dataset.toml`, memetakan label, membuang teks kosong, duplikat, dan label yang bertentangan, lalu membagi data sekali. Set lintas domain ditulis tanpa dibagi. Hasilnya `olahan/siap/latih.csv`, `validasi.csv`, `uji.csv`, `lintas_<nama>.csv`, dan `ringkasan.json` |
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
dataset di mentah/ ──────┼→ siapkan_data.py → olahan/siap/latih.csv     (teks,label)
kamus di olahan/kamus/ ──┘                    olahan/siap/validasi.csv
                                             olahan/siap/uji.csv
                                             olahan/siap/lintas_<nama>.csv
                                             olahan/siap/ringkasan.json
```

Isi berkas pengaturan dibagi lima bagian:

- **`[dataset]`** berisi jalur berkas (dihitung dari folder `data/`), `kolom_teks`, dan `kolom_label`. Untuk berkas tanpa judul, isi `ada_judul = false` dan pakai nama `"kolom 1"`, `"kolom 2"`, dan seterusnya. Untuk XLSX, isi juga `lembar`.
- **`[label]`** memetakan label di berkas ke label aplikasi (`positif`, `netral`, `negatif`). Huruf besar dan kecil tidak dibedakan, jadi `Negative` dan `negative` sama. Label yang tidak tercantum dibuang dan dihitung, bukan ditebak.
- **`[pembagian]`** berisi perbandingan latih, validasi, dan uji (jumlahnya harus 1), serta benih acak supaya hasilnya selalu sama.
- **`[kunci_ulasan]`** menentukan kapan dua teks dianggap ulasan yang sama. `pembersihan = true` dan `kamus = "..."` berarti teks dibandingkan setelah pembersihan dan normalisasi kamus. Jika bagian ini dihapus, aturannya kembali seperti laporan 018 (huruf kecil dan spasi saja).
- **`[[lintas_domain]]`** boleh lebih dari satu. Setiap entri berisi `nama`, `berkas`, `kolom_teks`, `kolom_label`, serta `lembar` atau `ada_judul` jika perlu. Labelnya dipetakan dengan `[label]` yang sama.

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

- **Kunci ulasan.** Setiap teks diberi kunci, yaitu teks yang sudah dibersihkan dan dinormalkan dengan kamus. Ini kunci terkuat, sama dengan masukan model yang memakai kamus. Contoh karangan: `Gak BAGUS!!` dan `tidak bagus` mendapat kunci yang sama, `tidak bagus`, jadi dihitung satu ulasan. Teks yang disimpan di CSV tetap teks aslinya.
- **Kosong setelah dibersihkan**, misalnya teks yang hanya berisi angka atau emoji, dibuang.
- **Duplikat**, yaitu teks dengan kunci yang sama dan label yang sama, disimpan sekali, yaitu kemunculan pertama. Berbeda dengan aplikasi yang juga membandingkan rating dan tanggal (PRD 7.2), data latih hanya punya teks.
- **Label bertentangan**, yaitu kunci yang sama dengan label berbeda, dibuang semua kemunculannya, karena tidak diketahui label mana yang benar.
- **Pembagian** dilakukan sekali, per label, supaya perbandingan positif, netral, dan negatif di ketiga bagian sama dengan keseluruhan data. Karena kuncinya yang terkuat, model dengan kamus dan model tanpa kamus diuji pada set uji yang sama, tanpa teks yang juga ada di latih.
- **Set lintas domain** dibersihkan dengan cara yang sama. Teks yang kuncinya sama dengan salah satu teks latih juga dikeluarkan.

Jumlah baris yang dibuang dan sebaran label setiap bagian dicatat di `olahan/siap/ringkasan.json`. Hasil terakhir (23 Desember 2026):

| Berkas | Baris sumber | Dibuang | Dipakai | negatif | netral | positif |
|---|---|---|---|---|---|---|
| Multilabel (dibagi) | 21.697 | 18 kosong setelah dibersihkan, 614 duplikat, 251 label bertentangan | 20.814 | 7.614 | 7.094 | 6.106 |
| ↳ `latih.csv` | | | 16.652 | 6.092 | 5.676 | 4.884 |
| ↳ `validasi.csv` | | | 2.081 | 761 | 709 | 611 |
| ↳ `uji.csv` | | | 2.081 | 761 | 709 | 611 |
| `lintas_prdect_id.csv` | 5.400 | 159 duplikat, 19 kuncinya ada di latih | 5.222 | 2.722 | – | 2.500 |
| `lintas_edelweiss.csv` (lembar CLEAN) | 1.422 | 71 duplikat, 24 kuncinya ada di latih | 1.327 | 336 | – | 991 |

Set Edelweiss di sini (1.327) berbeda dari berkas unggahan `edelweiss.csv` yang diterima aplikasi (1.385), karena tiga hal:

- **Lembarnya berbeda.** Berkas unggahan dibuat dari lembar RAW (1.445 baris berteks, tanpa label). Set lintas domain memakai lembar CLEAN (1.422 baris berteks), satu-satunya lembar yang berlabel.
- **Isinya tidak sama.** Dari 1.362 teks unik di CLEAN (huruf kecil dan spasi dirapikan), 1.050 sama persis dengan teks di RAW, dan 312 tidak.
- **Aturan duplikatnya berbeda.** Aplikasi menganggap baris duplikat jika teks, rating, dan tanggalnya sama, sehingga 1.385 baris diterima. Jika hanya teks yang dibandingkan, RAW berisi 1.383 teks unik. Set lintas domain memakai kunci ulasan dan mengeluarkan teks yang ada di latih, sehingga dari 1.422 menjadi 1.327.

## Kapan diubah

- **Dataset baru** ditaruh di `mentah/`, lalu ditambahkan ke `SUMBER` di `profil_dataset.py` beserta nama kolom teks dan labelnya.
- **Dataset baru yang perlu dijadikan berkas unggahan** ditambahkan ke `SUMBER` di `konversi_unggahan.py`.
- **Dataset latih diganti**: ubah `pengaturan_dataset.toml` saja. Periksa dulu lisensinya di bagian [Sumber data](#sumber-data).
- **Kamus diganti atau diperbarui**: ubah `kamus` di `[kunci_ulasan]`, catat commit dan SHA-256 barunya di bagian [Kamus normalisasi](#kamus-normalisasi), lalu jalankan ulang `siapkan_data.py` dan pelatihan di `ai-service/`.
- **Aturan unggahan di PRD berubah**: ubah `BATAS_BARIS`, `BATAS_BYTE`, atau `rapikan_rating()`, lalu sesuaikan pengujiannya.

Hasil profil terakhir dan pembahasannya ada di [`docs/laporan/017-profil-dataset.md`](../docs/laporan/017-profil-dataset.md). Hasil alur data latih ada di [`docs/laporan/018-alur-data-latih.md`](../docs/laporan/018-alur-data-latih.md), dan hasil baseline sentimen di [`docs/laporan/020-baseline-sentimen.md`](../docs/laporan/020-baseline-sentimen.md).
