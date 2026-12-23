# 020 — Baseline Sentimen TF-IDF + Logistic Regression (Tahap AI-2)

Tahap ini mengerjakan rencana di laporan 019 dengan sembilan perubahan yang Anda berikan. Semua angka berasal dari skrip yang benar-benar dijalankan pada 23 Desember 2026. Sumbernya `data/olahan/siap/ringkasan.json` dan berkas di `ai-service/keluaran/`.

## Ringkasan hasil

| | Akurasi | Macro-F1 | Keterangan |
|---|---|---|---|
| **Uji Multilabel, 3 kelas (model terpilih, lengan A)** | **0,7847** | **0,7832** (interval 95%: 0,7672–0,8005) | 2.081 ulasan, dibuka sekali |
| Uji Multilabel, pembanding `most_frequent` | 0,3657 | 0,1785 | Selalu menebak `negatif` |
| Lintas domain PRDECT-ID, ketat | 0,7143 | 0,7824 (2 kelas) | 19,9% ditebak netral |
| Lintas domain Edelweiss CLEAN, ketat | 0,6850 | 0,7775 (2 kelas) | 23,2% ditebak netral |

- **Lengan terpilih:** A, yaitu pembersihan tanpa kamus. Di validasi, lengan B (dengan kamus) unggul +0,0077 macro-F1. Namun interval 95% selisihnya (−0,0003 sampai +0,0166) memuat nol. Menurut aturan yang ditetapkan sebelum ada hasil (laporan 019), yang dipilih adalah lengan yang lebih sederhana.
- **Status:** model ini eksperimen, bukan model final. Lisensi data Multilabel belum dipastikan (laporan 018), dan lisensi kamus IndoCollex belum terpastikan (lihat di bawah).

---

## 1. Lingkungan

- Virtual environment ada di `ai-service/.venv/` (Python 3.12.3).
- Yang dipasang hanya `pip install scikit-learn`. `requirements.txt` dibuat dari `pip freeze` setelah pemasangan:

```text
cloudpickle==3.1.3
joblib==1.6.0
narwhals==2.31.0
numpy==2.5.5
scikit-learn==1.10.0
scipy==1.18.1
threadpoolctl==3.8.0
```

- `cloudpickle` dan `narwhals` ikut terpasang sebagai dependensi scikit-learn 1.10.0. Keduanya tidak dipakai langsung.
- `torch`, `transformers`, dan `pandas` tidak dipasang.
- `.gitignore` ditambah `/ai-service/.venv/` dan `/ai-service/keluaran/`. `git check-ignore -v` sudah memastikan model, venv, dan kamus tidak akan masuk Git.

**Perbedaan dengan rencana 019:** di scikit-learn 1.10, parameter `C` pada `LogisticRegression` sudah usang dan diganti `alpha = 1/C` (keterangan dari peringatan scikit-learn sendiri). Grid tetap ditulis dalam C seperti rencana, lalu dikirim sebagai `alpha`. Hasilnya sama. Selain itu, `precision_recall_fscore_support` kini perlu `average=None` secara eksplisit. Keduanya ketahuan karena pengujian dijalankan dengan `-W error`.

## 2. Kamus normalisasi IndoCollex

- Folder `dict/` dari [haryoa/indo-collex](https://github.com/haryoa/indo-collex) diunduh dari commit `df626e812cd5924794fabf40003368a69f4e953c` ke `data/olahan/kamus/indocollex/`. Folder ini diabaikan Git dan tidak di-commit.
- Hash blob Git setiap berkas sama dengan yang dicatat GitHub API untuk commit itu.

| Berkas | Byte | SHA-256 |
|---|---|---|
| `inforformal-formal-Indonesian-dictionary.tsv` | 39.167 | `62fbe4d1aeb191736b7a6811058e26db443ee6ea86a1ec489e1a3847b7983951` |
| `README.md` | 235 | `c61057a247b2f8d7d711cc39b57167583626a304b541a64ad46e98556e01bd8a` |

Commit, SHA-256, dan cara mengunduh ulang juga dicatat di `data/README.md` bagian "Kamus normalisasi".

**Status lisensi: belum terpastikan.** Dua temuan dicatat apa adanya:

1. **Repository penulis** menampilkan **MIT** (berkas `LICENSE`, "Copyright (c) 2021 Haryo Akbarianto Wibowo"). Halaman repository tidak menjelaskan apakah MIT berlaku hanya untuk kode atau juga untuk data dan kamus.
2. **Katalog SEACrowd** mencatat dataset yang sama sebagai **CC BY-SA 4.0** (`_LICENSE = "CC BY-SA 4.0"` di `seacrowd/sea_datasets/indocollex/indocollex.py` pada repository SEACrowd/seacrowd-datahub, commit terakhir berkas itu `2e7509b8ff3a338d06682a8b91f4200a62765ab6`). Saya membaca berkas itu langsung. Alamat data di dalamnya menunjuk ke folder `data/` IndoCollex. Folder `dict/` tidak disebut.

Sitasi: Wibowo, H. A., Nityasya, M. N., Akyürek, A. F., Fitriany, S., Aji, A. F., Prasojo, R. E., dan Wijaya, D. T. (2021). IndoCollex: A Testbed for Morphological Transformation of Indonesian Word Colloquialism. *Findings of the Association for Computational Linguistics: ACL-IJCNLP 2021*, 3170–3183. DOI 10.18653/v1/2021.findings-acl.280.

**Cara kamus dimuat** (`muat_kamus()` di `ai-service/prapemrosesan.py`). Kunci dan nilai dibersihkan dengan aturan yang sama seperti teks ulasan:

| Hal | Baris |
|---|---|
| Baris kamus | 2.623 |
| Dipakai | 2.391 |
| Digabung (contoh: dua ejaan yang setelah huruf berulang disingkat menjadi sama, dengan arti sama) | 9 |
| Dilewati: kata tidak baku memuat selain huruf a–z (misalnya angka), jadi tidak akan pernah ditemui setelah pembersihan | 157 |
| Dilewati: setelah dibersihkan sama dengan bentuk bakunya | 56 |
| Dilewati: bentrok setelah dibersihkan (bentuk baku berbeda) | 10 |

Di data validasi, kamus mengganti 3.774 dari 31.613 kata (11,94%).

## 3. Perubahan `siapkan_data.py`: data dibagi sekali dengan kunci terkuat

- **Kunci ulasan** adalah teks setelah pembersihan dan normalisasi kamus (`proses(teks, kamus)` di `ai-service/prapemrosesan.py`).
  - Teks dengan kunci sama dihitung satu ulasan. Label bertentangan dibuang semuanya, seperti di 018.
  - Teks yang kuncinya kosong dibuang.
  - Teks di CSV tetap teks asli.
- **Data dibagi sekali, dengan kunci ini.** Jika dua teks sama setelah pembersihan (masukan lengan A), keduanya pasti juga sama setelah normalisasi (masukan lengan B). Jadi tidak ada teks latih yang muncul lagi di validasi atau uji, baik untuk lengan A maupun B, dan kedua lengan dinilai pada validasi dan uji yang sama. Ini juga diperiksa ulang:
  - `latih_baseline.py` dan `evaluasi_baseline.py` menghitung teks validasi, uji, dan lintas domain yang sama dengan teks latih setelah prapemrosesan, dan berhenti jika ada.
  - Hasilnya 0 untuk validasi (lengan A dan B), uji, dan kedua set lintas domain.
- **Satu tempat pengaturan.** Kunci diatur di `[kunci_ulasan]` pada `data/pengaturan_dataset.toml`, dan set lintas domain di `[[lintas_domain]]`. Tanpa `[kunci_ulasan]`, aturan 018 tetap berlaku, sehingga tes lama tidak berubah.
- `ringkasan.json` mencatat jalur kamus, SHA-256-nya, dan ringkasan pemuatannya. `latih_baseline.py` menolak berjalan jika kamusnya berbeda.

Angka Multilabel sebelum dan sesudah perubahan:

| | Aturan 018 | Aturan sekarang |
|---|---|---|
| Baris sumber | 21.697 | 21.697 |
| Kosong setelah dibersihkan | – | 18 |
| Duplikat | 254 | 614 |
| Label bertentangan | 67 | 251 |
| **Dipakai** | **21.376** | **20.814** |
| Latih / validasi / uji | 17.102 / 2.137 / 2.137 | 16.652 / 2.081 / 2.081 |

Sebaran label sekarang (berstratifikasi):

| Bagian | negatif | netral | positif |
|---|---|---|---|
| Latih | 6.092 | 5.676 | 4.884 |
| Validasi | 761 | 709 | 611 |
| Uji | 761 | 709 | 611 |

Angka di laporan 018 dan `data/README.md` sudah diperbarui. Angka lama di laporan 018 tetap dicatat sebagai riwayat.

## 4. Set lintas domain

Keduanya dibaca lewat `[[lintas_domain]]`, dibersihkan dengan kunci yang sama, dan teks yang kuncinya sama dengan salah satu teks **latih** dikeluarkan. Label diambil dari kolom sentimen, bukan dari rating (PRD 7.3).

| Set | Baris sumber | Duplikat | Kuncinya ada di latih | Dipakai | negatif | positif |
|---|---|---|---|---|---|---|
| PRDECT-ID (`Customer Review`, `Sentiment`) | 5.400 | 159 | 19 | 5.222 | 2.722 | 2.500 |
| Edelweiss lembar CLEAN (`text`, `sentiment_label`) | 1.422 | 71 | 24 | 1.327 | 336 | 991 |

**Selisih Edelweiss: 1.362 di 018 dan 1.385 yang diterima aplikasi.** Kedua angka itu berasal dari himpunan teks yang berbeda:

- **Lembarnya berbeda.** `edelweiss.csv` (berkas contoh unggahan, laporan 017) dibuat dari lembar RAW: 1.445 baris berteks, tanpa label. Set lintas domain memakai lembar CLEAN (1.422 baris), satu-satunya yang berlabel.
- **Isinya tidak sama.** Dari 1.362 teks unik di CLEAN (huruf kecil dan spasi dirapikan), 1.050 sama persis dengan teks di RAW, dan 312 tidak.
- **Aturan duplikatnya berbeda.** Aplikasi menganggap baris duplikat jika teks, rating, dan tanggalnya sama, sehingga 60 baris dilewati dan 1.385 diterima. Jika hanya teks yang dibandingkan, RAW berisi 1.383 teks unik. Jadi ada 2 teks yang muncul dengan rating berbeda dan oleh aplikasi dianggap dua baris.
- **Angka sekarang.** Angka 1.362 di 018 adalah CLEAN dengan aturan teks saja. Dengan kunci terkuat dan tanpa teks yang ada di latih, jumlahnya menjadi 1.327.

## 5. Pencarian hyperparameter (data validasi saja)

`latih_baseline.py` hanya membaca `latih.csv` dan `validasi.csv`. Tes `test_latih_baseline.py` menjalankannya di folder tanpa `uji.csv` untuk membuktikan hal itu.

- **Grid:** 3 jenis fitur × 2 `min_df` × 5 C = 30 kombinasi per lengan, 60 kali pelatihan. Semuanya konvergen.
- **Pengaturan tetap:** `lowercase=False`, `sublinear_tf=True`, `token_pattern=r"(?u)\b\w+\b"` untuk fitur kata, `solver="lbfgs"`, `max_iter=2000`, `random_state=17`.
- **Waktu:** pencarian berjalan 714 detik di mesin ini (4 inti).

Macro-F1 validasi terbaik per jenis fitur:

| Fitur | Lengan A | Lengan B |
|---|---|---|
| `kata_1` | 0,7573 (min_df 1, C 1) | 0,7624 (min_df 1, C 1) |
| `kata_1_2` | 0,7644 (min_df 2, C 1) | 0,7683 (min_df 1, C 3) |
| `karakter_2_5` | **0,7689** (min_df 1, C 1) | **0,7766** (min_df 2, C 1) |

Untuk kedua lengan, potongan karakter 2–5 (`char_wb`) adalah yang terbaik. Skor lengkap 60 kombinasi ada di `ai-service/keluaran/pencarian_validasi.json`.

Metrik validasi model terbaik setiap lengan:

| Lengan | Akurasi | Macro-P | Macro-R | Macro-F1 | F1 negatif | F1 netral | F1 positif |
|---|---|---|---|---|---|---|---|
| A (pembersihan) | 0,7679 | 0,7713 | 0,7671 | 0,7689 | 0,8078 | 0,6995 | 0,7993 |
| B (+ kamus) | 0,7756 | 0,7792 | 0,7747 | 0,7766 | 0,8152 | 0,7095 | 0,8051 |
| Pembanding `most_frequent` | 0,3657 | – | – | 0,1785 | – | – | – |

## 6. Keputusan lengan (data validasi saja)

Bootstrap berpasangan dijalankan pada 2.081 teks validasi, 1.000 kali dengan benih 17. Selisih macro-F1 (B − A) adalah **+0,0077**, dengan interval 95% **−0,0003 sampai +0,0166**.

Aturan yang ditetapkan di laporan 019 sebelum ada hasil adalah: kamus dipakai hanya jika seluruh interval di atas nol. Karena batas bawahnya −0,0003, **lengan A dipilih**. Kombinasinya `karakter_2_5`, `min_df` 1, C 1.

Catatan jujur: batas bawahnya hampir nol, dan lengan B lebih tinggi di semua jenis fitur. Hasil ini tidak membuktikan bahwa kamus tidak berguna. Yang bisa dikatakan hanyalah bahwa manfaatnya belum terbukti dengan cukup yakin pada data validasi ini. Keputusan tidak diubah setelah melihat angkanya. Data uji tidak dipakai untuk membandingkan lengan.

## 7. Data uji (dibuka sekali, lengan A)

`evaluasi_baseline.py` dijalankan sekali. `ai-service/keluaran/uji_sudah_dibuka.json` mencatat satu pembukaan (2026-12-23T11:36:20+00:00, alasan "pembukaan pertama"). Hasil berikut hanya untuk lengan terpilih.

| Model | Akurasi | Macro-P | Macro-R | Macro-F1 | Interval 95% macro-F1 |
|---|---|---|---|---|---|
| TF-IDF + LR (lengan A) | 0,7847 | 0,7870 | 0,7815 | **0,7832** | 0,7672–0,8005 |
| Pembanding `most_frequent` | 0,3657 | – | – | 0,1785 | – |

| Kelas | Precision | Recall | F1 | Jumlah |
|---|---|---|---|---|
| negatif | 0,8007 | 0,8660 | 0,8321 | 761 |
| netral | 0,7290 | 0,7207 | 0,7248 | 709 |
| positif | 0,8312 | 0,7578 | 0,7928 | 611 |

Confusion matrix (baris = label sebenarnya, kolom = tebakan):

| | negatif | netral | positif |
|---|---|---|---|
| **negatif** | 659 | 84 | 18 |
| **netral** | 122 | 511 | 76 |
| **positif** | 42 | 106 | 463 |

Netral adalah kelas tersulit (F1 0,72), sesuai risiko "Kelas netral sulit dikenali" di PRD 12. Kesalahan terbanyak adalah netral yang ditebak negatif (122) dan positif yang ditebak netral (106). Positif dan negatif jarang tertukar (18 dan 42).

## 8. Uji lintas domain (lengan A, model yang sama)

Ini **pengukuran pergeseran domain**. Model dilatih dengan ulasan aplikasi, lalu diuji pada ulasan produk (PRDECT-ID) dan rumah sakit (Edelweiss) yang hanya berlabel positif dan negatif. Angkanya tidak menunjukkan kualitas model jika memang dilatih untuk domain itu. Yang ditunjukkan adalah seberapa jauh model ulasan aplikasi bisa dipakai di tempat lain. Tidak ada ambang yang disetel pada data ini.

| | PRDECT-ID | Edelweiss CLEAN |
|---|---|---|
| Jumlah (negatif / positif) | 5.222 (2.722 / 2.500) | 1.327 (336 / 991) |
| **Ketat** (netral dihitung salah): akurasi | 0,7143 | 0,6850 |
| Ketat: macro-F1 dua kelas | 0,7824 | 0,7775 |
| Ketat: recall negatif / positif | 0,8508 / 0,5656 | 0,8155 / 0,6408 |
| **Tebakan netral**: keseluruhan | 1.040 (19,92%) | 308 (23,21%) |
| Netral pada label negatif / positif | 13,08% / 27,36% | 12,20% / 26,94% |
| **Paksa dua kelas**: akurasi | 0,8550 | 0,8335 |
| Paksa dua kelas: macro-F1 | 0,8516 | 0,8049 |
| Pembanding `most_frequent`, ketat: akurasi / macro-F1 | 0,5213 / 0,3426 | 0,2532 / 0,2020 |

Confusion matrix ketat (baris = label sebenarnya, kolom = tebakan negatif / netral / positif):

| | PRDECT-ID | Edelweiss CLEAN |
|---|---|---|
| negatif | 2.316 / 356 / 50 | 274 / 41 / 21 |
| positif | 402 / 684 / 1.414 | 89 / 267 / 635 |

**Cara membaca:**

- **Akurasi ketat lebih rendah dari macro-F1 ketat.** Tebakan netral pada metrik ketat hanya menurunkan recall. Precision tidak turun, karena netral bukan tebakan positif atau negatif. Karena itu, akurasi ketat (0,71 dan 0,69) adalah angka yang lebih hati-hati.
- **Macro-F1 lintas domain tidak sebanding langsung dengan uji.** Angka 0,78 di sini adalah rata-rata dua kelas, sedangkan uji Multilabel adalah rata-rata tiga kelas.
- **Ulasan positif paling sering ditebak netral** (sekitar 27% di kedua set). Pelabel PRDECT-ID dan Edelweiss tidak punya pilihan netral, jadi sebagian ulasan positif yang datar mungkin memang akan dilabeli netral dengan skema tiga kelas. Persentase netral ini mencampur pergeseran domain dengan perbedaan skema label, dan keduanya tidak bisa dipisahkan dari data ini.
- **Jika pilihan netral ditiadakan** (paksa dua kelas), model membedakan positif dan negatif dengan akurasi 0,86 dan 0,83. Kesalahan yang tersisa kebanyakan positif yang ditebak negatif (665 di PRDECT-ID, 184 di Edelweiss).
- **Edelweiss sekitar 75% positif.** Pembanding `most_frequent` (selalu menebak negatif, kelas terbanyak di data latih) hanya mendapat akurasi 0,25. Karena itu, macro-F1 dan pembanding perlu dibaca bersama akurasi.

## 9. File yang dibuat atau diubah

| File | Perubahan |
|---|---|
| `.gitignore` | Ditambah `/ai-service/.venv/` dan `/ai-service/keluaran/` |
| `ai-service/prapemrosesan.py` | Baru: pembersihan, pemuatan kamus, normalisasi (hanya modul bawaan) |
| `ai-service/metrik.py` | Baru: metrik tiga kelas, bootstrap, metrik lintas domain |
| `ai-service/latih_baseline.py` | Baru: pencarian di validasi, keputusan lengan, model akhir, pembanding `DummyClassifier` |
| `ai-service/evaluasi_baseline.py` | Baru: data uji dibuka sekali (dengan penanda), lalu lintas domain |
| `ai-service/requirements.txt` | Baru: hasil `pip freeze` |
| `ai-service/README.md`, `ai-service/test/README.md` | Baru |
| `ai-service/test/test_prapemrosesan.py`, `test_metrik.py`, `test_latih_baseline.py`, `test_evaluasi_baseline.py`, `data_karangan.py` | Baru: 31 pengujian dan pembuat data karangan |
| `data/skrip/siapkan_data.py` | Kunci ulasan terkuat, alasan "kosong setelah dibersihkan", dan `[[lintas_domain]]` |
| `data/skrip/test_siapkan_data.py` | 8 pengujian baru. 38 pengujian lama tidak diubah |
| `data/pengaturan_dataset.toml` | Ditambah `[kunci_ulasan]` dan dua `[[lintas_domain]]` |
| `data/README.md` | Bagian "Kamus normalisasi" (commit, SHA-256, dua temuan lisensi, sitasi, cara unduh), kunci ulasan, angka baru, dan penjelasan 1.362 dibandingkan 1.385 |
| `docs/laporan/018-alur-data-latih.md` | Angka diperbarui. Angka lama dicatat sebagai riwayat |
| `README.md` | Baris `ai-service/` di Struktur Folder dan baris kemajuan AI |
| `docs/laporan/020-baseline-sentimen.md` | Laporan ini |

Berikut berkas yang tidak masuk Git (diabaikan):

- `data/olahan/kamus/indocollex/`;
- `data/olahan/siap/lintas_*.csv` dan berkas `siap/` lain yang ditulis ulang;
- `ai-service/.venv/`;
- isi `ai-service/keluaran/`: `model_baseline.joblib`, `pencarian_validasi.json`, `uji_sudah_dibuka.json`, `metrik_uji.json`, `lintas_domain.json`, `log_latih.txt`, dan `log_evaluasi.txt`.

## 10. Cara menjalankan

Dari folder root project:

```bash
python3 -m venv ai-service/.venv
ai-service/.venv/bin/pip install -r ai-service/requirements.txt
# kamus: lihat data/README.md bagian "Kamus normalisasi"
python3 data/skrip/siapkan_data.py
ai-service/.venv/bin/python ai-service/latih_baseline.py
ai-service/.venv/bin/python ai-service/evaluasi_baseline.py      # hanya sekali
python3 -m unittest discover -s data/skrip
ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test
```

`evaluasi_baseline.py` sekarang akan menolak berjalan lagi tanpa `--ulang "<alasan>"`, karena data uji sudah dibuka sekali.

## 11. Hasil pengujian yang dijalankan

- `python3 -W error::ResourceWarning -m unittest discover -s data/skrip`: **46 tes OK** (38 lama dan 8 baru). Tes baru gagal dulu karena `buat_kunci` belum ada, lalu lulus setelah kode dibuat.
- `ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test`: **31 tes OK**. Setiap modul gagal dulu karena belum ada, lalu lulus setelah dibuat. Ada beberapa kegagalan di tengah jalan:
  - Tes kamus gagal sekali, karena 9 baris yang digabung belum dihitung, sehingga jumlah kategori (2.614) tidak sama dengan jumlah baris (2.623). Kategori "digabung" ditambahkan, dan sekarang totalnya 2.623.
  - Empat tes gagal karena `average` belum diisi di `precision_recall_fscore_support`.
  - Tujuh tes gagal karena `C` sudah usang di scikit-learn 1.10.
- `python3 data/skrip/siapkan_data.py`: selesai dalam sekitar 4 detik, dengan angka di bagian 3 dan 4.
- `latih_baseline.py`: kode keluar 0, 714 detik, dengan angka di bagian 5 dan 6.
- `evaluasi_baseline.py`: kode keluar 0, dijalankan sekali, dengan angka di bagian 7 dan 8.
- Contoh prapemrosesan di `ai-service/README.md` dan `data/README.md` dijalankan dengan kamus asli. Satu contoh ternyata salah: `banget` menjadi `sangat`, bukan `sekali` seperti yang saya tulis. Contoh itu sudah diperbaiki.

## 12. Kendala

- **Lisensi kamus IndoCollex** belum terpastikan (MIT di repository penulis, CC BY-SA 4.0 di SEACrowd). **Lisensi data Multilabel** juga belum dipastikan. Model ini hanya untuk eksperimen.
- **Keputusan lengan sangat tipis**: batas bawah interval −0,0003. Hasil yang berbeda bisa muncul jika aturan keputusan, benih, atau data validasi diubah. Aturannya tidak diubah setelah hasil terlihat.
- **Data uji sudah dibuka.** Perubahan model berikutnya yang dinilai ulang dengan `uji.csv` wajib memakai `--ulang "<alasan>"` dan dicatat di laporan.
- **Kepemilikan berkas.** Skrip dijalankan sebagai root, jadi berkas baru di `ai-service/`, `data/olahan/`, dan laporan ini dibuat milik root. Kepemilikannya sudah saya ubah dengan `chown -R 1000:1000`. Jika masih ada yang milik root di komputer Anda, jalankan:

```bash
sudo chown -R ilhamfirmansyah:ilhamfirmansyah ai-service data docs/laporan README.md .gitignore
```

## 13. Langkah berikutnya

1. Pastikan lisensi kamus IndoCollex (tanyakan cakupan MIT ke penulis) dan lisensi data Multilabel.
2. Lanjutkan perbandingan dengan IndoBERT sesuai PRD 9. Ini butuh `torch` dan `transformers`, jadi perlu persetujuan package dan rencana tersendiri.
3. Bahas kelas netral, misalnya dengan melihat contoh salah tebak di validasi. Jangan memakai data uji untuk ini.
4. Pengelompokan topik (TF-IDF + K-Means pada ulasan negatif) dan penggabungan model ke backend FastAPI (Iterasi 3).
