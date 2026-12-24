# Eksperimen IndoBERT

Folder ini berisi eksperimen kedua untuk analisis sentimen: **IndoBERT**, model bahasa Indonesia yang sudah belajar dari jutaan kalimat, lalu dilatih sedikit lagi (*fine-tuning*) dengan ulasan berlabel. PRD bagian 9 meminta IndoBERT dibandingkan dengan baseline TF-IDF + Logistic Regression di folder induknya.

Laptop pengguna tidak punya GPU, sedangkan melatih IndoBERT di CPU bisa makan waktu berhari-hari. Karena itu pekerjaannya dibagi dua:

- **Pelatihan di Google Colab** (ada GPU), dengan skrip `latih_indobert_colab.py`.
- **Penilaian di laptop**, dengan `metrik.py` yang sama dengan baseline. Supaya angka kedua model bisa dibandingkan, rumus metriknya harus sama persis.

Rencananya ada di [laporan 021](../../docs/laporan/021-rencana-indobert.md), perubahannya di [laporan 022](../../docs/laporan/022-persiapan-indobert.md), dan perbaikan setelah uji asap pertama di [laporan 023](../../docs/laporan/023-perbaikan-uji-asap.md).

> **Status:** fase 1 (9 run) dan fase 2 (3 benih) **sudah selesai** dijalankan pemilik repo di Colab (Tesla T4, torch 2.14.1+cu130, transformers 5.24.1, Python 3.13), dengan kode versi laporan 023: SHA-256 kode yang tercatat di `metadata.json` setiap run sama dengan kode di repo. `keputusan_validasi.json` menyatakan IndoBERT lolos aturan validasi (laporan 024). Syarat CPU sudah diukur pemilik repo di laptop dengan `ukur_kecepatan_cpu.py --thread 2` (venv `ai-service/.venv-indobert/`, laporan 025), dan hasilnya **lolos** (laporan 026). Data uji **sudah dibuka sekali** oleh pemilik repo (`evaluasi_indobert.py uji`, 24 Desember 2026), dan hasilnya ada di laporan 027. Syarat lisensi **terpenuhi bersyarat** sesuai laporan 027: hanya untuk penggunaan akademik nonkomersial tanpa membagikan data atau bobot model, dan harus diklarifikasi sebelum rilis publik atau komersial. Menurut aturan keputusan di bawah, IndoBERT benih 18 menjadi model sentimen backend, yang belum dibuat. Penanda `[BELUM DIJALANKAN LOKAL]` di `ukur_kecepatan_cpu.py` belum diperbarui, walaupun skrip itu sudah dijalankan.

## Konsep yang dipakai

**Model praltih dan fine-tuning.** IndoBERT sudah "membaca" banyak teks Indonesia dan memahami pola kata, tetapi belum tahu apa itu ulasan positif atau negatif. Fine-tuning menambahkan lapisan kecil untuk tiga kelas (negatif, netral, positif), lalu melatih seluruh model beberapa putaran dengan data latih.

**Tokenizer dan token.** IndoBERT tidak membaca huruf. Teks dipecah menjadi potongan kata (token) yang ada di kosakatanya, misalnya `aplikasinya` bisa menjadi `aplikasi` + `##nya`. Ketiga model di sini memakai huruf kecil (*uncased*), jadi skrip mengubah teks menjadi huruf kecil lebih dulu. Token yang tidak dikenal menjadi `[UNK]`, dan persentasenya dicatat.

**Panjang token maksimum.** Model memproses teks dengan panjang token yang dibatasi. Batasnya dipilih dari data latih: angka terkecil dari 64, 96, 128, 160, 192, atau 256 yang memuat penuh sedikitnya 95% ulasan. Ulasan yang lebih panjang dipotong, dan persentasenya dicatat di `langkah0_<model>.json`.

**Epoch, laju belajar, dan benih.**

- *Epoch* adalah satu putaran membaca seluruh data latih. Batasnya maksimal 4 epoch, dan yang dipakai adalah epoch dengan skor validasi terbaik.
- *Laju belajar* menentukan seberapa besar bobot model diubah di setiap langkah. Dicoba 2e-5, 3e-5, dan 5e-5, sesuai rentang di makalah BERT.
- *Benih* (*seed*) mengatur angka acak, supaya hasilnya bisa diulang.

**Dua fase.**

- **Fase 1** melatih 9 konfigurasi (3 model × 3 laju belajar) dan hanya memprediksi data **validasi**. Konfigurasi dipilih dari validasi saja.
- **Fase 2** melatih konfigurasi terpilih dengan tiga benih (17, 18, 19), lalu memprediksi validasi, uji, dan lintas domain.

Teks uji baru keluar dari laptop di fase 2, dan **tanpa label**. Jadi Colab tidak bisa menghitung skor uji. Skor uji dihitung sekali di laptop.

**Bobot awal dari revisi yang dikunci.** Setiap model diunduh dari satu commit tertentu di Hugging Face (`revisi` di `alat_indobert.py`). Yang diunduh hanya `config.json`, berkas tokenizer, dan `pytorch_model.bin`. Sebelum dipakai, ukuran dan SHA-256 `pytorch_model.bin` dicocokkan dengan angka resmi revisi itu, dan folder unduhannya tidak boleh berisi `model.safetensors`. Model lalu dimuat dari folder lokal itu. Ukuran, SHA-256, dan revisinya tercatat di `metadata.json` setiap run (`bobot_awal`), jadi semua run bisa dibuktikan memakai bobot yang sama. Fitur transformers yang diam-diam mencari atau meminta konversi safetensors di Hub dimatikan dengan `DISABLE_SAFETENSORS_CONVERSION=1` (penjelasannya di laporan 023).

**Label kepala klasifikasi.** `config.json` asli indobert-base-p1 membawa lima label bawaan (`LABEL_0` sampai `LABEL_4`). Skrip memuat konfigurasinya lebih dulu, mengganti labelnya menjadi `0: negatif, 1: netral, 2: positif`, baru memuat model dengan konfigurasi itu. Label diperiksa lagi setelah model dimuat dan setelah model disimpan, supaya model yang nanti dipakai backend tidak membawa label `LABEL_i`.

**Benih median.** Dari tiga benih, yang dipakai adalah benih dengan skor validasi di tengah, bukan yang terbaik. Dengan begitu hasil yang dilaporkan tidak sekadar benih yang kebetulan beruntung.

**Bootstrap berpasangan.** Baris validasi diambil ulang secara acak 1.000 kali. Di setiap pengambilan dihitung selisih macro-F1 IndoBERT dikurangi baseline pada baris yang sama. Hasilnya interval 95% yang menunjukkan apakah selisih itu bisa terjadi hanya karena kebetulan.

## Aturan keputusan

Aturan ini ditulis sebelum ada hasil. IndoBERT dipakai di backend **hanya jika keempat syarat** berikut terpenuhi:

1. Selisih macro-F1 validasi (IndoBERT benih median dikurangi baseline) **minimal +0,02**. Angka 0,02 adalah pilihan pengguna, bukan standar.
2. Batas bawah interval 95% bootstrap berpasangan **di atas nol**.
3. **Lolos ambang CPU**: 5.000 baris (batas unggahan PRD 7.2) selesai paling lama 10 menit, termasuk waktu muat model, dengan RAM paling banyak 3 GB. PRD bagian 10 hanya menulis "Analisis berjalan di latar belakang", tanpa angka waktu. Pengukuran CPU hanya dilakukan jika syarat 1 dan 2 terpenuhi.
4. **Lisensi aman.** Model berlisensi MIT menurut halaman modelnya, tetapi lisensi data Multilabel dan kamus IndoCollex belum pasti saat aturan ini ditulis. Keputusan syarat ini ada di laporan 027.

Jika satu saja tidak terpenuhi, baseline tetap dipakai. Skor uji hanya dilaporkan dan tidak mengubah keputusan.

## Isi folder

| Berkas | Berjalan di | Butuh torch | Kegunaan |
|---|---|---|---|
| `alat_indobert.py` | Laptop dan Colab | Tidak | Daftar model (revisi commit, ukuran, dan SHA-256 bobot yang dikunci), hyperparameter, aturan panjang token, subset uji asap, peta label, pemeriksaan folder bobot, urutan batch, jadwal laju belajar, format berkas prediksi, manifest SHA-256, dan ambang CPU |
| `buat_paket_colab.py` | Laptop | Tidak | Membuat `paket_fase1.zip` (latih, validasi, kode) dan `paket_fase2.zip` (teks uji dan lintas domain tanpa label, serta pilihan fase 1) |
| `latih_indobert_colab.py` | Colab | Ya | Perintah `fase1`, `fase2`, dan `kemas`. Mengunduh bobot dari revisi yang dikunci dan memeriksanya, menulis hasil ke Google Drive setiap epoch, dan melewati run yang sudah selesai dengan kode yang sama |
| `evaluasi_indobert.py` | Laptop | Tidak | Perintah `pilih` (fase 1), `putuskan` (aturan keputusan di validasi), dan `uji` (membuka uji sekali) |
| `simpan_prediksi_baseline.py` | Laptop | Tidak | Menyimpan prediksi per baris baseline yang dibekukan, supaya bisa dibandingkan berpasangan. Sudah dijalankan sekali (laporan 022) |
| `ukur_kecepatan_cpu.py` | Laptop | Ya | Memeriksa label `config.json` model, memilih 5.000 baris acak berstratifikasi dari data latih, lalu mengukur waktu muat, waktu proses, dan RAM puncak di CPU. Sebaran label dan panjang token masukan ikut dicatat tanpa teks. Sudah dijalankan sekali dengan 2 thread (laporan 026) |
| `kebutuhan_cpu.txt` | Laptop | Tidak | Daftar 43 paket venv CPU dengan versi terkunci (sama dengan Colab, kecuali torch build CPU) dan cara memasangnya |

Pengujiannya ada di `ai-service/test/` (berkas `test_*indobert*`, `test_buat_paket_colab.py`, `test_simpan_prediksi_baseline.py`, dan `test_ukur_kecepatan_cpu.py`). Bagian yang butuh torch tidak diuji di sana.

## Isi log dan metadata

Log (`log.txt`) hanya berisi angka, nama run, dan nama berkas. Contoh satu baris epoch:

```text
indobert-base-p1_lr2e-05_b32_s17 epoch 2/4: loss 0.5123, macro-F1 validasi 0.7812, latih 400 detik (41.6 baris/detik), validasi 10 detik (208.1 baris/detik)
```

`baris/detik` adalah jumlah baris latih atau validasi dibagi waktunya. Angka yang sama tercatat di `metadata.json` (`baris_per_detik_latih`, `baris_per_detik_validasi`). Berkas `langkah0_<model>.json` menyimpan sidik SHA-256 dari teks latih yang dihitung (bukan teksnya). Jika berkas itu berasal dari teks lain, misalnya dari uji asap, langkah 0 dihitung ulang.

## Bentuk berkas prediksi

Semua prediksi, dari IndoBERT maupun baseline, memakai bentuk yang sama. Teks dan label tidak ikut ditulis:

```text
nomor,p_negatif,p_netral,p_positif
1,0.0123,0.1031,0.8846
2,0.7012,0.2500,0.0488
```

`nomor` adalah urutan baris di CSV sumber, mulai dari 1. Tebakan adalah kolom dengan peluang terbesar.

## Langkah lengkap

Semua perintah laptop dijalankan dari folder root project. Data tidak pernah masuk Git, karena semua paket dan hasil disimpan di `ai-service/keluaran/indobert/`, yang diabaikan Git.

### 1. Laptop: buat paket fase 1

```bash
ai-service/.venv/bin/python ai-service/indobert/buat_paket_colab.py fase1
```

Hasilnya `ai-service/keluaran/indobert/paket_fase1.zip`. Buat ulang jika ada berkas kode yang berubah, karena manifest mencatat SHA-256 kode dan skrip Colab menolak kode yang berbeda.

### 2. Google Drive: unggah paket

Buka drive.google.com, buat folder `reviewinsight` di *My Drive*, lalu unggah `paket_fase1.zip` ke sana. Jangan bagikan folder itu dan jangan buat tautan berbagi, karena lisensi data Multilabel belum pasti. Untuk membuka foldernya di Windows Explorer dari WSL, jalankan `explorer.exe ai-service/keluaran/indobert` dari folder root project.

### 3. Colab: siapkan sesi

Buka colab.research.google.com, buat notebook baru, lalu pilih *Runtime > Change runtime type > GPU*. Jalankan sel-sel ini. Notebook-nya tidak perlu disimpan ke repo.

```python
from google.colab import drive
drive.mount('/content/drive')
```

```text
!nvidia-smi --query-gpu=name,memory.total --format=csv
!python -c "import torch, transformers; print(torch.__version__, torch.cuda.is_available(), transformers.__version__)"
!mkdir -p /content/paket && unzip -o -q /content/drive/MyDrive/reviewinsight/paket_fase1.zip -d /content/paket
```

Jika `transformers` belum ada, jalankan `!pip install transformers`. Versinya tetap tercatat otomatis di `pip_freeze_colab.txt`.

### 4. Colab: uji asap, lalu indobert-base-p1

Uji asap memakai 64 baris latih dan 64 baris validasi, dengan 1 epoch. Gunanya hanya memeriksa bahwa alurnya berjalan, dan hasilnya ditulis ke `hasil/asap/` yang tidak dinilai.

Ke-64 baris itu diambil **acak berstratifikasi** dengan benih 17, yaitu sebanding dengan sebaran label: 23 negatif, 22 netral, 19 positif. Baris awal berkas tidak dipakai, karena `latih.csv` dan `validasi.csv` tersusun berkelompok menurut label. Uji asap pertama mengambil 64 baris awal, yang semuanya negatif. Akibatnya macro-F1 validasinya tepat 1/3 (laporan 023).

Loss uji asap untuk ketiga laju belajar akan tetap sama. Penyebabnya, 64 baris dengan batch 32 hanya menghasilkan 2 langkah, dan langkah pertama memakai laju belajar 0 karena pemanasan. Kedua loss yang dirata-rata dihitung sebelum ada perubahan bobot yang bergantung pada laju belajar. Ini wajar untuk uji asap dan bukan galat.

**Sebelum uji asap diulang**, unggah `paket_fase1.zip` yang baru untuk menggantikan yang lama di Drive (SHA-256-nya ada di laporan 023), lalu pindahkan hasil uji asap lama, karena dibuat dengan kode versi lain. Jika tidak, skrip berhenti dengan pesan "dikerjakan dengan kode yang berbeda":

```text
!mv /content/drive/MyDrive/reviewinsight/hasil/asap /content/drive/MyDrive/reviewinsight/hasil/asap_lama_022
```

```text
!python /content/paket/kode/latih_indobert_colab.py fase1 --paket /content/paket --keluaran /content/drive/MyDrive/reviewinsight/hasil --model indobert-base-p1 --uji-asap
```

Jika berhasil, periksa log-nya: baris `fase 1 dimulai` menyebut sebaran label, baris `bobot awal pytorch_model.bin 497810400 byte, SHA-256 725fead20c01 cocok dengan revisi c2cd0b51ddce` muncul di setiap run, peringatan `num_labels=3 ... incompatible` tidak muncul lagi, dan tidak ada unduhan `model.safetensors`. Setelah itu jalankan pelatihan penuh untuk indobert-base-p1 saja, lalu catat waktu per run dari baris log `selesai dalam ... menit` dan kecepatan dari `baris/detik` di setiap epoch:

```text
!python /content/paket/kode/latih_indobert_colab.py fase1 --paket /content/paket --keluaran /content/drive/MyDrive/reviewinsight/hasil --model indobert-base-p1
```

Di run penuh, baris `langkah 0 ...: dari 16652 baris latih` menunjukkan bahwa panjang token maksimum dihitung dari seluruh data latih. Skrip menolak berjalan jika jumlah baris latih tidak sama dengan manifest paket, dan `evaluasi_indobert.py pilih` memeriksanya lagi di laptop.

Setelah waktu per run diketahui, lanjutkan model lain dengan `--model indobert-lite-base-p1 indolem-base-uncased`.

- **Sesi terputus:** ulangi langkah 3 dan perintah yang sama. Run yang selesai akan dilewati.
- **Memori GPU tidak cukup** (`CUDA out of memory`): tambahkan `--batch 16`, lalu catat di laporan.

### 5. Colab ke laptop: hasil fase 1

```text
!python /content/paket/kode/latih_indobert_colab.py kemas --keluaran /content/drive/MyDrive/reviewinsight/hasil --fase 1
```

Unduh `hasil/hasil_fase1.zip` dari Drive, lalu ekstrak dan pilih konfigurasinya di laptop:

```bash
mkdir -p ai-service/keluaran/indobert/hasil
unzip -o /mnt/c/Users/<nama>/Downloads/hasil_fase1.zip -d ai-service/keluaran/indobert/hasil
ai-service/.venv/bin/python ai-service/indobert/evaluasi_indobert.py pilih
ai-service/.venv/bin/python ai-service/indobert/buat_paket_colab.py fase2
```

`pilih` menulis `pilihan_fase1.json`, yang tidak bisa ditimpa. Jika sebuah model memang dilewati, batasi dengan `--model ...` dan tulis alasannya di laporan.

### 6. Colab: fase 2

Unggah `paket_fase2.zip` ke folder Drive yang sama, lalu jalankan:

```text
!unzip -o -q /content/drive/MyDrive/reviewinsight/paket_fase1.zip -d /content/paket
!unzip -o -q /content/drive/MyDrive/reviewinsight/paket_fase2.zip -d /content/paket
!python /content/paket/kode/latih_indobert_colab.py fase2 --paket /content/paket --keluaran /content/drive/MyDrive/reviewinsight/hasil --uji-asap
!python /content/paket/kode/latih_indobert_colab.py fase2 --paket /content/paket --keluaran /content/drive/MyDrive/reviewinsight/hasil
!python /content/paket/kode/latih_indobert_colab.py kemas --keluaran /content/drive/MyDrive/reviewinsight/hasil --fase 2
```

Bobot model **ketiga benih selalu disimpan** di `hasil/fase2/<run>/model/` dalam format safetensors, sekitar 0,5 GB per benih untuk model base. Tidak ada pilihan untuk melewatinya. Run baru ditandai selesai setelah modelnya tersimpan dan label `config.json`-nya diperiksa. SHA-256 berkas model tercatat di `metadata.json` (`model_disimpan`), dan `putuskan` menolak run yang tidak punya catatan itu. Bobot tidak ikut ke `hasil_fase2.zip`.

### 7. Laptop: keputusan, CPU, dan uji

```bash
unzip -o /mnt/c/Users/<nama>/Downloads/hasil_fase2.zip -d ai-service/keluaran/indobert/hasil
ai-service/.venv/bin/python ai-service/indobert/evaluasi_indobert.py putuskan
```

Jika IndoBERT **lolos** aturan validasi, lakukan dua hal:

1. Unduh folder `model/` milik run benih median, yang namanya ada di `keputusan_validasi.json`, ke `ai-service/keluaran/indobert/model/`.
2. Ukur kecepatan CPU dengan venv `ai-service/.venv-indobert/` (cara memasangnya ada di `kebutuhan_cpu.txt`). Jalankan dua kali, dengan thread bawaan dan dengan `--thread 2`. `kecepatan_cpu.json` ditimpa setiap kali skrip dijalankan, jadi ganti namanya setelah setiap pengukuran:

   ```bash
   HF_HUB_OFFLINE=1 ai-service/.venv-indobert/bin/python ai-service/indobert/ukur_kecepatan_cpu.py
   mv ai-service/keluaran/indobert/kecepatan_cpu.json ai-service/keluaran/indobert/kecepatan_cpu_thread_bawaan.json
   HF_HUB_OFFLINE=1 ai-service/.venv-indobert/bin/python ai-service/indobert/ukur_kecepatan_cpu.py --thread 2
   mv ai-service/keluaran/indobert/kecepatan_cpu.json ai-service/keluaran/indobert/kecepatan_cpu_thread2.json
   ```

   `HF_HUB_OFFLINE=1` membuat huggingface_hub menolak setiap permintaan ke Hub, jadi model dan tokenizer pasti dimuat dari folder lokal (laporan 025).

Jika tidak lolos, langkah CPU dilewati. Dalam kedua keadaan, setelah `keputusan_validasi.json` ditulis, data uji dibuka sekali:

```bash
ai-service/.venv/bin/python ai-service/indobert/evaluasi_indobert.py uji
```

Perintah ini sudah dijalankan sekali oleh pemilik repo pada 24 Desember 2026 (laporan 027). Jika dijalankan lagi, perintah itu akan ditolak, kecuali memakai `--ulang "<alasan>"`. Pembukaan kedua wajib dilaporkan beserta alasannya.

Setelah eksperimen selesai, sebaiknya hapus paket dan hasil di Google Drive, termasuk dari *Trash*.

## Isi folder keluaran IndoBERT

Semua berkas di bawah ini ada di `ai-service/keluaran/indobert/` dan diabaikan Git.

| Berkas | Dibuat oleh | Isi |
|---|---|---|
| `paket_fase1.zip`, `paket_fase2.zip` | `buat_paket_colab.py` | Paket untuk Colab |
| `hasil/` | Diekstrak dari zip Colab | `fase1/`, `fase2/`, `log.txt`, `lingkungan.json`, `pip_freeze_colab.txt` |
| `pilihan_fase1.json` | `evaluasi_indobert.py pilih` | Konfigurasi terpilih dan skor semua run |
| `keputusan_validasi.json` | `evaluasi_indobert.py putuskan` | Benih median, selisih dengan baseline, dan status keempat syarat |
| `uji_sudah_dibuka.json` | `evaluasi_indobert.py uji` | Catatan pembukaan data uji IndoBERT, terpisah dari catatan baseline |
| `perbandingan_akhir.json` | `evaluasi_indobert.py uji` | Metrik uji dan lintas domain kedua model, dengan interval 95% |
| `kecepatan_cpu.json` | `ukur_kecepatan_cpu.py` | Waktu dan RAM di CPU laptop, sebaran label dan panjang token masukan, jumlah thread, serta versi Python, torch, dan transformers. Ditimpa setiap kali skrip dijalankan |
| `konstrain_colab.txt`, `log_pasang_venv_cpu.txt`, `pip_freeze_cpu.txt` | Pemasangan venv CPU (laporan 025) | Versi dari freeze Colab yang dipakai sebagai batas, log pemasangan, dan daftar paket yang benar-benar terpasang |

Prediksi baseline ada di `ai-service/keluaran/prediksi_baseline/`.

## Kapan diubah

- **Model atau revisi diganti:** ubah `MODEL` di `alat_indobert.py` (repo, revisi, `byte_bobot`, dan `sha256_bobot` dari halaman berkas revisi itu), periksa ulang lisensi dan tokenizer-nya, lalu buat ulang paket.
- **Hyperparameter diubah setelah fase 1 berjalan:** jangan dicampur dengan run lama. Pindahkan dulu folder `hasil/fase1/` lama dan catat alasannya di laporan.
- **Kode di folder ini atau `metrik.py`/`prapemrosesan.py` berubah:** buat ulang paket, karena manifest mencatat SHA-256 kode. Run lama di Drive yang dibuat dengan kode sebelumnya harus dipindahkan, karena skrip tidak mau mencampurnya.
- **Aturan keputusan:** jangan diubah setelah hasil validasi fase 2 terlihat.
