# 021 — Rencana IndoBERT (Tahap AI-3)

Tahap ini hanya rencana. Tidak ada model yang dilatih, dan `torch` maupun `transformers` tidak dipasang. Bahan yang dibaca adalah PRD 1.7 bagian 9 dan 11 serta laporan 018–020. Yang dijalankan pada tahap ini hanya:

- satu perhitungan metrik pada **data validasi**;
- pengukuran kecepatan baseline yang sudah ada;
- pembacaan halaman resmi (Mendeley, scikit-learn, Hugging Face).

Data uji tidak dibuka lagi. `ai-service/keluaran/uji_sudah_dibuka.json` tetap berisi satu catatan.

**Kendala perangkat.** Laptop pengguna memakai AMD Ryzen 3 3250U (2 inti, 4 thread, `nproc` = 4), dengan RAM 16 GB. Dari WSL, RAM yang terlihat 6,7 GB. Laptop ini tidak punya GPU CUDA. Karena itu, pelatihan dilakukan di Google Colab dengan GPU, sedangkan evaluasi tetap di laptop memakai `ai-service/metrik.py`.

---

## Bagian A — Tindak lanjut laporan 020

### A.1 Pembanding adil untuk angka lintas domain: validasi positif dan negatif

Model baseline yang sama (lengan A, SHA-256 `14d55ddd…792c9`) dinilai pada **data validasi Multilabel yang hanya berisi positif dan negatif**: 1.372 teks, yaitu 761 negatif dan 611 positif. Aturannya sama dengan set lintas domain (`metrik_lintas_domain`). Skrip sementaranya ada di scratchpad dan hanya membaca `validasi.csv`.

| | Validasi Multilabel (pos/neg) | PRDECT-ID | Edelweiss CLEAN |
|---|---|---|---|
| Jumlah (negatif / positif) | 1.372 (761 / 611) | 5.222 (2.722 / 2.500) | 1.327 (336 / 991) |
| Ketat: akurasi | 0,7974 | 0,7143 | 0,6850 |
| Ketat: recall negatif / positif | 0,8147 / 0,7758 | 0,8508 / 0,5656 | 0,8155 / 0,6408 |
| Ditebak netral: keseluruhan | 16,62% | 19,92% | 23,21% |
| Ditebak netral: pada negatif / positif | 15,51% / 18,00% | 13,08% / 27,36% | 12,20% / 26,94% |
| **Paksa dua kelas: macro-F1** | **0,9253** (interval 95%: 0,9111–0,9398) | **0,8516** | **0,8049** |
| Paksa dua kelas: akurasi | 0,9264 | 0,8550 | 0,8335 |

Cara membaca:

- Dibandingkan dengan domain asalnya, macro-F1 paksa dua kelas turun **7,4 poin** di PRDECT-ID dan **12,0 poin** di Edelweiss. Inilah ukuran pergeseran domain yang lebih adil daripada membandingkan dengan macro-F1 tiga kelas.
- Di domain asalnya pun, 16,6% ulasan positif atau negatif ditebak netral. Jadi sebagian besar persentase netral di set lintas domain bukan akibat pergeseran domain. Yang memang berbeda adalah ulasan **positif**: 27% di PRDECT-ID dan Edelweiss ditebak netral, dibandingkan 18% di validasi.
- Angka validasi sedikit terlalu baik, karena model dan hyperparameter dipilih memakai data validasi ini.
- Untuk set lintas domain belum ada interval bootstrap, karena saya tidak membuka ulang set uji. Rencana di B.6 menambahkannya.

### A.2 Asal label lembar CLEAN Edelweiss

Sumber yang dibaca adalah API Mendeley (`https://data.mendeley.com/public-api/datasets/6r3m2r8m65`, HTTP 200). Halaman lain tidak dipakai karena API sudah menjawab.

- **Deskripsi tidak menyatakan siapa atau apa yang membuat label, dan tidak menyebut apakah label diturunkan dari rating.** Kalimat yang relevan, dikutip apa adanya:
  - tentang CLEAN: "This file is the refined and annotated version optimized for Natural Language Processing (NLP)."
  - "Characteristics: The text has been cleaned to remove noise and labeled as "positive" or "negative.""
  - Rating hanya disebut untuk RAW: "Content: Includes the hospital title, URL, star ratings (1-5), reviewer names, and the authentic text of the reviews."
- Kontributornya Saverio Arsapermana dan Mulyani Karmagatri (Bina Nusantara University). Lisensinya CC BY 4.0, diterbitkan 29 Januari 2026, dan tidak ada artikel terkait.
- Kesimpulannya: dari deskripsi, asal label **tidak dinyatakan**. Saya tidak menyimpulkan bahwa label dibuat manual.

Sebagai data pendukung, bukan kesimpulan tentang cara pelabelan, berikut tabel label dibandingkan rating dari profil 017:

| Label | ★1 | ★2 | ★3 | ★4 | ★5 |
|---|---|---|---|---|---|
| `negative` / `Negative` | 192 | 56 | 32 | 16 | 41 |
| `positive` / `Positive` | 20 | 8 | 15 | 40 | 1.002 |

Tidak ada ambang rating yang menghasilkan label ini. Contohnya, 41 ulasan bintang 5 berlabel negatif, dan 20 ulasan bintang 1 berlabel positif. Artinya, label **bukan aturan ambang rating yang sederhana**. Tabel ini tidak bisa menunjukkan apakah label dibuat manusia, model, atau kamus sentimen.

Temuan tambahan: deskripsi menyebut dua berkas CSV (RAW dan CLEAN), tetapi daftar berkas di API hanya berisi satu berkas, `Edelweiss Hospital Google Maps Reviews .xlsx` (369.912 byte). Ukurannya sama persis dengan berkas lokal. Fakta ini sudah ditulis di tabel Sumber data pada `data/README.md`.

### A.3 Pembagian data bergantung pada kamus

Sudah dicatat di `data/README.md` bagian "Kamus normalisasi" dengan judul **"Pembagian data bergantung pada kamus ini"**. Isinya:

- kunci ulasan memakai kamus, sehingga isi latih, validasi, uji, dan lintas domain bergantung pada berkas kamus yang lisensinya belum pasti;
- jika kamus harus dilepas atau diganti, data dibagi ulang dan semua model dilatih dan dinilai ulang;
- pembagian yang sama persis hanya bisa didapat dengan commit dan SHA-256 kamus yang sama.

Ini juga berlaku untuk IndoBERT. Walaupun IndoBERT tidak memakai kamus sebagai masukan, data latih dan ujinya ditentukan oleh kunci tersebut.

### A.4 Verifikasi perubahan parameter `C` di scikit-learn 1.10

Klaim di laporan 020 **benar**. Sumbernya catatan rilis resmi <https://scikit-learn.org/stable/whats_new/v1.10.html> (PR #32042):

> "The parameters `C` of `linear_model.LogisticRegression` and `Cs` of `linear_model.LogisticRegressionCV` are deprecated and will be removed in version 1.14. There are new parameters `alpha` and `alphas` instead with the following relationship:" … "for `LogisticRegression`: `alpha = 1/C`" … "This means that the defaults result in the same models as before (up to floating-point precision)."

Halaman API `LogisticRegression` (<https://scikit-learn.org/stable/modules/generated/sklearn.linear_model.LogisticRegression.html>) menyebut: "Deprecated since version 1.10: `C` was deprecated in version 1.10 and will be removed in 1.14. Use `alpha` instead."

Catatan rilis yang sama juga menjelaskan perubahan kedua di laporan 020 (PR #34190): "The default value of the `average` parameter of `metrics.precision_recall_fscore_support` will change from `None` to `"binary"` in version 1.12." `metrik.py` sudah memakai `average=None` secara eksplisit.

Hal lain di rilis 1.10 yang perlu diingat: `solver` bawaan kini `"auto"`. Halaman API menulis bahwa pilihan ini "may change without a deprecation warning". Karena itu, `latih_baseline.py` sudah menyetel `solver="lbfgs"` secara eksplisit.

---

## Bagian B — Rencana IndoBERT

### B.1 Model yang diusulkan

Semua data di bawah berasal dari halaman resmi model di Hugging Face, yang dibaca lewat API dan berkas mentahnya (`config.json`, `tokenizer_config.json`, `README.md`, `vocab.txt`) pada 23 Desember 2026. Hanya `vocab.txt` (sekitar 230 KB) yang diambil untuk diperiksa. Bobot model tidak diunduh.

| | `indobenchmark/indobert-base-p1` | `indobenchmark/indobert-lite-base-p1` | `indolem/indobert-base-uncased` |
|---|---|---|---|
| Commit (dikunci saat dipakai) | `c2cd0b51ddce6580eb35263b39b0a1e5fb0a39e2` | `5b3f705b18a164b7917e4a94e8ed2cdbdbb8b639` | `7ccb3cd0f5b08ffbaa465aade22328e8600e23eb` |
| Lisensi di halaman model | MIT (`license: mit`) | MIT | MIT |
| Ukuran | 124,5 juta parameter (tabel di kartu model). `pytorch_model.bin` 497.810.400 byte | 11,7 juta parameter (tabel di kartu model). `pytorch_model.bin` 46.739.879 byte | Jumlah parameter **tidak dinyatakan** di kartu model. `pytorch_model.bin` 444.780.374 byte |
| Arsitektur (`config.json`) | BERT, 12 lapis, hidden 768, posisi maksimum 512 | ALBERT, 12 lapis dengan bobot berbagi, embedding 128, hidden 768, posisi maksimum 512 | BERT, 12 lapis, hidden 768, posisi maksimum 512, `vocab_size` 31.923 |
| Tokenizer | `BertTokenizer` (contoh di kartu model). `vocab.txt` 30.521 baris | `BertTokenizer` (contoh di kartu model). `vocab.txt` 29.999 baris | `AutoTokenizer` (contoh di kartu model). `vocab.txt` 31.923 baris |
| Huruf kecil | Ya. Judul kartu: "IndoBERT Base Model (phase1 - uncased)". `tokenizer_config.json` berisi `{}`, jadi pengaturan huruf kecil tidak tertulis di berkas. `vocab.txt` tidak memuat token berhuruf besar | Ya. Judul kartu: "(phase1 - uncased)". `tokenizer_config.json` berisi `{}`. `vocab.txt` tidak memuat token berhuruf besar | Ya. `tokenizer_config.json`: `{"do_lower_case": true}`. `vocab.txt` tidak memuat token berhuruf besar |
| Data praltih (kartu model) | Indo4B (23,43 GB teks) | Indo4B (23,43 GB teks) | Wikipedia, berita (Kompas, Tempo, Liputan6), dan korpus web Indonesia, lebih dari 220 juta kata |
| Catatan | Nama yang dipakai PRD ("IndoBERT") | Paling kecil, jadi calon terkuat untuk inferensi di CPU | Kartu model menulis "tested with transformers==3.5.1", jadi kecocokannya dengan versi baru perlu dicek di langkah 0 skrip Colab |

- **Diperiksa, tetapi tidak diusulkan:** `cahya/bert-base-indonesian-522M`. Lisensinya MIT dan *uncased*, tetapi menurut kartunya hanya dilatih dengan Wikipedia (522 MB). Data ulasan kita banyak memakai bahasa tidak baku.
- **Bobot dalam format pickle.** Ketiga repository hanya menyediakan bobot `pytorch_model.bin` (format pickle) dan belum menyediakan `safetensors`. Karena itu, model diunduh dengan `revision=<commit>` di atas. Setelah dilatih, model disimpan ulang dalam format `safetensors`.
- **Huruf kecil dibuat eksplisit.** Karena IndoBenchmark tidak menulis `do_lower_case` di berkasnya, skrip akan memanggil `teks.lower()` sendiri dan memeriksa persentase token `[UNK]` di data latih. Dengan begitu, hasilnya tidak bergantung pada nilai bawaan pustaka.
- **Lisensi lain.** Lisensi MIT di atas adalah yang tercantum di halaman model. Lisensi data praltihnya (Indo4B dan korpus IndoLEM) belum diperiksa.

### B.2 Rencana pelatihan

**Data.** Dipakai `latih.csv`, `validasi.csv`, dan `uji.csv` yang sama persis dengan baseline (hasil `siapkan_data.py`). SHA-256 setiap berkas dicatat dan dicocokkan di Colab. Masukan model adalah **teks asli dalam huruf kecil**, tanpa pembersihan lengan A/B dan tanpa kamus. Alasannya:

- BERT dilatih dengan teks alami, termasuk tanda baca.
- IndoBERT memakai tokenizer subkata sendiri.
- Kebocoran tetap tercegah, karena pembagian data memakai kunci terkuat.

**Benih.** 17 untuk Python, NumPy, dan PyTorch, lewat `transformers.set_seed(17)`. Hasil di GPU bisa sedikit berbeda antarjalankan walaupun benihnya sama. Jika waktu cukup, kombinasi terpilih diulang dengan benih 18 dan 19 untuk melihat sebarannya. Pengulangan ini dilaporkan, tetapi tidak dipakai untuk memilih.

**Panjang maksimum token.** Ditentukan di langkah 0 skrip Colab, dari data latih, **untuk setiap tokenizer**: dipilih nilai terkecil dari {64, 96, 128, 160, 192, 256} yang memuat penuh sedikitnya 95% teks latih. Persentase teks yang terpotong dicatat. Sebagai gambaran, panjang teks latih dalam **kata** adalah median 9, p95 51, p99 76, dan maksimum 151. Jumlah token biasanya lebih besar dari jumlah kata, jadi angka pastinya baru diketahui di Colab.

**Hyperparameter awal:**

| Hal | Nilai | Alasan |
|---|---|---|
| Laju belajar | {2e-5, 3e-5, 5e-5} | Makalah BERT (Devlin et al., 2019, arXiv:1810.04805), Lampiran A.3 "Fine-tuning Procedure": "Learning rate (Adam): 5e-5, 3e-5, 2e-5" |
| Ukuran batch | 32, turun ke 16 jika memori GPU kurang | Lampiran yang sama: "Batch size: 16, 32" |
| Epoch | Maksimum 4. Validasi dinilai di setiap akhir epoch, dan **epoch terbaik** disimpan | Lampiran yang sama: "Number of epochs: 2, 3, 4". Karena epoch 2, 3, dan 4 dinilai di validasi, ketiga nilai itu ikut tercoba dalam satu jalankan |
| Optimizer | AdamW, *weight decay* 0,01, *warmup* linear 10% lalu turun linear, *gradient clipping* 1,0 | *Weight decay* 0,01 dan *warmup* lalu turun linear dipakai makalah BERT saat **praltih** (Lampiran A.2). Lampiran A.3 menyebut bahwa hyperparameter lain saat fine-tuning sama dengan praltih. Angka 10% untuk *warmup* dan *clipping* 1,0 adalah pilihan saya, bukan dari makalah |
| Presisi | fp16 (`torch.autocast`) di GPU | Lebih cepat dan hemat memori di Colab |
| Loss | *Cross-entropy* tanpa bobot kelas | Kelas cukup seimbang (36/34/30), sama seperti baseline |

Total ada **3 model × 3 laju belajar = 9 jalankan**. Setiap model mendapat langkah 0 sendiri untuk panjang token.

**Pemilihan (validasi saja):**

1. Dalam setiap jalankan, dipilih epoch dengan macro-F1 validasi tertinggi.
2. Dari 9 jalankan, dipilih macro-F1 validasi tertinggi. Jika selisihnya kurang dari 0,001, dipilih model yang lebih kecil (lite, lalu base), kemudian laju belajar yang lebih kecil.
3. **Data uji dibuka sekali**, setelah pilihan dikunci. Teks uji baru dikirim ke Colab pada tahap akhir dan **tanpa label** (lihat B.3), jadi Colab tidak bisa menghitung metrik uji. Metrik uji dihitung sekali di laptop dengan penanda pembukaan seperti di baseline.

### B.3 Skrip untuk Colab dan alur data

Berkas yang direncanakan (semua berkomentar bahasa Indonesia):

```text
ai-service/indobert/
├── README.md                   alur Colab–laptop untuk pemula
├── buat_paket_colab.py         (laptop) mengemas data + manifest SHA-256 ke keluaran/indobert/
├── latih_indobert_colab.py     (Colab) langkah 0, pelatihan 9 jalankan, prediksi
├── evaluasi_prediksi.py        (laptop) menghitung metrik dari berkas prediksi dengan metrik.py
└── ukur_kecepatan_cpu.py       (laptop) pengukuran kecepatan inferensi di CPU
ai-service/test/test_indobert_*.py   pengujian bagian yang tidak butuh torch (paket, pembacaan prediksi, evaluasi)
```

`latih_indobert_colab.py` memakai *loop* PyTorch biasa dengan `AdamW` dan `get_linear_schedule_with_warmup`, bukan `Trainer`. Alasannya, alurnya lebih mudah dibaca pemula dan tidak butuh package tambahan seperti `accelerate`.

**Bentuk berkas prediksi**, satu untuk setiap set:

```text
prediksi_validasi.csv, prediksi_uji.csv, prediksi_lintas_prdect_id.csv, prediksi_lintas_edelweiss.csv
nomor,p_negatif,p_netral,p_positif
1,0.0123,0.1031,0.8846
...
```

- `nomor` adalah urutan baris di CSV sumber, mulai dari 1. Kolom peluang berurutan seperti `metrik.LABEL`.
- Teks dan label tidak ikut ditulis, supaya berkas hasil tidak memuat data ulasan.
- `metadata.json` mencatat:
  - model dan commit-nya, hyperparameter, panjang maksimum, dan epoch terbaik;
  - SHA-256 setiap berkas masukan;
  - versi `torch`, `transformers`, dan `tokenizers`, nama GPU, durasi, dan benih;
  - skor validasi setiap epoch dan setiap jalankan.

Di laptop, `evaluasi_prediksi.py` mencocokkan SHA-256 dan jumlah baris, lalu mengambil tebakan dari peluang terbesar. Metriknya dihitung dengan `metrik_klasifikasi`, `metrik_lintas_domain` (aturan netral yang sama: ketat, persen netral, paksa dua kelas), dan `bootstrap_macro_f1` dari `metrik.py`. Dengan begitu, angka IndoBERT dan baseline dihitung dengan kode yang sama.

**Membawa data ke Colab dan kembali, tanpa data masuk Git:**

1. **Tahap pemilihan.**
   - Di laptop: `buat_paket_colab.py --tahap pemilihan` membuat `ai-service/keluaran/indobert/paket_pemilihan.zip`. Isinya `latih.csv`, `validasi.csv`, `metrik.py`, `latih_indobert_colab.py`, dan `manifest.json` (SHA-256). Folder `keluaran/` diabaikan Git.
   - Pengguna mengunggah zip itu ke folder **pribadi** di Google Drive (`MyDrive/reviewinsight/`, tidak dibagikan), lalu di Colab menjalankan `drive.mount()`, mengekstrak, dan menjalankan skrip.
   - Checkpoint epoch terbaik disimpan di Drive, supaya tidak hilang saat sesi Colab terputus. Jalankan yang sudah selesai dilewati saat skrip dijalankan ulang.
2. **Mengunci pilihan.** Di laptop, prediksi validasi dihitung dengan `evaluasi_prediksi.py`. Hasilnya harus sama dengan skor Colab. Setelah itu, jalankan terpilih ditulis di laporan.
3. **Tahap akhir.**
   - `buat_paket_colab.py --tahap akhir` membuat `paket_akhir.zip` berisi **kolom teks saja** dari `uji.csv`, `lintas_prdect_id.csv`, dan `lintas_edelweiss.csv`, beserta manifest-nya.
   - Di Colab, `latih_indobert_colab.py --tahap akhir --jalankan <id>` menebak dengan checkpoint terpilih, lalu membuat `hasil_akhir.zip` berisi berkas prediksi dan `metadata.json`.
4. **Kembali ke laptop.**
   - Zip hasil diunduh ke `ai-service/keluaran/indobert/hasil/`, yang diabaikan Git.
   - Model terpilih (`safetensors`, sekitar 500 MB untuk base atau sekitar 47 MB untuk lite) diunduh ke `ai-service/keluaran/indobert/model/` untuk pengukuran CPU.
   - Setelah selesai, berkas data di Drive dihapus.

Catatan data: Multilabel (lisensi belum dipastikan, menurut artikelnya untuk riset nirlaba) akan **disimpan sementara di Google Drive pribadi** Anda. Data tidak dibagikan, tetapi tetap berpindah ke layanan pihak ketiga. Itu keputusan Anda (pertanyaan 3 di bawah).

### B.4 Pengukuran kecepatan inferensi di CPU

**Tujuan.** Mengetahui apakah model bisa memproses satu unggahan maksimum, yaitu **5.000 baris** (PRD 7.2), di laptop ini dalam waktu wajar. PRD hanya menyebut "Analisis berjalan di latar belakang" (bagian 10) dan tidak memberi angka waktu.

`ukur_kecepatan_cpu.py` berjalan di laptop, di venv terpisah (B.5):

- **Masukan:** 5.000 teks pertama dari `latih.csv`, bukan uji, dalam huruf kecil seperti saat pelatihan.
- **Pengaturan:** `torch.set_num_threads(4)`, `model.eval()`, dan `torch.inference_mode()`. Teks diurutkan menurut panjang, lalu setiap batch dipotong ke panjang terpanjang di batch itu (*dynamic padding*).
- **Variasi:** ukuran batch {16, 32, 64}. Ada dua mode:
  - (a) fp32;
  - (b) kuantisasi dinamis int8 (`torch.ao.quantization.quantize_dynamic` pada lapisan `Linear`). Jika mode ini dipakai, macro-F1-nya dihitung ulang **di validasi** untuk melihat penurunannya.
- **Pengulangan:** satu kali pemanasan, lalu 3 kali pengukuran. Yang dilaporkan median dan rentangnya.
- **Yang dicatat:** waktu memuat model, waktu tokenisasi, waktu inferensi, total, baris per detik, RAM puncak (`resource.getrusage`), versi pustaka, dan model CPU.
- **Pembanding**, sudah diukur hari ini di laptop yang sama: baseline TF-IDF memproses 5.000 teks latih (prapemrosesan dan prediksi) dalam **median 7,05 detik** (tiga kali: 7,05; 5,28; 14,63 detik), dengan waktu muat 1,14 detik dan RAM puncak 162 MB. Rentangnya lebar karena laptop sedang dipakai proses lain. Itu sebabnya IndoBERT juga diukur 3 kali dan dicatat rentangnya.
- **Usulan ambang**, perlu keputusan Anda: **5.000 baris paling lama 10 menit dan RAM puncak paling banyak 3 GB** di laptop ini. Angka ini usulan saya, bukan dari PRD. Server backend nanti (Docker) bisa lebih cepat atau lebih lambat, jadi pengukurannya perlu diulang di sana di Iterasi 5.

### B.5 Dependensi

- **Baseline:** tetap memakai `ai-service/requirements.txt` dan `.venv/`, tanpa perubahan. `evaluasi_prediksi.py` cukup berjalan di venv ini, karena hanya butuh scikit-learn dan NumPy.
- **IndoBERT di laptop**, hanya untuk pengukuran CPU:
  - venv terpisah `ai-service/.venv-indobert/` dengan `torch` versi CPU (dari indeks `https://download.pytorch.org/whl/cpu`) dan `transformers`;
  - `ai-service/requirements-indobert-cpu.txt` dibuat dari `pip freeze` setelah pemasangan;
  - `.gitignore` ditambah `/ai-service/.venv-indobert/`.
- **IndoBERT di Colab:** Colab sudah menyediakan `torch` dengan CUDA. Skrip memasang `transformers` bila belum ada, lalu menulis `pip freeze` Colab ke `requirements-indobert-colab.txt` di dalam zip hasil. Berkas itu disalin ke `ai-service/` supaya versi Colab tercatat.
- **Versi** tidak ditulis di sini karena belum dipasang. Versi baru dicatat dari `pip freeze`.

### B.6 Perbandingan akhir dengan baseline

Metrik yang dipakai sama dengan baseline (PRD 9): akurasi, precision, recall, macro-F1, dan confusion matrix, semuanya dari `metrik.py`. Bootstrap yang dipakai adalah **bootstrap berpasangan** 1.000 kali dengan benih 17.

**Aturan keputusan, ditulis sebelum ada hasil:**

1. **IndoBERT dibandingkan dengan baseline di validasi.** Selisih macro-F1 (IndoBERT − baseline) dihitung dengan bootstrap berpasangan pada 2.081 teks validasi. IndoBERT dinyatakan **lebih baik** hanya jika seluruh interval 95% di atas nol. Prediksi baseline per baris di validasi dihitung ulang dari model tersimpan. Ini boleh, karena validasi bukan data uji.
2. **IndoBERT dipakai untuk backend** hanya jika ketiga syarat ini terpenuhi:
   - (a) butir 1 terpenuhi;
   - (b) lolos ambang CPU di B.4, dalam mode fp32 atau int8 yang penurunan macro-F1 validasinya kurang dari 0,01;
   - (c) lisensi model mengizinkan.

   Jika satu saja tidak terpenuhi, baseline tetap dipakai untuk backend, dan IndoBERT dilaporkan sebagai pembanding seperti yang diminta PRD 9.
3. **Data uji dibuka sekali untuk keduanya**, setelah butir 1 dan 2 diputuskan. Yang dilaporkan:
   - metrik dan interval 95% macro-F1 setiap model;
   - selisih berpasangan di uji;
   - metrik lintas domain (ketat, persen netral, paksa dua kelas) dengan interval bootstrap untuk keduanya.

   Prediksi baseline per baris di uji tidak tersimpan dari laporan 020. Untuk itu, `evaluasi_baseline.py` dijalankan **satu kali lagi** dengan `--ulang "perbandingan berpasangan dengan IndoBERT sesuai laporan 021"`. Pembukaan ini akan tercatat sebagai pembukaan kedua. Hasil uji **tidak mengubah** keputusan di butir 2, hanya dilaporkan.
4. Catatan kejujuran: skor validasi kedua model sama-sama terlalu baik, karena keduanya dipilih memakai validasi. Karena itu, keputusan memakai interval, bukan selisih angka tunggal.

---

## Hal yang tidak cocok dengan PRD atau perlu diputuskan

| Hal | Keterangan |
|---|---|
| Ambang waktu dan RAM | PRD tidak memberi angka. Usulan saya: 10 menit dan 3 GB untuk 5.000 baris |
| Model untuk backend | PRD 9 hanya meminta perbandingan. Aturan di B.6 adalah usulan saya |
| Lisensi | Model berlisensi MIT menurut halaman modelnya. Data Multilabel dan kamus IndoCollex masih belum pasti, sehingga model apa pun dari tahap ini tetap eksperimen (PRD 9: "Dataset dan model final ditetapkan setelah pemeriksaan sumber, lisensi, dan hasil eksperimen") |
| Membuka uji baseline lagi | Satu pembukaan tercatat dengan alasan, untuk perbandingan berpasangan |

## File yang dibuat atau diubah

| File | Perubahan |
|---|---|
| `docs/laporan/021-rencana-indobert.md` | Baru (laporan ini) |
| `data/README.md` | Catatan "Pembagian data bergantung pada kamus ini", serta fakta API Mendeley untuk Edelweiss (satu berkas XLSX, ukurannya sama dengan berkas lokal, asal label tidak dinyatakan) |

Kode tidak diubah. Skrip sementara untuk A.1 dan pengukuran baseline ada di scratchpad dan tidak masuk repository.

## Cara menjalankan

Belum ada yang perlu dijalankan, karena ini rencana. Perintah untuk Tahap AI-3 setelah disetujui ada di B.3 dan B.5.

## Hasil pemeriksaan yang dijalankan

- **A.1:** metrik pada 1.372 teks validasi positif dan negatif dengan model `model_baseline.joblib`. Hanya `validasi.csv` yang dibaca, dan penanda uji tetap berisi satu pembukaan.
- **A.2:** API Mendeley dibaca oleh agen web-fetch (HTTP 200).
- **A.4:** catatan rilis dan halaman API scikit-learn dibaca oleh agen web-fetch. Kutipan di atas diambil apa adanya dari halaman itu.
- **B.1:** metadata API Hugging Face (`?blobs=true`), `config.json`, `tokenizer_config.json`, `special_tokens_map.json`, `README.md`, dan `vocab.txt` keempat model diambil dengan `curl`. Token berhuruf besar di vocab dihitung: 0 untuk keempat model.
- **B.2:** rentang hyperparameter dicocokkan dengan teks Lampiran A.3 dan A.2 makalah BERT. PDF dari arxiv.org/pdf/1810.04805 diekstrak secara lokal karena agen web-fetch tidak bisa membaca teks PDF.
- **B.4:** kecepatan baseline diukur pada 5.000 teks latih, 3 kali.
- Tidak ada pengujian kode baru, karena belum ada kode baru.

## Kendala

- Laptop tanpa GPU, jadi pelatihan harus di Colab. Jenis GPU dan lama sesi Colab tidak dijamin, sehingga skrip harus bisa dilanjutkan dari checkpoint.
- Hasil pelatihan di GPU bisa sedikit berbeda antarjalankan walaupun benihnya sama.
- Kartu model IndoLEM menyebut versi `transformers` lama (3.5.1). Kecocokannya baru bisa dicek di Colab.

## Langkah berikutnya

Menunggu persetujuan untuk Tahap AI-3. Ada lima keputusan:

1. Apakah rencana B.1–B.6 disetujui: tiga model, 9 jalankan, aturan pemilihan, dan aturan keputusan?
2. Apakah `torch` (CPU) dan `transformers` boleh dipasang di laptop pada venv terpisah `ai-service/.venv-indobert/`, dan `transformers` dipasang di Colab?
3. Apakah `latih.csv` dan `validasi.csv` (berisi data Multilabel), lalu teks uji dan lintas domain tanpa label, boleh diunggah sementara ke Google Drive pribadi Anda untuk Colab?
4. Berapa ambang waktu dan RAM untuk 5.000 baris di laptop (usulan: 10 menit dan 3 GB)?
5. Apakah data uji baseline boleh dibuka satu kali lagi, dengan alasan yang tercatat, untuk perbandingan berpasangan dengan IndoBERT?
