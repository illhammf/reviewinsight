# Layanan AI

Folder ini berisi bagian kecerdasan buatan ReviewInsight. Saat ini isinya **baseline analisis sentimen**: model TF-IDF + Logistic Regression yang menebak apakah sebuah ulasan positif, netral, atau negatif (PRD bagian 9). Folder `indobert/` berisi eksperimen pembandingnya, yaitu IndoBERT yang dilatih di Google Colab. Fase 1 dan fase 2 pelatihannya sudah selesai di Colab, IndoBERT lolos aturan validasi, syarat CPU sudah diukur dan lolos, dan data uji sudah dibuka sekali (hasil di laporan 027). Syarat lisensi terpenuhi bersyarat sesuai laporan 027: hanya untuk penggunaan akademik nonkomersial tanpa membagikan data atau bobot model, dan harus diklarifikasi sebelum rilis publik atau komersial. Menurut aturan keputusan, IndoBERT menjadi model sentimen backend. Backend belum dibuat, jadi belum ada model yang dipakai aplikasi.

Yang belum dikerjakan:

- pengelompokan topik keluhan (K-Means);
- klarifikasi lisensi data Multilabel ke penulis sebelum rilis publik atau komersial (perbandingan akhir IndoBERT dengan baseline di data uji sudah selesai, dan syarat lisensi terpenuhi bersyarat; lihat laporan 024, 026, dan 027);
- penggabungan ke backend FastAPI dan Docker Compose (Iterasi 3).

## Isi folder

| Berkas atau folder | Kegunaan | Masuk Git |
|---|---|---|
| `prapemrosesan.py` | Membersihkan teks dan menormalkan kata tidak baku dengan kamus. Hanya memakai modul bawaan Python, karena dipakai juga oleh `data/skrip/siapkan_data.py` | Ya |
| `metrik.py` | Menghitung akurasi, precision, recall, macro-F1, confusion matrix, interval bootstrap, dan metrik lintas domain | Ya |
| `latih_baseline.py` | Mencari hyperparameter di data validasi, memilih lengan prapemrosesan, lalu menyimpan model | Ya |
| `evaluasi_baseline.py` | Membuka data uji **sekali**, lalu menguji model pada set lintas domain | Ya |
| `requirements.txt` | Daftar package dan versinya, hasil `pip freeze` | Ya |
| `indobert/` | Eksperimen IndoBERT: paket data untuk Colab, skrip pelatihan Colab, evaluasi di laptop, prediksi baseline per baris, dan pengukuran CPU. Lihat [`indobert/README.md`](indobert/README.md) | Ya |
| `test/` | Pengujian untuk modul di atas dan di `indobert/` | Ya |
| `.venv/` | Virtual environment Python, tempat package dipasang | Tidak |
| `.venv-indobert/` | Virtual environment terpisah untuk mengukur IndoBERT di CPU (`torch` dan `transformers`). Sudah dipasang (laporan 025); daftar paketnya di `indobert/kebutuhan_cpu.txt` | Tidak |
| `keluaran/` | Model hasil latih dan berkas hasil evaluasi | Tidak |

## Menyiapkan lingkungan

Package dipasang di virtual environment, yaitu folder Python tersendiri untuk proyek ini. Dengan begitu, package tidak tercampur dengan Python sistem. Dari folder root project:

```bash
python3 -m venv ai-service/.venv
ai-service/.venv/bin/pip install -r ai-service/requirements.txt
```

Package yang dipasang langsung hanya `scikit-learn`. Baris lain di `requirements.txt` adalah dependensinya. `torch` dan `transformers` sengaja tidak dipasang di sini. Pelatihan IndoBERT berjalan di Google Colab, dan pengukuran CPU memakai venv terpisah `.venv-indobert/` dengan daftar package sendiri.

## Menjalankan

Jalankan berurutan dari folder root project:

```bash
python3 data/skrip/siapkan_data.py                               # 1. data latih, validasi, uji, lintas domain
ai-service/.venv/bin/python ai-service/latih_baseline.py         # 2. cari hyperparameter, simpan model
ai-service/.venv/bin/python ai-service/evaluasi_baseline.py      # 3. buka data uji sekali
ai-service/.venv/bin/python -m unittest discover -s ai-service/test
```

Langkah 1 membutuhkan dataset di `data/mentah/` dan kamus di `data/olahan/kamus/`. Caranya ada di `data/README.md`.

## Cara kerja baseline

### Prapemrosesan

Ada dua cara mengolah teks sebelum masuk model. Keduanya disebut **lengan** eksperimen:

- **Lengan A**, pembersihan saja: huruf kecil; URL dan `@nama` dibuang; semua selain huruf a–z diganti spasi; huruf yang berulang tiga kali atau lebih disingkat, misalnya `kerennn` menjadi `keren`.
- **Lengan B**, pembersihan ditambah normalisasi kamus: setelah dibersihkan, kata tidak baku diganti bentuk bakunya, misalnya `gak` menjadi `tidak`.

Contoh karangan:

```text
asli      : Gak BAGUS bangettt, update 2x malah error!!
lengan A  : gak bagus banget update x malah error
lengan B  : tidak bagus sangat update x malah error
```

### TF-IDF dan Logistic Regression

**TF-IDF** mengubah teks menjadi deretan angka. Setiap kata atau potongan huruf diberi bobot: makin sering muncul di satu ulasan, bobotnya naik; makin umum di semua ulasan (seperti `yang`), bobotnya turun. **Logistic Regression** lalu belajar bobot setiap fitur untuk setiap kelas, dan menebak kelas yang peluangnya paling besar.

Tiga hal dicoba (hyperparameter):

| Hyperparameter | Nilai | Artinya |
|---|---|---|
| Fitur | `kata_1`, `kata_1_2`, `karakter_2_5` | Kata tunggal; kata tunggal dan pasangan kata; potongan 2–5 huruf di dalam kata |
| `min_df` | 1, 2 | Fitur yang muncul di kurang dari sekian ulasan dibuang |
| `C` | 0,1; 0,3; 1; 3; 10 | Makin kecil, makin kuat model ditahan supaya tidak menghafal data latih |

scikit-learn 1.10 menganggap parameter `C` usang dan memakai `alpha = 1/C`. Hasilnya sama, dan di sini tetap ditulis sebagai `C` supaya cocok dengan rencana di laporan 019.

### Latih, validasi, dan uji

- **Latih**: data untuk belajar.
- **Validasi**: data untuk memilih hyperparameter dan lengan. Skornya boleh dilihat berkali-kali.
- **Uji**: data untuk mengukur hasil akhir. Data ini dibuka **sekali**, setelah semua pilihan selesai. Jika dibuka berkali-kali lalu pilihan diubah sesuai hasilnya, skor uji menjadi terlalu bagus dan tidak jujur lagi.

`evaluasi_baseline.py` mencatat setiap pembukaan di `keluaran/uji_sudah_dibuka.json`. Pembukaan berikutnya ditolak, kecuali dijalankan dengan `--ulang "<alasan>"`. Alasan itu ikut dicatat dan harus ditulis di laporan.

### Memilih lengan dengan bootstrap

Selisih skor kecil antara lengan A dan B bisa terjadi hanya karena kebetulan. **Bootstrap** mengambil ulang data validasi secara acak sebanyak 1.000 kali, lalu menghitung selisih macro-F1 di setiap pengambilan. Dari situ didapat interval 95%. Aturannya ditetapkan sebelum ada hasil: kamus (lengan B) dipakai hanya jika seluruh interval di atas nol. Jika tidak, dipilih lengan A karena lebih sederhana.

### Pembanding paling bawah

`DummyClassifier(strategy="most_frequent")` selalu menebak kelas terbanyak di data latih. Model yang baik harus jauh di atasnya.

### Uji lintas domain

Model dilatih dengan ulasan aplikasi. Model itu lalu diuji pada ulasan produk (PRDECT-ID) dan ulasan rumah sakit (Edelweiss) yang hanya berlabel positif dan negatif. Ini mengukur **pergeseran domain**: seberapa turun skornya jika ulasan berasal dari tempat lain. Karena model bisa menebak `netral`, ada tiga cara melapor:

- **ketat**: tebakan netral dihitung salah;
- **persen netral**: seberapa sering model menebak netral;
- **paksa dua kelas**: peluang netral diabaikan, lalu dipilih yang lebih besar antara positif dan negatif.

## Isi folder keluaran

| Berkas | Isi |
|---|---|
| `model_baseline.joblib` | Model akhir, pembanding `most_frequent`, lengan, kombinasi, dan sidik data |
| `pencarian_validasi.json` | Skor validasi semua kombinasi untuk kedua lengan, hasil bootstrap, dan keputusan |
| `uji_sudah_dibuka.json` | Catatan setiap kali data uji baseline dibuka. Saat ini dua kali: evaluasi pertama, lalu penyimpanan prediksi per baris (laporan 022) |
| `metrik_uji.json` | Metrik di data uji untuk model dan pembanding |
| `lintas_domain.json` | Metrik setiap set lintas domain |
| `log_latih.txt`, `log_evaluasi.txt`, `log_prediksi_baseline.txt` | Keluaran layar saat skrip dijalankan |
| `prediksi_baseline/` | Prediksi per baris model baseline yang dibekukan (validasi, uji, lintas domain), untuk perbandingan berpasangan dengan IndoBERT. Dibuat oleh `indobert/simpan_prediksi_baseline.py` |
| `indobert/` | Paket Colab, hasil Colab yang diunduh, dan hasil evaluasi IndoBERT. Lihat `indobert/README.md` |

Berkas `.joblib` dapat menjalankan kode saat dibuka. Karena itu, hanya buka berkas yang dibuat sendiri oleh `latih_baseline.py`.

## Kapan diubah

- **Aturan pembersihan diubah** di `prapemrosesan.py`: jalankan ulang `siapkan_data.py`, karena kunci pembagian data ikut berubah. Setelah itu latih ulang.
- **Grid diubah** di `GRID` pada `latih_baseline.py`: latih ulang. Data uji tidak perlu dibuka ulang, kecuali model akhirnya berubah. Jika dibuka ulang, wajib memakai `--ulang "<alasan>"`.
- **Package baru** dipasang: perbarui `requirements.txt` dengan `ai-service/.venv/bin/pip freeze`.

Hasil terakhir baseline dibahas di [`docs/laporan/020-baseline-sentimen.md`](../docs/laporan/020-baseline-sentimen.md). Persiapan IndoBERT ada di [`docs/laporan/022-persiapan-indobert.md`](../docs/laporan/022-persiapan-indobert.md), dan perbaikan setelah uji asap pertama di [`docs/laporan/023-perbaikan-uji-asap.md`](../docs/laporan/023-perbaikan-uji-asap.md). Hasil uji IndoBERT dan baseline, serta keputusan syarat lisensi, ada di [`docs/laporan/027-hasil-uji-indobert.md`](../docs/laporan/027-hasil-uji-indobert.md).
