# 019 — Rencana Baseline Sentimen (Tahap AI-2)

Tahap ini hanya rencana. Tidak ada model yang dilatih, tidak ada package yang dipasang, dan tidak ada kode yang diubah. Bahan yang dibaca: PRD 1.7 bagian 9 dan 11 (juga 5.2, 5.6, dan 7.3 karena berkaitan), laporan 017 dan 018, serta hasil `data/skrip/siapkan_data.py` di `data/olahan/siap/`.

Semua angka di bawah berasal dari perintah yang benar-benar dijalankan pada tahap ini (lihat "Hasil pemeriksaan yang dijalankan").

---

## Bagian A — Pemeriksaan laporan 018

### A.1 Pembagian data sudah berstratifikasi

Sudah. `bagi_data()` mengelompokkan baris per label, mengacak setiap kelompok dengan benih `"17|<label>"`, lalu mengambil 10% untuk uji, 10% untuk validasi, dan sisanya untuk latih. Proporsi label di ketiga bagian hampir sama persis (dihitung dari `ringkasan.json`):

| Bagian | Jumlah | negatif | netral | positif |
|---|---|---|---|---|
| Keseluruhan | 21.376 | 7.683 (35,94%) | 7.348 (34,38%) | 6.345 (29,68%) |
| Latih | 17.102 | 6.147 (35,94%) | 5.878 (34,37%) | 5.077 (29,69%) |
| Validasi | 2.137 | 768 (35,94%) | 735 (34,39%) | 634 (29,67%) |
| Uji | 2.137 | 768 (35,94%) | 735 (34,39%) | 634 (29,67%) |

Selisih terbesar 0,02 poin persen, karena pembulatan per label. Pembagiannya tidak perlu diperbaiki. Yang perlu diperbaiki adalah kebocoran teks mirip antarbagian (lihat A.4).

### A.2 Kolom label Multilabel adalah `Sentiment`, bukan `Emotion`

`data/pengaturan_dataset.toml` berisi `kolom_teks = "content"` dan `kolom_label = "Sentiment"`. `baca_pasangan()` hanya mengambil dua kolom itu, sehingga kolom `Emotion` tidak dibaca. Hasil di `olahan/siap/` hanya berisi `positif`, `netral`, dan `negatif`, tanpa nilai emosi seperti `Happy` atau `Anger`.

Untuk memastikan kedua kolom memang berbeda, saya menghitung tabel silang dari berkas mentah:

| `Sentiment` (huruf kecil) | `Emotion` | Jumlah |
|---|---|---|
| negative | Anger | 2.697 |
| negative | Fear | 1.271 |
| negative | Sad | 3.753 |
| neutral | Neutral | 7.453 |
| positive | Happy | 6.330 |
| positive | Love | 193 |

Emosi adalah rincian dari sentimen, dan setiap emosi hanya muncul di satu sentimen. Yang dipakai adalah kolom sentimennya.

### A.3 Label dinormalisasi ke huruf kecil

Ya. Label di berkas dan kunci di `[label]` sama-sama diubah dengan `strip().lower()` sebelum dicocokkan. Enam baris berlabel `negative` (huruf kecil, lihat laporan 017) ikut terpetakan ke `negatif`, sehingga `dibuang` di `ringkasan.json` tidak memuat "label tidak dikenal". Label keluaran memakai istilah PRD (`positif`, `netral`, `negatif`). Sebaran per bagian ada di tabel A.1.

### A.4 Tidak ada kolom pengenal ulasan atau aplikasi di Multilabel

Berkas Multilabel hanya punya tiga kolom: `content`, `Sentiment`, dan `Emotion`. Tidak ada ID ulasan, nama aplikasi, atau tanggal. Akibatnya, data tidak bisa dibagi per aplikasi atau per pengulas. Satu-satunya pengenal yang tersedia adalah teks itu sendiri.

Duplikat yang sama setelah huruf kecil dan spasi dirapikan sudah dibuang di 018, sehingga tidak ada teks yang sama persis di latih dan uji. Namun model akan melihat teks yang **sudah dibersihkan**. Saya mengukur berapa teks validasi dan uji yang menjadi sama dengan teks latih setelah dibersihkan:

| Kunci pembanding | Validasi sama dengan latih | Uji sama dengan latih | Yang labelnya berbeda (validasi / uji) |
|---|---|---|---|
| Huruf kecil + spasi (aturan 018) | 0 | 0 | 0 / 0 |
| Hanya huruf a–z | 33 (1,54%) | 45 (2,11%) | 6 / 9 |
| Hanya huruf a–z + huruf berulang disingkat | 37 (1,73%) | 49 (2,29%) | 6 / 9 |

Selain itu, 1 teks validasi dan 2 teks uji menjadi kosong setelah dibersihkan, karena isinya hanya angka atau simbol.

**Usulan perbaikan.** Teks yang sama setelah dibersihkan diperlakukan sebagai satu ulasan. Dengan begitu, satu ulasan tidak terpecah ke latih dan uji.

1. Di `siapkan_data.py`, kunci duplikat diganti dengan kunci yang lebih kasar: huruf kecil, hanya huruf a–z, huruf yang berulang tiga kali atau lebih disingkat menjadi satu, lalu spasi dirapikan. Aturan "label bertentangan" memakai kunci yang sama. Teks yang kuncinya kosong dibuang dengan alasan "kosong setelah dibersihkan". Pengujiannya ditambah.
2. Di skrip pelatihan, setelah prapemrosesan lengkap (termasuk normalisasi kamus), dicek sekali lagi bahwa tidak ada teks validasi atau uji yang sama dengan teks latih. Jika ada, teks itu dikeluarkan dari validasi dan uji, lalu jumlahnya dilaporkan. Pemeriksaan ini perlu karena kamus bisa menyamakan dua teks, misalnya `gk` dan `gak` sama-sama menjadi `tidak`.

Pembagian per kelompok tetap berstratifikasi, karena setelah duplikat dibuang setiap kelompok hanya berisi satu baris.

### A.5 Status `.gitignore`

Diperiksa dengan `git check-ignore -v --no-index`:

| Jalur | Hasil |
|---|---|
| `data/skrip/siapkan_data.py` | Tidak di-ignore (akan masuk Git) |
| `data/skrip/test_siapkan_data.py` | Tidak di-ignore |
| `data/pengaturan_dataset.toml` | Tidak di-ignore |
| `data/olahan/siap/latih.csv` | Di-ignore oleh `.gitignore:9:/data/olahan/` |
| `data/olahan/siap/ringkasan.json` | Di-ignore oleh `.gitignore:9:/data/olahan/` |

Hasilnya sama dengan `git status --short -uall` yang Anda jalankan: ketiga berkas pertama tampil sebagai `??` (belum dilacak, tetapi tidak diabaikan). Folder keluaran `data/olahan/siap/` berada di bawah `data/olahan/` yang diabaikan Git.

### A.6 Kutipan teks asli dataset di laporan 018 dan README

Diperiksa dengan skrip yang mencocokkan setiap baris dari berkas berikut dengan semua teks ulasan di `data/mentah/`: `docs/laporan/018-alur-data-latih.md`, `data/README.md`, `README.md`, `data/pengaturan_dataset.toml`, `data/skrip/siapkan_data.py`, dan `data/skrip/test_siapkan_data.py`.

- **Jendela 30 dan 40 huruf:** 0 baris cocok.
- **Jendela 20 huruf:** ada yang cocok, tetapi semuanya frasa umum yang kebetulan juga muncul di ulasan, misalnya "tidak cocok dengan" dan "sampai dengan aman" dari contoh karangan.
- **Teks dalam tanda kutip atau backtick yang sama persis dengan satu ulasan:** hanya kata umum satu atau dua kata (`positif`, `mantap`, `bagus sekali`, `lumayan`, `bagus, cepat`). Kata-kata ini memang muncul sebagai ulasan pendek di dataset, tetapi bukan kutipan.

Tidak ada kutipan teks asli yang perlu diganti, jadi laporan 018 dan README tidak diubah. Laporan 019 ini juga tidak memuat teks ulasan.

---

## Bagian B — Rencana baseline

### B.0 Sifat data latih yang memengaruhi rencana

Dihitung dari `data/olahan/siap/` (21.376 teks):

| Hal | Jumlah |
|---|---|
| Teks yang mengandung huruf besar | 18.193 |
| Teks yang mengandung angka | 3.982 |
| Teks yang mengandung URL | 0 |
| Teks yang mengandung karakter non-ASCII (emoji, simbol) | 371 |
| Teks yang mengandung tanda kutip `"` | 450 |
| Panjang teks, kata (median / maksimum) | 9 / 151 |
| Teks dengan 3 kata atau kurang | 4.228 |

### B.1 TF-IDF + Logistic Regression

Sesuai PRD 9, yaitu "TF-IDF dan Logistic Regression sebagai baseline, dibandingkan dengan IndoBERT". IndoBERT dikerjakan di tahap lain.

**Parameter awal dan alasannya:**

| Bagian | Nilai | Alasan |
|---|---|---|
| `TfidfVectorizer(lowercase=False)` | Teks sudah huruf kecil dari prapemrosesan | Huruf kecil cukup dilakukan sekali, di prapemrosesan |
| `token_pattern=r"(?u)\b\w+\b"` | Kata satu huruf ikut dihitung | Pola bawaan scikit-learn membuang kata satu huruf, padahal dalam bahasa tidak baku `g` atau `y` bisa bermakna. Pola ini dipakai di kedua lengan eksperimen supaya perbandingannya adil |
| `sublinear_tf=True` | Frekuensi kata memakai 1 + log(tf) | Ulasan panjang (sampai 151 kata) tidak didominasi kata yang diulang-ulang |
| `LogisticRegression(solver="lbfgs", max_iter=2000)` | Multinomial untuk tiga kelas | Bawaan scikit-learn untuk banyak kelas. `max_iter` dinaikkan supaya tidak berhenti sebelum konvergen |
| `class_weight=None` | Tanpa pembobotan kelas | Sebaran kelas cukup seimbang (36/34/30) |
| `random_state=17` | Sama dengan benih pembagian data | Hasil bisa diulang |
| Tanpa penghapusan stopword dan tanpa stemming | — | PRD 9 tidak memintanya. Kata negasi seperti `tidak`, `bukan`, dan `jangan` sering masuk daftar stopword, padahal menentukan sentimen |

**Pencarian hyperparameter (hanya dengan data validasi):**

| Hyperparameter | Nilai yang dicoba |
|---|---|
| Fitur | kata 1-gram; kata 1–2-gram; karakter `char_wb` 2–5 |
| `min_df` | 1; 2 |
| `C` | 0,1; 0,3; 1; 3; 10 |

Ada 30 kombinasi per lengan prapemrosesan (lihat B.2), jadi 60 kali pelatihan. Setiap kombinasi dilatih pada `latih.csv` dan dinilai pada `validasi.csv`.

- **Kriteria pemilihan:** macro-F1 validasi tertinggi. Jika selisihnya kurang dari 0,001, dipilih model yang lebih sederhana (fitur kata sebelum karakter, n-gram lebih pendek, `C` lebih kecil).
- **Model akhir** dilatih ulang pada `latih.csv` saja, dengan kombinasi terpilih. Dengan begitu, model yang diuji sama persis dengan model yang dinilai di validasi.
- **Data uji dibuka sekali di akhir.** Skrip evaluasi menulis penanda `keluaran/uji_sudah_dibuka.json` (waktu dan sidik model). Jika penanda itu sudah ada, skrip menolak berjalan, kecuali diberi `--ulang "<alasan>"`. Alasan itu dicatat dan wajib ditulis di laporan.
- **Hasil pencarian** disimpan lengkap di `keluaran/pencarian_validasi.json`, termasuk kombinasi yang kalah.

### B.2 Prapemrosesan sesuai PRD 9

PRD 9 hanya menyebut "Pembersihan teks dan normalisasi kata tidak baku". Rinciannya adalah usulan saya:

**Pembersihan** (berlaku untuk kedua lengan):

1. Ubah ke huruf kecil.
2. Hapus URL dan sebutan `@nama`. Di Multilabel tidak ada URL, tetapi berkas unggahan pengguna bisa memuatnya.
3. Ganti semua karakter selain huruf a–z dengan spasi, termasuk angka, tanda baca, tanda kutip, dan emoji. Karakter non-ASCII hanya ada di 371 teks. Memanfaatkan emoji bisa jadi eksperimen terpisah nanti.
4. Huruf yang berulang tiga kali atau lebih disingkat menjadi satu huruf. Kata yang dipanjangkan, misalnya karangan `kerennn`, menjadi `keren`. Akibat sampingannya, `maaaf` menjadi `maf`. Bentuknya tetap konsisten, dan kamus bisa memperbaikinya.
5. Rapikan spasi. Teks yang menjadi kosong tidak dipakai untuk latih dan dievaluasi.

**Normalisasi kata tidak baku** (hanya di lengan B): setiap kata diganti menurut kamus `tidak_baku → baku`, misalnya `gak` menjadi `tidak`. Kata yang tidak ada di kamus dibiarkan.

**Eksperimen perbandingan:**

| Lengan | Prapemrosesan |
|---|---|
| A | Pembersihan saja |
| B | Pembersihan + normalisasi kamus |

- Keduanya memakai pembagian data, grid hyperparameter, dan benih yang sama.
- Perbandingan dilakukan **hanya di validasi**, dari model terbaik setiap lengan.
- Untuk menilai apakah selisihnya nyata, dipakai bootstrap berpasangan pada data validasi: 1.000 kali, benih 17, dengan interval 95% untuk selisih macro-F1.
- Aturan keputusan ditetapkan sekarang, sebelum ada hasil: jika interval melewati 0, normalisasi dianggap tidak terbukti membantu dan dipilih lengan A karena lebih sederhana. Jika tidak, dipilih lengan dengan macro-F1 lebih tinggi.
- Dilaporkan juga persentase kata validasi yang diubah kamus, supaya terlihat seberapa besar pengaruh kamus.

**Sumber kamus.** Saya hanya mencantumkan sumber yang halamannya benar-benar saya buka lewat GitHub API (23 Desember 2026). Berkas kamusnya belum diunduh.

| Sumber | Isi | Lisensi menurut sumber | Catatan |
|---|---|---|---|
| [haryoa/indo-collex](https://github.com/haryoa/indo-collex) — makalah "IndoCollex: A Testbed for Morphological Transformation of Indonesian Word Colloquialism", Findings of ACL-IJCNLP 2021, DOI 10.18653/v1/2021.findings-acl.280 | Folder `dict/` berisi "formal-informal phrase level Indonesian dictionary (i.e. kamus alay)" dalam format TSV. Nama berkas dan judul kolomnya tidak disebut di README | **MIT** (berkas LICENSE, "Copyright (c) 2021 Haryo Akbarianto Wibowo") | README meminta makalahnya disitasi untuk publikasi akademik. **Usulan utama** |
| [okkyibrohim/id-multi-label-hate-speech-and-abusive-language-detection](https://github.com/okkyibrohim/id-multi-label-hate-speech-and-abusive-language-detection) — Ibrohim dan Budi, ALW3 2019 | `new_kamusalay.csv`, dua kolom (kata tidak baku, kata baku) | **CC BY-NC-SA 4.0** menurut README. GitHub API tidak mencatat lisensi karena tidak ada berkas LICENSE | Nonkomersial dan *share-alike*: kamus turunannya wajib berlisensi sama. Tidak diusulkan, supaya lisensi proyek tidak ikut terikat |
| [nasalsabila/kamus-alay](https://github.com/nasalsabila/kamus-alay) — "Colloquial Indonesian Lexicon", makalah di IEEE Xplore dokumen 8629151 | `colloquial-indonesian-lexicon.csv` | **Tidak ada lisensi.** API mengembalikan `license: null`, tidak ada berkas LICENSE, dan README tidak menyebut lisensi | Tanpa lisensi, izin pakainya tidak jelas. Tidak diusulkan |

**Alternatif tanpa unduhan:** kamus kecil buatan sendiri (sekitar 100–200 pasangan kata tidak baku yang umum), ditulis tangan dan disimpan di Git, sehingga lisensinya milik proyek ini. Isinya tidak boleh diambil dari data uji atau validasi. Kelemahannya, cakupannya kecil dan pemilihan katanya subjektif.

### B.3 Metrik

Sesuai PRD 9 dan PRD 11 butir 8 ("Metrik model dihitung dari data uji terpisah"), metrik dihitung dengan `sklearn.metrics` dan `zero_division=0`:

- akurasi;
- precision, recall, dan F1 per kelas (`positif`, `netral`, `negatif`);
- macro-F1 sebagai metrik utama, karena setiap kelas sama pentingnya;
- confusion matrix 3 × 3 dengan baris = label sebenarnya dan kolom = prediksi;
- interval bootstrap 95% untuk macro-F1 uji (1.000 kali, benih 17), supaya angka tunggalnya tidak terlihat lebih pasti dari kenyataannya.

Sebagai pembanding paling bawah, dilaporkan juga skor model yang selalu menebak kelas terbanyak (`negatif`, 35,94%). Baseline TF-IDF harus jauh di atas angka itu.

### B.4 Uji lintas domain

Model akhir yang dilatih pada Multilabel (ulasan aplikasi, tiga kelas) diuji pada dua dataset dari domain lain yang hanya berlabel positif dan negatif. Data ini tidak dipakai untuk latih maupun memilih hyperparameter.

| Dataset uji | Domain | Kolom label | Setelah dibersihkan (aturan 018) | Teks yang juga ada di Multilabel |
|---|---|---|---|---|
| PRDECT-ID | Ulasan produk e-commerce | `Sentiment` | 5.288 (negatif 2.746, positif 2.542) | 23 sama persis; 58 dengan kunci kasar A.4 |
| Edelweiss, lembar `CLEAN` | Ulasan rumah sakit di Google Maps | `sentiment_label` | 1.362 (negatif 337, positif 1.025) | 26 sama persis; 45 dengan kunci kasar A.4 |

Teks yang juga ada di Multilabel dikeluarkan dari set lintas domain dengan kunci kasar, dan jumlahnya dilaporkan. Label diambil dari kolom sentimen, bukan dari rating, karena PRD 7.3 menyatakan rating tidak dipakai untuk menentukan label. Lisensi kedua dataset ini CC BY 4.0, jadi sumbernya harus disebut.

**Aturan untuk prediksi "netral".** Model bisa menebak `netral`, padahal set ini hanya punya positif dan negatif. Aturannya ditetapkan sebelum ada hasil:

1. **Metrik utama (ketat):** prediksi `netral` dihitung salah. Dilaporkan akurasi, precision, recall, dan F1 untuk positif dan negatif, macro-F1 dua kelas, serta confusion matrix 2 × 3 (baris positif/negatif, kolom positif/netral/negatif).
2. **Persentase netral:** proporsi prediksi `netral` secara keseluruhan dan per label sebenarnya. Contoh: "x% ulasan berlabel negatif ditebak netral".
3. **Metrik pendamping (paksa dua kelas):** untuk setiap teks, dibandingkan peluang `positif` dan `negatif` dari model, lalu diambil yang lebih besar. Peluang `netral` diabaikan. Ini menunjukkan seberapa baik model membedakan positif dan negatif jika pilihan netral ditiadakan.

Tidak ada ambang yang disetel pada data ini, karena data ini adalah data uji.

**Cara membaca hasilnya.** Ini **pengukuran pergeseran domain**, bukan ukuran kualitas model di produk e-commerce atau rumah sakit. Ada tiga hal yang berbeda sekaligus:

- **Kosakata dan topik:** aplikasi atau game, dibandingkan dengan barang dan pengiriman, dibandingkan dengan layanan rumah sakit.
- **Skema label:** dua kelas, dibandingkan dengan tiga kelas. Pelabel PRDECT-ID dan Edelweiss tidak punya pilihan netral, jadi ulasan yang datar terpaksa diberi label positif atau negatif. Karena itu, sebagian persentase netral mencerminkan perbedaan skema, bukan kesalahan model.
- **Sebaran kelas:** Edelweiss sekitar 75% positif, sehingga macro-F1 lebih jujur daripada akurasi.

Penurunan skor dari uji Multilabel ke set lintas domain menunjukkan seberapa jauh model bisa dipakai untuk ulasan di luar domain latihnya. Hal ini relevan karena pengguna ReviewInsight bisa mengunggah ulasan apa saja.

**Supaya nama kolom tetap di satu tempat** (lanjutan 018), set lintas domain ditulis di `data/pengaturan_dataset.toml` sebagai `[[lintas_domain]]`, berisi nama, berkas, kolom teks, kolom label, lembar, dan peta label. `siapkan_data.py` menulisnya ke `data/olahan/siap/lintas_<nama>.csv` dengan kolom `teks,label`, tanpa dibagi.

### B.5 Lingkungan

| Hal | Rencana |
|---|---|
| Python | 3.12.3 (yang terpasang). Saya sudah mencoba membuat virtual environment kosong di scratchpad dengan `python3 -m venv`, dan berhasil tanpa sudo (pip 24.0). Venv percobaan itu sudah dihapus |
| Virtual environment | `ai-service/.venv/`, di-ignore Git |
| Package | Hanya `scikit-learn`. pip otomatis memasang dependensinya (`numpy`, `scipy`, `joblib`, `threadpoolctl`). Tanpa `torch`, `transformers`, dan `pandas`, karena CSV cukup dibaca dengan modul `csv` bawaan |
| `requirements.txt` | Dibuat dari `pip freeze` **setelah** pemasangan, jadi isinya versi yang benar-benar terpasang. Versinya belum ditulis di sini karena belum dipasang |
| Pemasangan | `pip install scikit-learn` mengunduh dari PyPI, jadi butuh internet dan persetujuan Anda |
| Model hasil latih | `ai-service/keluaran/model_baseline.joblib`, di-ignore Git. Berkas `joblib` dapat menjalankan kode saat dibuka, jadi hanya berkas buatan sendiri yang boleh dimuat |
| Tambahan `.gitignore` | `/ai-service/.venv/` dan `/ai-service/keluaran/` |
| Docker | Belum. Cara layanan AI digabung ke FastAPI dan Docker Compose diputuskan di Iterasi 3 (PRD 5.2 dan 5.6) |

### B.6 Struktur berkas yang direncanakan

Semua nama berkas dan komentar berbahasa Indonesia. Setiap berkas punya komentar pembuka, dan setiap fungsi punya docstring.

```text
ai-service/
├── README.md                  penjelasan layanan AI untuk pemula: alur, cara menjalankan, isi folder
├── requirements.txt           hasil pip freeze
├── prapemrosesan.py           pembersihan dan normalisasi (lengan A dan B)
├── latih_baseline.py          pencarian hyperparameter di validasi, simpan model akhir
├── evaluasi_baseline.py       buka data uji sekali, lalu uji lintas domain
├── kamus/
│   ├── README.md              sumber, lisensi, dan cara memperbarui kamus
│   └── (berkas kamus)         tergantung keputusan sumber kamus
├── test/
│   ├── README.md
│   ├── test_prapemrosesan.py
│   ├── test_latih_baseline.py   memakai data karangan kecil, bukan dataset
│   └── test_evaluasi_baseline.py   aturan netral, penanda uji sekali
├── .venv/                     (di-ignore)
└── keluaran/                  (di-ignore) model, pencarian_validasi.json, metrik_uji.json, lintas_domain.json
```

Skrip di `ai-service/` hanya membaca `data/olahan/siap/*.csv` yang berkolom `teks,label`. Skrip itu tidak menyebut nama kolom dataset mana pun.

Perubahan di luar `ai-service/`:

- `data/skrip/siapkan_data.py` dan pengujiannya: kunci duplikat kasar (A.4), alasan "kosong setelah dibersihkan", dan `[[lintas_domain]]` (B.4);
- `data/pengaturan_dataset.toml`: entri lintas domain PRDECT-ID dan Edelweiss CLEAN;
- `.gitignore`: dua baris di B.5;
- `data/README.md` dan `README.md`: diperbarui;
- laporan hasil: `docs/laporan/020-baseline-sentimen.md`.

Pengujian memakai `unittest` bawaan, seperti di `data/skrip/`.

---

## Hal yang tidak cocok dengan PRD atau perlu diputuskan

| Hal | Keterangan |
|---|---|
| Rincian prapemrosesan | PRD 9 hanya menyebut "pembersihan" dan "normalisasi kata tidak baku". Langkah di B.2 adalah usulan saya |
| Lisensi Multilabel | PRD 9 menyatakan "Dataset dan model final ditetapkan setelah pemeriksaan sumber, lisensi, dan hasil eksperimen". Lisensi data Multilabel belum dipastikan, dan artikelnya menyebut riset nirlaba (laporan 018). Baseline ini adalah eksperimen. Model ini belum bisa menjadi model final sampai lisensinya jelas |
| Kamus normalisasi | Harus dipilih: unduh kamus IndoCollex (MIT) atau tulis kamus kecil sendiri |
| Perbandingan dengan IndoBERT | Diminta PRD 9, tetapi butuh `torch` dan `transformers`. Ditunda sesuai permintaan |

## Yang dikerjakan pada tahap ini

- Membaca PRD 1.7 bagian 5.2, 5.6, 7.3, 9, dan 11, serta laporan 017 dan 018.
- Memeriksa enam butir Bagian A dengan perintah dan skrip sementara. Skrip itu tidak disimpan di repository.
- Membaca halaman GitHub API ketiga sumber kamus, tanpa mengunduh berkas kamus.
- Mencoba membuat virtual environment kosong di scratchpad, lalu menghapusnya.
- Menulis laporan ini.

## File yang dibuat atau diubah

| File | Perubahan |
|---|---|
| `docs/laporan/019-rencana-baseline.md` | Baru (laporan ini) |

Tidak ada berkas lain yang berubah.

## Cara menjalankan

Belum ada yang dijalankan, karena tahap ini hanya rencana. Perintah yang direncanakan untuk Tahap AI-2 setelah disetujui, dari root project:

```bash
python3 -m venv ai-service/.venv
ai-service/.venv/bin/pip install scikit-learn
ai-service/.venv/bin/pip freeze > ai-service/requirements.txt
python3 data/skrip/siapkan_data.py
ai-service/.venv/bin/python ai-service/latih_baseline.py
ai-service/.venv/bin/python ai-service/evaluasi_baseline.py
ai-service/.venv/bin/python -m unittest discover -s ai-service/test
```

## Hasil pemeriksaan yang dijalankan

- `git check-ignore -v --no-index` untuk lima jalur di A.5. Hanya berkas di `data/olahan/` yang di-ignore.
- Proporsi label per bagian dari `ringkasan.json`, ditampilkan di tabel A.1.
- Tabel silang `Sentiment` × `Emotion` dari berkas mentah Multilabel (A.2).
- Kebocoran setelah pembersihan dengan tiga jenis kunci (A.4).
- Pencarian kutipan dengan jendela 20, 30, dan 40 huruf serta teks utuh dalam tanda kutip (A.6).
- Sifat teks latih (B.0), serta ukuran dan irisan set lintas domain (B.4), dengan fungsi `siapkan_data.py` yang sudah ada.
- `python3 -m venv` di scratchpad berhasil dan pip 24.0 tersedia. Venv itu sudah dihapus.
- Tidak ada pengujian kode baru, karena belum ada kode baru.

## Kendala

- Kamus normalisasi berlisensi jelas (IndoCollex, MIT) baru bisa dipakai jika berkasnya diunduh. Nama berkas di folder `dict/` dan format kolomnya baru bisa dipastikan saat itu.
- Memasang `scikit-learn` butuh akses internet ke PyPI.
- Multilabel tidak punya pengenal ulasan atau aplikasi, jadi pembagian per kelompok hanya bisa berdasarkan teks.

## Langkah berikutnya

Menunggu persetujuan untuk Tahap AI-2. Ada empat keputusan:

1. Apakah rencana Bagian B (grid, aturan pemilihan, aturan netral, dan data uji dibuka sekali) disetujui?
2. Apakah `scikit-learn` beserta dependensinya boleh dipasang dari PyPI ke `ai-service/.venv/`?
3. Kamus normalisasi memakai yang mana: unduh kamus IndoCollex (MIT, disimpan di folder yang di-ignore dan sumbernya disitasi), atau kamus kecil buatan sendiri yang masuk Git?
4. Apakah perubahan `siapkan_data.py` (kunci duplikat kasar dan `[[lintas_domain]]`) boleh dikerjakan dalam tahap yang sama?
