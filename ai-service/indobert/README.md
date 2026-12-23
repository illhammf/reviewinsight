# Eksperimen IndoBERT

Folder ini berisi eksperimen kedua untuk analisis sentimen: **IndoBERT**, model bahasa Indonesia yang sudah belajar dari jutaan kalimat, lalu dilatih sedikit lagi (*fine-tuning*) dengan ulasan berlabel. PRD bagian 9 meminta IndoBERT dibandingkan dengan baseline TF-IDF + Logistic Regression di folder induknya.

Laptop pengguna tidak punya GPU, sedangkan melatih IndoBERT di CPU bisa makan waktu berhari-hari. Karena itu pekerjaannya dibagi dua:

- **Pelatihan di Google Colab** (ada GPU), dengan skrip `latih_indobert_colab.py`.
- **Penilaian di laptop**, dengan `metrik.py` yang sama dengan baseline. Supaya angka kedua model bisa dibandingkan, rumus metriknya harus sama persis.

Rencananya ada di [laporan 021](../../docs/laporan/021-rencana-indobert.md), perubahannya di [laporan 022](../../docs/laporan/022-persiapan-indobert.md).

> **Status:** skrip, pengujian, dan dokumentasi selesai. Pelatihan di Colab **belum dijalankan**. Bagian skrip yang memakai `torch` dan `transformers` belum pernah dijalankan dengan pustaka asli, karena keduanya sengaja tidak dipasang di laptop. Bagian itu ditandai `[BELUM DIJALANKAN LOKAL]` di kodenya.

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

**Benih median.** Dari tiga benih, yang dipakai adalah benih dengan skor validasi di tengah, bukan yang terbaik. Dengan begitu hasil yang dilaporkan tidak sekadar benih yang kebetulan beruntung.

**Bootstrap berpasangan.** Baris validasi diambil ulang secara acak 1.000 kali. Di setiap pengambilan dihitung selisih macro-F1 IndoBERT dikurangi baseline pada baris yang sama. Hasilnya interval 95% yang menunjukkan apakah selisih itu bisa terjadi hanya karena kebetulan.

## Aturan keputusan

Aturan ini ditulis sebelum ada hasil. IndoBERT dipakai di backend **hanya jika keempat syarat** berikut terpenuhi:

1. Selisih macro-F1 validasi (IndoBERT benih median dikurangi baseline) **minimal +0,02**. Angka 0,02 adalah pilihan pengguna, bukan standar.
2. Batas bawah interval 95% bootstrap berpasangan **di atas nol**.
3. **Lolos ambang CPU**: 5.000 baris (batas unggahan PRD 7.2) selesai paling lama 10 menit, termasuk waktu muat model, dengan RAM paling banyak 3 GB. PRD bagian 10 hanya menulis "Analisis berjalan di latar belakang", tanpa angka waktu. Pengukuran CPU hanya dilakukan jika syarat 1 dan 2 terpenuhi.
4. **Lisensi aman.** Model berlisensi MIT menurut halaman modelnya, tetapi lisensi data Multilabel dan kamus IndoCollex belum pasti.

Jika satu saja tidak terpenuhi, baseline tetap dipakai. Skor uji hanya dilaporkan dan tidak mengubah keputusan.

## Isi folder

| Berkas | Berjalan di | Butuh torch | Kegunaan |
|---|---|---|---|
| `alat_indobert.py` | Laptop dan Colab | Tidak | Daftar model (dengan revisi commit yang dikunci), hyperparameter, aturan panjang token, urutan batch, jadwal laju belajar, format berkas prediksi, manifest SHA-256, dan ambang CPU |
| `buat_paket_colab.py` | Laptop | Tidak | Membuat `paket_fase1.zip` (latih, validasi, kode) dan `paket_fase2.zip` (teks uji dan lintas domain tanpa label, serta pilihan fase 1) |
| `latih_indobert_colab.py` | Colab | Ya | Perintah `fase1`, `fase2`, dan `kemas`. Menulis hasil ke Google Drive setiap epoch dan melewati run yang sudah selesai |
| `evaluasi_indobert.py` | Laptop | Tidak | Perintah `pilih` (fase 1), `putuskan` (aturan keputusan di validasi), dan `uji` (membuka uji sekali) |
| `simpan_prediksi_baseline.py` | Laptop | Tidak | Menyimpan prediksi per baris baseline yang dibekukan, supaya bisa dibandingkan berpasangan. Sudah dijalankan sekali (laporan 022) |
| `ukur_kecepatan_cpu.py` | Laptop | Ya | Mengukur waktu muat, waktu proses 5.000 baris, dan RAM puncak di CPU. Belum dijalankan |

Pengujiannya ada di `ai-service/test/` (berkas `test_*indobert*`, `test_buat_paket_colab.py`, `test_simpan_prediksi_baseline.py`, dan `test_ukur_kecepatan_cpu.py`). Bagian yang butuh torch tidak diuji di sana.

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

Uji asap memakai 64 baris dan 1 epoch. Gunanya hanya memeriksa bahwa alurnya berjalan, dan hasilnya ditulis ke `hasil/asap/` yang tidak dinilai.

```text
!python /content/paket/kode/latih_indobert_colab.py fase1 --paket /content/paket --keluaran /content/drive/MyDrive/reviewinsight/hasil --model indobert-base-p1 --uji-asap
```

Jika berhasil, jalankan pelatihan penuh untuk indobert-base-p1 saja, lalu catat waktu per run dari baris log `selesai dalam ... menit`:

```text
!python /content/paket/kode/latih_indobert_colab.py fase1 --paket /content/paket --keluaran /content/drive/MyDrive/reviewinsight/hasil --model indobert-base-p1
```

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

Bobot model setiap benih disimpan di `hasil/fase2/<run>/model/` dalam format safetensors. Bobot tidak ikut ke `hasil_fase2.zip`.

### 7. Laptop: keputusan, CPU, dan uji

```bash
unzip -o /mnt/c/Users/<nama>/Downloads/hasil_fase2.zip -d ai-service/keluaran/indobert/hasil
ai-service/.venv/bin/python ai-service/indobert/evaluasi_indobert.py putuskan
```

Jika IndoBERT **lolos** aturan validasi, lakukan dua hal:

1. Unduh folder `model/` milik run benih median, yang namanya ada di `keputusan_validasi.json`, ke `ai-service/keluaran/indobert/model/`.
2. Setelah pemasangan venv CPU disetujui, jalankan `ukur_kecepatan_cpu.py`.

Jika tidak lolos, langkah CPU dilewati. Setelah itu data uji dibuka sekali:

```bash
ai-service/.venv/bin/python ai-service/indobert/evaluasi_indobert.py uji
```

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
| `kecepatan_cpu.json` | `ukur_kecepatan_cpu.py` | Waktu dan RAM di CPU laptop |

Prediksi baseline ada di `ai-service/keluaran/prediksi_baseline/`.

## Kapan diubah

- **Model atau revisi diganti:** ubah `MODEL` di `alat_indobert.py`, periksa ulang lisensi dan tokenizer-nya, lalu buat ulang paket.
- **Hyperparameter diubah setelah fase 1 berjalan:** jangan dicampur dengan run lama. Pindahkan dulu folder `hasil/fase1/` lama dan catat alasannya di laporan.
- **Kode di folder ini atau `metrik.py`/`prapemrosesan.py` berubah:** buat ulang paket, karena manifest mencatat SHA-256 kode.
- **Aturan keputusan:** jangan diubah setelah hasil validasi fase 2 terlihat.
