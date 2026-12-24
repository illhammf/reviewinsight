# 024 — Hasil pelatihan IndoBERT di Colab, pemeriksaan sebelum uji, dan rencana venv CPU

Tanggal: 24 Desember 2026

## Ringkasan

Pemilik repo sudah menjalankan fase 1 (9 run) dan fase 2 (3 benih) di Google Colab. Hasilnya diekstrak ke `ai-service/keluaran/indobert/hasil/`. Pemilik repo juga sudah menjalankan `evaluasi_indobert.py putuskan`. Benih median adalah 18 (run `indobert-base-p1_lr2e-05_b32_s18`), dan IndoBERT **lolos aturan validasi**. Folder model benih 18 sudah diunduh ke `ai-service/keluaran/indobert/model/`.

Prompt ini hanya berisi pemeriksaan, perencanaan, dan dokumentasi:

- tidak ada paket yang dipasang;
- tidak ada venv yang dibuat;
- `evaluasi_indobert.py uji` tidak dijalankan;
- kode di `ai-service/indobert/*.py`, `metrik.py`, dan `prapemrosesan.py` tidak diubah.

Syarat CPU (3) dan lisensi (4) masih terbuka. **Data uji IndoBERT belum dibuka**, karena berkas penanda `ai-service/keluaran/indobert/uji_sudah_dibuka.json` tidak ada. Berkas penanda `ai-service/keluaran/uji_sudah_dibuka.json` memang ada, tetapi itu milik baseline (laporan 020).

Ada dua temuan yang perlu Anda putuskan:

1. **`uji` menghitung metrik uji untuk ketiga benih, bukan hanya benih 18** (bagian [4](#4-disiplin-data-uji)). Kodenya tidak diubah.
2. **Venv CPU juga membutuhkan scikit-learn**, karena `metrik.py` mengimpornya dan `ukur_kecepatan_cpu.py` memuat `metrik.py` lewat `alat_indobert.py` (bagian [2b](#b-daftar-paket-dan-ketersediaan-wheel)).

Semua angka di bawah diambil dari:

- `pilihan_fase1.json`;
- `keputusan_validasi.json`;
- `hasil/fase1/*/metadata.json` dan `hasil/fase2/*/metadata.json`;
- `hasil/log.txt` dan `cadangan_fase1/`.

Laporan ini tidak memuat teks dataset.

## Hasil fase 1

Semua run fase 1 memakai pengaturan yang sama:

- benih 17, batch 32, panjang maksimum 96 token, paling banyak 4 epoch;
- presisi fp16 campuran;
- 16.652 baris latih dan 2.081 baris validasi.

Waktu run adalah `detik_total` di `metadata.json`. Kolom menit hanya hasil bagi dengan 60.

| Model | Laju belajar | macro-F1 validasi terbaik | Epoch terbaik | macro-F1 per epoch (1–4) | Waktu run (detik) | Menit |
|---|---|---|---|---|---|---|
| indobert-base-p1 | 2 × 10⁻⁵ | **0,8146** | 3 | 0,8061 / 0,8048 / 0,8146 / 0,8055 | 358,4 | 6,0 |
| indobert-base-p1 | 3 × 10⁻⁵ | 0,8126 | 4 | 0,8033 / 0,8050 / 0,8101 / 0,8126 | 362,1 | 6,0 |
| indobert-base-p1 | 5 × 10⁻⁵ | 0,8095 | 2 | 0,7905 / 0,8095 / 0,8090 / 0,8094 | 360,5 | 6,0 |
| indobert-lite-base-p1 | 2 × 10⁻⁵ | 0,8076 | 3 | 0,7948 / 0,8033 / 0,8076 / 0,8019 | 234,8 | 3,9 |
| indobert-lite-base-p1 | 3 × 10⁻⁵ | 0,8092 | 3 | 0,7970 / 0,8056 / 0,8092 / 0,8058 | 233,8 | 3,9 |
| indobert-lite-base-p1 | 5 × 10⁻⁵ | 0,8107 | 3 | 0,7977 / 0,8063 / 0,8107 / 0,7996 | 232,5 | 3,9 |
| indolem-base-uncased | 2 × 10⁻⁵ | 0,8002 | 4 | 0,7564 / 0,7948 / 0,7922 / 0,8002 | 351,5 | 5,9 |
| indolem-base-uncased | 3 × 10⁻⁵ | 0,8012 | 4 | 0,7357 / 0,7959 / 0,7956 / 0,8012 | 350,3 | 5,8 |
| indolem-base-uncased | 5 × 10⁻⁵ | 0,7983 | 3 | 0,7487 / 0,7945 / 0,7983 / 0,7960 | 350,8 | 5,8 |

`pilihan_fase1.json` (dibuat 2026-12-24T02:42:40+00:00) memilih **indobert-base-p1, laju belajar 2 × 10⁻⁵, batch 32, panjang maksimum 96** (run `indobert-base-p1_lr2e-05_b32_s17`, macro-F1 validasi 0,8146, epoch terbaik 3). Ketiga model ikut dibandingkan.

Di setiap run, log mencatat bobot awal yang cocok dengan revisi yang dikunci:

- indobert-base-p1: 497.810.400 byte, SHA-256 `725fead20c01…`;
- indobert-lite-base-p1: 46.739.879 byte, `5e934d3f0a09…`;
- indolem-base-uncased: 444.780.374 byte, `f8b5cef307af…`.

## Hasil fase 2

Konfigurasi terpilih diulang dengan benih 17, 18, dan 19. Skor dihitung ulang oleh `putuskan` dari `prediksi_validasi.csv` model akhir. Untuk ketiga benih, `skor_sama_dengan_colab` bernilai `true`. Baseline (laporan 020) bernilai macro-F1 validasi **0,7689**.

| Benih | macro-F1 validasi | Epoch terbaik | macro-F1 per epoch (1–4) | Selisih dengan baseline | Waktu run (detik) |
|---|---|---|---|---|---|
| 17 | 0,8146 | 3 | 0,8061 / 0,8048 / 0,8146 / 0,8055 | +0,0458 | 374,5 |
| **18 (median)** | **0,8151** | 4 | 0,8101 / 0,8037 / 0,8150 / 0,8151 | **+0,0462** | 378,5 |
| 19 | 0,8188 | 3 | 0,7897 / 0,8116 / 0,8188 / 0,8131 | +0,0499 | 381,4 |

Waktu run fase 2 juga mencakup prediksi validasi, uji, dan lintas domain, serta penyimpanan model.

`keputusan_validasi.json` (dibuat 2026-12-24T04:04:59+00:00) mencatat hasil bootstrap berpasangan untuk benih median 18 terhadap baseline, dengan 1.000 ulangan:

- **selisih macro-F1 +0,0462**;
- **interval 95% [+0,0300, +0,0640]**.

## Keputusan validasi dan status syarat

| Syarat | Status di `keputusan_validasi.json` | Keterangan |
|---|---|---|
| 1–2. Aturan validasi | **lolos** (`true`) | Selisih +0,0462 ≥ +0,02, dan batas bawah +0,0300 > 0. Angka 0,02 adalah pilihan pengguna (laporan 022), bukan standar |
| 3. CPU laptop | **belum diukur** | Ambang: 5.000 baris, waktu muat + waktu proses ≤ 600 detik, RAM puncak ≤ 3.072 MB. Rencananya ada di bagian 2 |
| 4. Lisensi | **belum dipastikan** | Model berlisensi MIT menurut halaman modelnya. Lisensi data Multilabel dan kamus IndoCollex belum pasti (bagian 7) |

Kesimpulan di berkas itu: "IndoBERT lolos aturan validasi. Lanjutkan pengukuran CPU dan pemeriksaan lisensi sebelum dipakai di backend." IndoBERT **belum boleh** dipakai di backend sampai syarat 3 dan 4 terpenuhi.

## Aturan sebelum data uji dibuka

Bagian ini ditambahkan pada 24 Desember 2026 (laporan 025). Saat itu `evaluasi_indobert.py uji` belum dijalankan dan CPU belum diukur. Aturannya ditetapkan pemilik repo.

1. **Angka utama uji adalah benih 18**, yaitu `benih_median` di `keputusan_validasi.json`. Di `perbandingan_akhir.json`, angka itu ada di `uji.indobert.per_benih["18"]`. Selisih dengan baseline (`uji.selisih_indobert_kurang_baseline`) juga dihitung dari benih 18. Benih 17 dan 19 hanya dilaporkan sebagai variasi antarbenih dan tidak dipakai untuk memilih apa pun.
2. **Syarat CPU dinilai pada pengaturan thread yang akan dipakai backend.** Kedua pengukuran, dengan thread bawaan dan dengan `--thread 2`, tetap dilaporkan. Jika hasilnya berada dalam ±15% dari ambang, pengukuran diulang sekali dan kedua hasilnya dilaporkan. Dengan ambang di `keputusan_validasi.json`, rentang ±15% itu:
   - waktu muat + waktu proses 5.000 baris: 510–690 detik (ambang 600 detik);
   - RAM puncak: 2.611,2–3.532,8 MB (ambang 3.072 MB).

   Pengaturan thread backend yang menjadi acuan syarat CPU adalah **2 thread** (`--thread 2`). Angka ini ditetapkan pemilik repo sebelum pengukuran dijalankan. Pengukuran dengan thread bawaan tetap dilaporkan, tetapi hanya sebagai informasi.
3. **Skor uji tidak mengubah keputusan.** Keputusan tetap mengikuti `keputusan_validasi.json`, yang dikunci dan tidak bisa ditimpa.
4. **Tempat pengukuran CPU.** CPU diukur di WSL2 (Ubuntu 24.04, kernel 6.6.87.2) pada laptop pengembangan, yaitu AMD Ryzen 3 3250U dengan 2 core dan 4 thread, serta RAM 6.873 MB yang terlihat oleh WSL. Itu bukan server produksi. Hasilnya hanya perkiraan untuk server yang akan menjalankan backend.

## Keterbatasan

1. **Interval bootstrap hanya mewakili pengambilan baris validasi.** Interval [+0,0300, +0,0640] menjawab satu pertanyaan: seberapa besar selisih bisa berubah jika 2.081 baris validasi diambil ulang. Interval itu tidak mencakup variasi akibat benih pelatihan. Satu-satunya gambaran variasi benih adalah sebaran tiga skor (0,8146 sampai 0,8188). Tiga angka terlalu sedikit untuk dibuat interval.

2. **Skor validasi cenderung optimistis.** Ada tiga hal yang dipilih pada 2.081 baris validasi yang sama: konfigurasi dari 9 pilihan, epoch terbaik setiap run, dan benih median. Karena itu skor validasi cenderung lebih tinggi daripada kemampuan model yang sebenarnya. Skor uji, yang belum dibuka, adalah pemeriksaan yang tidak bias, asalkan dibuka sekali dan tidak dipakai untuk memilih apa pun.

3. **Benih 17 fase 2 identik dengan run fase 1.** Kesamaannya bukan hanya sampai empat desimal:
   - loss dan macro-F1 setiap epoch sama sampai presisi penuh;
   - SHA-256 `validasi_epoch_1.csv` sampai `validasi_epoch_4.csv` di `hasil/fase1/indobert-base-p1_lr2e-05_b32_s17/` dan `hasil/fase2/indobert-base-p1_lr2e-05_b32_s17/` sama persis.

   Akibatnya, benih 17 di fase 2 tidak membawa informasi baru. Run itu adalah run yang skornya dipakai untuk memilih konfigurasi. Hanya benih 18 dan 19 yang benar-benar run baru. Untungnya benih median (18) termasuk run baru.

4. **indolem-base-uncased masih naik di epoch 4.** Pada laju belajar 2 × 10⁻⁵ dan 3 × 10⁻⁵, skor terbaiknya ada di epoch 4. Run indobert-base-p1 laju 3 × 10⁻⁵ juga terbaik di epoch 4. Benih 18 di fase 2 pun terbaik di epoch 4, tetapi bedanya dengan epoch 3 hanya 0,0001.
   - Batas 4 epoch ditetapkan sebelum ada hasil (laporan 021–022) dan tidak diubah setelah hasil terlihat.
   - Jadi belum diketahui apakah indolem akan menyusul dengan epoch lebih banyak. Skor terbaiknya 0,8012, sedangkan pilihan fase 1 bernilai 0,8146.

5. **Hasil GPU bisa sedikit berbeda antarjalankan.** Pelatihan memakai presisi fp16 campuran. Menurut pemilik repo, keluaran sel Colab juga memuat peringatan tentang memory efficient attention. Peringatan itu tidak tercatat di `hasil/log.txt`, karena log hanya berisi baris dari skrip, jadi isinya tidak dikutip di sini.
   - Keduanya dapat membuat hasil di GPU sedikit berbeda antarjalankan.
   - Pada sesi ini, ulangan benih 17 kebetulan identik (butir 3). Itu tidak menjamin hal yang sama di GPU, versi pustaka, atau sesi lain.
   - Prediksi di CPU (fp32) hampir pasti sedikit berbeda dari prediksi Colab (fp16 di GPU).

6. **Isi `cadangan_fase1/`.** Folder ini berisi `log.txt`, `lingkungan.json`, dan `pip_freeze_colab.txt` fase 1. Ketiganya dipulihkan dari `hasil_fase1.zip`, karena unzip fase 2 menimpa `hasil/log.txt` dan `hasil/lingkungan.json`. Pemeriksaannya:
   - `cadangan_fase1/log.txt` (70 baris, 11.340 byte) identik per byte dengan 70 baris pertama `hasil/log.txt` (102 baris, 16.101 byte). Log di Drive selalu ditambah di ujungnya, jadi tidak ada baris log fase 1 yang hilang.
   - Kedua `lingkungan.json` identik kecuali baris `waktu`. Isinya: Python 3.13.18, torch 2.14.1+cu130, CUDA 13.0, transformers 5.24.1, tokenizers 0.23.3, huggingface_hub 1.33.0, dan GPU Tesla T4.
   - Kedua `pip_freeze_colab.txt` identik.
   - `waktu` di `hasil/lingkungan.json` (2026-12-24T03:17:05+00:00) bersamaan dengan baris terakhir `hasil/log.txt`. Baris itu mencatat pemanggilan fase 1 setelah fase 2 selesai. Pemanggilan itu melewati ketiga run indobert-base-p1 karena sudah selesai.
   - Lingkungan setiap run fase 2 tetap tercatat di `metadata.json`-nya. Untuk benih 17, isinya sama dengan run fase 1 kecuali `waktu`.

7. **`selisih_validasi.benih: 17` adalah benih bootstrap.** Angka 17 itu adalah benih pengacak bootstrap, bukan benih pelatihan (penjelasan di bagian [5](#5-selisih_validasibenih-17)). Konstanta `alat.BENIH = 17` dipakai untuk dua hal: benih pelatihan fase 1 dan benih pengacak bootstrap.

Keterbatasan tambahan yang ditemukan saat pemeriksaan:

8. **Masukan pengukuran CPU tidak memuat ulasan netral.** `ukur_kecepatan_cpu.py` memakai 5.000 baris pertama `latih.csv`. Hasil hitung label (tanpa membaca teks): 2.662 negatif, 2.338 positif, 0 netral. Panjang token rata-rata kelompok itu mungkin berbeda dari campuran ulasan yang sebenarnya, sehingga waktu proses bisa sedikit berbeda.

## Pemeriksaan per butir

### 1. `.gitignore`

Baris itu sudah ada sejak laporan 022, jadi tidak ada perubahan:

```
18  # venv terpisah untuk mengukur IndoBERT di CPU (torch dan transformers), belum dipasang.
19  /ai-service/.venv-indobert/
```

Bukti, dijalankan dari root project:

```
$ git check-ignore -v ai-service/.venv-indobert/x
.gitignore:19:/ai-service/.venv-indobert/	ai-service/.venv-indobert/x
```

Kode keluar 0, artinya jalur itu diabaikan Git. Folder `ai-service/.venv-indobert/` belum ada.

### 2. Rencana venv CPU (belum dipasang, menunggu persetujuan)

#### a. Versi Python

- Laptop: `/usr/bin/python3` adalah **Python 3.12.3**, satu-satunya Python yang terpasang (`/usr/bin/python3.12`). Laptop berjalan di WSL2 dengan Ubuntu 24.04 dan glibc 2.39.
- Colab: Python 3.13.18.
- Usulan: venv memakai **Python 3.12.3** bawaan (`python3 -m venv`). Memasang Python 3.13 butuh `sudo` dan PPA tambahan, jadi tidak diusulkan.
- Risikonya kecil, karena versi torch dan transformers tetap sama. Selisih numerik CPU dan GPU (butir 5 keterbatasan) jauh lebih besar daripada pengaruh versi Python.

#### b. Daftar paket dan ketersediaan wheel

Ada tiga cara pemeriksaan yang dijalankan tanpa memasang apa pun.

**Pemeriksaan 1: indeks PyTorch.** `pip index versions` hanya menampilkan versi yang cocok dengan Python yang menjalankannya, yaitu cp312 linux x86_64:

```
$ ai-service/.venv/bin/python -m pip index versions torch --index-url https://download.pytorch.org/whl/cpu
WARNING: pip index is currently an experimental command. ...
torch (2.16.0+cpu)
Available versions: 2.16.0+cpu, 2.15.0+cpu, 2.14.1+cpu, 2.14.0+cpu, 2.13.0+cpu, ...
```

Halaman indeks memuat wheel `torch-2.14.1+cpu-cp312-cp312-manylinux_2_28_x86_64.whl` dengan rincian berikut:

- SHA-256 `5a6363570c753812540a05eb82380e329469cbe668643e88111414c12627711f`;
- ukuran 196.253.677 byte, menurut header HEAD;
- butuh glibc 2.28, sedangkan laptop memakai 2.39.

Jadi **torch 2.14.1 tersedia sebagai wheel CPU untuk Python laptop**. Usulan versi pengganti tidak diperlukan.

Perintah yang sama di PyPI untuk transformers, tokenizers, safetensors, huggingface_hub, dan numpy menampilkan versi Colab di daftarnya: 5.24.1, 0.23.3, 0.8.0, 1.33.0, dan 2.4.6.

**Pemeriksaan 2: `pip install --dry-run`.**

```
$ ai-service/.venv/bin/python -m pip install --dry-run --ignore-installed --no-cache-dir \
    --disable-pip-version-check --report laporan_pip.json \
    --index-url https://download.pytorch.org/whl/cpu --extra-index-url https://pypi.org/simple \
    "torch==2.14.1+cpu" "transformers==5.24.1" "tokenizers==0.23.3" "safetensors==0.8.0" \
    "huggingface_hub==1.33.0" "numpy==2.4.6"
...
Would install Jinja2-3.1.6 MarkupSafe-3.0.4 PyYAML-6.0.5 Pygments-2.21.1 annotated-doc-0.0.7
annotated-types-0.8.0 anyio-4.16.0 certifi-2026.11.20 click-8.5.1 filelock-4.7.0 fsspec-2026.9.0
h11-0.16.0 hf-xet-1.8.2 httpcore-1.0.9 httpx-0.29.0 huggingface_hub-1.33.0 idna-3.22
markdown-it-py-4.4.0 mdurl-0.1.2 mpmath-1.3.0 networkx-3.7 numpy-2.4.6 packaging-26.4
pydantic-2.14.4 pydantic_core-2.50.5 regex-2026.12.23 rich-15.0.0 setuptools-84.2.1
shellingham-1.5.4 sympy-1.14.0 tokenizers-0.23.3 torch-2.14.1+cpu tqdm-4.70.2
transformers-5.24.1 typer-0.29.5 typing-inspection-0.4.5 typing_extensions-4.16.0
```

Kode keluar 0, dan ada 38 paket. Semua paket itu juga ada di `pip_freeze_colab.txt`. 30 paket versinya sama. 8 paket berbeda:

- torch hanya berbeda tanda build: `+cpu` dan `+cu130`;
- filelock 4.7.0 (Colab 4.6.1);
- fsspec 2026.9.0 (2026.6.0);
- regex 2026.12.23 (2025.11.3);
- tqdm 4.70.2 (4.67.3);
- typer 0.29.5 (0.29.4);
- rich 15.0.0 (13.9.4);
- Pygments 2.21.1 (2.21.0).

Ternyata pip 24.0 tetap **mengunduh wheel lengkap** ke folder sementara walaupun memakai `--dry-run` (lihat [Kendala](#kendala)). Tidak ada yang terpasang.

**Pemeriksaan 3: API JSON PyPI untuk paket yang tidak ada di dry-run.** Pemeriksaan ini hanya mengambil metadata. Paket ini dibutuhkan karena `metrik.py:9` berisi `from sklearn.metrics import ...`, dan `alat_indobert.py:27` berisi `from metrik import LABEL`. Jadi `ukur_kecepatan_cpu.py` gagal diimpor tanpa scikit-learn. Semua versi Colab di bawah punya wheel untuk cp312 manylinux x86_64 atau `py3-none-any`:

| Paket (versi Colab) | Wheel | Unduhan | Isi terpasang |
|---|---|---|---|
| scikit-learn 1.6.1 | `cp312-cp312-manylinux_2_17_x86_64` | 13,1 MB | 41,5 MB |
| scipy 1.16.3 (butuh numpy <2.6, ≥1.25.2) | `cp312-cp312-manylinux2014_x86_64` | 35,7 MB | 118,4 MB |
| joblib 1.6.0 (butuh cloudpickle ≥3.0) | `py3-none-any` | 0,3 MB | 0,9 MB |
| threadpoolctl 3.8.0 | `py3-none-any` | < 0,1 MB | 0,1 MB |
| cloudpickle 3.1.3 | `py3-none-any` | belum diukur | belum diukur |

Ketujuh paket lain yang versinya berbeda di dry-run juga tersedia di versi Colab: filelock 4.6.1, fsspec 2026.6.0, regex 2025.11.3 (cp312), tqdm 4.67.3, typer 0.29.4, rich 13.9.4, dan Pygments 2.21.0.

**Usulan daftar paket.** Semua paket dikunci ke versi Colab, kecuali torch yang memakai build `+cpu`. Daftarnya ada 43 paket: 38 paket dry-run dengan 7 versi diganti ke versi Colab, ditambah scikit-learn 1.6.1, scipy 1.16.3, joblib 1.6.0, threadpoolctl 3.8.0, dan cloudpickle 3.1.3.

Gabungan 43 paket ini **belum diperiksa oleh resolver pip di laptop**. Kombinasi yang sama memang berdampingan di Colab, tetapi `pip check` di Colab juga tidak dijalankan.

Perintah yang diusulkan, **belum dijalankan**:

```
python3 -m venv ai-service/.venv-indobert
ai-service/.venv-indobert/bin/python -m pip install --no-cache-dir \
    --index-url https://download.pytorch.org/whl/cpu --extra-index-url https://pypi.org/simple \
    -r <berkas daftar 43 paket dengan versi terkunci>
```

Ada dua catatan risiko:

- Memakai dua indeks sekaligus bisa membuat pip mengambil paket bernama sama dari indeks yang salah. Risiko ini dikurangi dengan mengunci versi setiap paket, dan bisa ditutup dengan `--require-hashes`.
- Berkas daftar paket belum dibuat. Jika disetujui, tempatnya perlu ditentukan, misalnya `ai-service/indobert/kebutuhan_cpu.txt`, dan README folder itu ikut diperbarui.

#### c. Ukuran unduhan dan ruang disk

| Bagian | Unduhan | Isi terpasang |
|---|---|---|
| 38 paket dry-run (torch 196,3 MB, numpy 16,6 MB, transformers 13,6 MB, sympy 6,3 MB, hf-xet 4,4 MB, tokenizers 3,4 MB, dll.) | 253,4 MB | 919,6 MB (torch 715,5 MB, numpy 56,5 MB, transformers 54,0 MB, sympy 26,8 MB, hf-xet 12,0 MB, tokenizers 11,7 MB) |
| scikit-learn, scipy, joblib, threadpoolctl | 49,1 MB | 160,9 MB |
| **Jumlah** | **± 302,5 MB** | **± 1.080,5 MB** |

Beberapa catatan:

- Isi terpasang diukur dari daftar isi (*central directory*) setiap wheel. Daftar isi itu diambil dengan permintaan HTTP Range, sehingga hanya 4,06 MB yang terunduh, bukan wheel penuh.
- Angka di atas belum termasuk berkas `.pyc` yang dibuat saat pemasangan, pip di dalam venv, dan cloudpickle.
- **Perkiraan ruang disk venv: 1,2–1,4 GB.** Ini perkiraan, bukan ukuran yang diukur.
- Ruang kosong saat ini (`df -h`): **876 GB** dari 1007 GB di `/dev/sdd`. Folder `model/` sudah memakai sekitar 498 MB.

#### d. Thread dan RAM puncak

Jumlah thread diatur di `ukur_kecepatan_cpu.py:105-106`:

```python
jumlah_thread = jumlah_thread or os.cpu_count()
torch.set_num_threads(jumlah_thread)
```

- Opsi `--thread` (baris 172) bawaannya `None`, sehingga yang dipakai adalah `os.cpu_count()`.
- Di laptop ini nilainya **4**. Ryzen 3 3250U punya 2 core fisik × 2 thread.
- Thread antar-operasi (`torch.set_interop_threads`) tidak diatur.
- Usulan: ukur dua kali, sekali dengan bawaan (4 thread) dan sekali dengan `--thread 2`. Pada CPU dengan SMT, jumlah thread sama dengan core fisik kadang lebih cepat.
- `kecepatan_cpu.json` ditimpa setiap kali skrip dijalankan (baris 161). Salin hasilnya di antara dua pengukuran.

RAM puncak diukur di `ukur_kecepatan_cpu.py:140-141`:

```python
# ru_maxrss di Linux dalam kilobyte.
ram_mb = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1024
```

- Nilai ini adalah RSS tertinggi seluruh proses selama hidupnya. Isinya mencakup Python, pustaka, model yang dimuat ulang `ulangan` kali, 5.000 teks, dan tokenisasi.
- Nilainya dibaca sekali di akhir, setelah semua batch.
- Sebelum setiap muat ulang, model lama dilepas dulu (`del tokenizer, model` dan `gc.collect()`, baris 110-112). Meski begitu, pengalokasi memori belum tentu mengembalikan memori ke OS. Jadi angka ini cenderung batas atas.
- Pembagian dengan 1024 menghasilkan MiB, tetapi ditulis "MB". Ambang 3.072 juga memakai satuan yang sama, jadi perbandingannya tetap konsisten.
- RAM yang terlihat oleh WSL: total 6.873 MB, dan yang tersedia saat diperiksa 4.227 MB. Tutup aplikasi lain saat mengukur.

#### e. Usulan opsional: kecocokan prediksi CPU dengan Colab (tidak diimplementasikan)

Pemeriksaan ini hanya memakai data validasi, tidak menyentuh data uji, dan hanya mencetak angka:

1. Muat `ai-service/keluaran/indobert/model/` di CPU. Siapkan tokenisasi yang sama dengan pelatihan, yaitu huruf kecil dan panjang maksimum 96.
2. Ramalkan sampel baris validasi. Misalnya 500 baris berstrata dengan `alat.subset_berstrata(..., 500, 17)`, atau seluruh 2.081 baris.
3. Bandingkan argmax-nya dengan argmax `hasil/fase2/indobert-base-p1_lr2e-05_b32_s18/prediksi_validasi.csv`, untuk nomor baris yang sama.
4. Cetak hanya jumlah yang cocok, misalnya "cocok 498 dari 500". Jika perlu, cetak juga selisih peluang terbesar. Jangan cetak teks atau nomor baris.

Hasilnya diharapkan hampir semua cocok. Selisih kecil wajar, karena Colab memakai fp16 di GPU dan laptop fp32 di CPU. Jika banyak yang tidak cocok, berarti ada yang salah saat memuat model atau tokenizer di laptop. Pemeriksaan ini butuh kode baru dan torch, jadi menunggu persetujuan.

### 3. Pemeriksaan folder model di `ukur_kecepatan_cpu.py`

**(a) Memuat dari folder lokal tanpa internet: sebagian.** Model dan tokenizer dimuat dari jalur folder (`MODEL_BAWAAN = KELUARAN_BAWAAN / "model"`, baris 50):

```python
114        tokenizer = AutoTokenizer.from_pretrained(folder_model)
115        model = AutoModelForSequenceClassification.from_pretrained(folder_model)
```

- **Tidak ada `local_files_only=True`**, dan `HF_HUB_OFFLINE` juga tidak diatur.
- Karena argumennya jalur folder yang ada, transformers membacanya sebagai folder lokal. Biasanya tidak ada unduhan.
- Satu-satunya pengaman jaringan adalah `colab._impor_torch()` (baris 101), yang mengatur `DISABLE_SAFETENSORS_CONVERSION=1` (`latih_indobert_colab.py:342`).
- Bandingkan dengan kode pelatihan, yang selalu memberi `local_files_only=True` (`latih_indobert_colab.py:428`, `444`, `446`).
- Jadi pengaman di skrip CPU **tidak setara** secara tegas. Jika jalur folder salah ketik dan berbentuk seperti nama repo, transformers bisa mencoba Hub.
- `tokenizer_config.json` hasil simpanan memang memuat `"local_files_only": true` dan `"do_lower_case": true`. Pengaruh kunci `local_files_only` di berkas itu saat dimuat belum dipastikan.
- Saran tanpa mengubah kode: jalankan dengan `HF_HUB_OFFLINE=1` di depan perintah.

**(b) Isi folder dan SHA-256: kurang.** `periksa_syarat` (baris 67-84) hanya memeriksa satu berkas:

```python
76    if not (folder_model / "config.json").exists():
77        raise FileNotFoundError(...)
```

Skrip **tidak** memeriksa bahwa `model.safetensors`, `tokenizer.json`, dan `tokenizer_config.json` ada. Skrip juga **tidak** mencocokkan SHA-256 dengan `model_disimpan` di `metadata.json` benih 18. Ini kekurangan, dan kodenya tidak diubah.

Sebagai ganti, saya memeriksanya sekali secara terpisah dan hanya membaca:

```
config.json cocok byte 1258
model.safetensors cocok byte 497798148
tokenizer.json cocok byte 709124
tokenizer_config.json cocok byte 377
berkas lain di model/: []
```

Keempat SHA-256 cocok dengan `hasil/fase2/indobert-base-p1_lr2e-05_b32_s18/metadata.json`. Ini sama dengan hasil pemeriksaan pemilik repo. `model.safetensors` benih 18 (`5706548e63e4…`) berbeda dengan benih 17 (`3231e9865ce6…`) dan benih 19 (`b98d36b2775d…`), jadi folder ini memang milik benih 18.

**(c) Label: ada.** Pemeriksaannya di baris 78-80:

```python
78    masalah = alat.periksa_label_konfigurasi(alat.baca_json(folder_model / "config.json"))
79    if masalah:
80        raise ValueError(...)
```

`alat_indobert.periksa_label_konfigurasi` (baris 205-222) membandingkan `id2label` dan `label2id` dengan `0: negatif, 1: netral, 2: positif`. Hasilnya untuk `model/config.json`: tidak ada masalah. Isi `id2label` adalah `{"0": "negatif", "1": "netral", "2": "positif"}`.

### 4. Disiplin data uji

**Hanya berjalan jika `keputusan_validasi.json` ada: benar.** Lihat `evaluasi_indobert.py:359-361` di `nilai_uji`:

```python
359    jalur_keputusan = keluaran / "keputusan_validasi.json"
360    if not jalur_keputusan.exists():
361        raise FileNotFoundError(f"... data uji dibuka setelah keputusan validasi.")
```

**Hanya membaca `prediksi_uji.csv` benih 18 dan tidak menghitung metrik uji benih 17 dan 19: tidak benar.** Kodenya bekerja sebagai berikut:

- Baris 364: `runs = _runs_fase2(...)` mengambil run untuk **setiap** benih di `pilihan["benih_fase2"]`, yaitu 17, 18, dan 19 (baris 234-247).
- Baris 376-379 membaca `prediksi_uji.csv` dan prediksi lintas domain milik **ketiga** benih:

  ```python
  376    peluang_indobert = {
  377        meta["benih"]: {nama: _baca_prediksi_sepanjang(folder / f"prediksi_{nama}.csv", jumlah[nama]) for nama in daftar_set}
  378        for meta, folder in runs
  379    }
  ```

- Baris 380-383: `catat_pembukaan` hanya mencatat SHA-256 `prediksi_uji.csv` benih median.
- Baris 386-390 menghitung metrik uji lengkap dan interval bootstrap untuk **setiap** benih:

  ```python
  386    per_benih = {}
  387    for benih, peluang in peluang_indobert.items():
  388        tebak = alat.tebakan(peluang["uji"])
  389        per_benih[str(benih)] = metrik_klasifikasi(label, tebak)
  390        per_benih[str(benih)]["interval_95_macro_f1"] = list(bootstrap_macro_f1(label, tebak, LABEL, ulangan, alat.BENIH))
  ```

- Baris 412-417 juga menghitung macro-F1 lintas domain per benih (`indobert_per_benih_macro_f1`) untuk ketiga benih.
- Hanya selisih dengan baseline (baris 398-400) dan metrik lintas domain utama (baris 407) yang memakai benih median saja.

Ada satu pengaman. `keputusan_validasi.json` tidak bisa ditimpa: `putuskan` berhenti dengan `FileExistsError` di baris 267-268. Jadi skor uji benih 17 dan 19 tidak bisa lagi mengubah pilihan benih untuk backend. Meski begitu, kodenya tidak sesuai dengan aturan yang Anda tulis. Kodenya tidak diubah, dan pilihannya ada di [Langkah berikutnya](#langkah-berikutnya).

Catatan: SHA-256 kode yang dicatat di manifest dan `metadata.json` hanya mencakup empat berkas, yaitu `latih_indobert_colab.py`, `alat_indobert.py`, `metrik.py`, dan `prapemrosesan.py`. `evaluasi_indobert.py` dan `ukur_kecepatan_cpu.py` tidak termasuk. Jadi mengubah kedua berkas itu tidak membatalkan run di Colab.

### 5. `selisih_validasi.benih: 17`

Angka ini adalah **benih pengacak bootstrap**, bukan benih pelatihan. Di `evaluasi_indobert.py:294` dalam `putuskan`, prediksi benih median diambil dari `median["tebak"]`, sedangkan argumen benihnya adalah konstanta:

```python
294    selisih = bootstrap_selisih(label, tebak_baseline, median["tebak"], LABEL, ulangan, alat.BENIH)
```

Konstanta itu ada di `alat_indobert.py:75`:

```python
75  BENIH = 17
```

Di `metrik.py`, benih itu hanya dipakai untuk mengacak nomor baris, lalu disalin ke hasil:

```python
60  def _sampel_bootstrap(n: int, ulangan: int, benih: int) -> np.ndarray:
62      return np.random.default_rng(benih).integers(0, n, size=(ulangan, n))
...
86          _macro_f1_kode(b[i], tb[i], k) - _macro_f1_kode(b[i], ta[i], k) for i in _sampel_bootstrap(len(b), ulangan, benih)
...
93          "benih": benih,
```

Angkanya kebetulan sama dengan benih pelatihan fase 1, karena konstanta yang sama juga dipakai di `pilih` (baris 154, `m["benih"] == alat.BENIH`). Benih pelatihan yang dinilai tercatat terpisah di `benih_median: 18` dan `id_run_median`. Kodenya tidak diubah.

### 7. Lisensi Multilabel di `data/README.md`

**Tidak ada zip Multilabel yang diunduh pemilik repo.** Pencarian dilakukan di seluruh repo, lalu di `/home/ilhamfirmansyah` dan di `Downloads`, `Desktop`, serta `Documents` di Windows sampai kedalaman tiga folder. Nama yang dicari mengandung "multilabel", "ricco", "8268213", "emotion", atau "LICENSE". Yang ditemukan hanya satu berkas CSV, `C:\Users\HP\Downloads\Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review.csv` (2.377.115 byte). SHA-256-nya sama dengan salinan di `data/mentah/`. Karena tidak ada zip, berkas `LICENSE` tidak terunduh dan isinya tidak bisa ditampilkan.

Rekaman Zenodo dibaca ulang lewat API (`https://zenodo.org/api/records/8268213`) pada 24 Desember 2026. Isinya: `license: {"id": "other-open"}`, `rights: null`, bertipe Software, versi "CreateCodeForPaper", 2023-08-21, satu zip 826.155 byte.

Di bagian "Sumber data", baris tabel dan butir "Hal yang perlu diingat" untuk Multilabel sekarang hanya memuat tiga fakta:

1. rekaman Zenodo 8268213 menulis hak "Other (Open)" tanpa keterangan lanjutan;
2. artikel Data in Brief menyatakan lisensi CC BY hanya untuk artikelnya;
3. lisensi dataset belum terpastikan.

Kalimat lama berikut dihapus dari kolom lisensi dan butir catatan:

- "berkas `LICENSE` di zip belum dibaca";
- "Artikel menyatakan data hanya untuk penelitian nirlaba dan tidak boleh diperjualbelikan".

Kolom "Kecocokan dengan berkas lokal", yang menyebut isi zip menurut pratinjau Zenodo, tidak diubah.

### 8. `ai-service/indobert/README.md`

Hanya blok "Status" (baris 12) yang diganti. Isinya sekarang:

- fase 1 (9 run) dan fase 2 (3 benih) sudah selesai di Colab dengan kode versi laporan 023;
- SHA-256 kode di `metadata.json` keduabelas run sama dengan kode di repo (diperiksa);
- `keputusan_validasi.json` menyatakan IndoBERT lolos aturan validasi;
- pengukuran CPU dan pembukaan data uji belum dijalankan.

Kalimat "Pelatihan penuh belum dijalankan" dan "versi baru ini belum pernah dijalankan dengan torch dan transformers asli" ikut hilang bersama blok lama. Tidak ada kalimat lain di README itu yang menyebut pelatihan belum dijalankan. "Belum dijalankan" di tabel berkas (baris 63) tentang `ukur_kecepatan_cpu.py`, dan itu masih benar. Tidak ada angka hasil uji.

## Berkas yang dibuat atau diubah

| Berkas | Perubahan |
|---|---|
| `docs/laporan/024-hasil-pelatihan-indobert.md` | Baru (laporan ini) |
| `data/README.md` | Kolom lisensi dan butir catatan Multilabel diganti dengan tiga fakta (butir 7). Tanggal baca ulang Zenodo ditambahkan |
| `ai-service/indobert/README.md` | Blok "Status" diganti (butir 8) |

Tidak diubah: `.gitignore` (barisnya sudah ada), semua berkas `.py`, dan isi `ai-service/keluaran/`. Semua berkas di atas milik uid 1000. Selain itu, 91 berkas `__pycache__` milik root yang terbentuk saat tes dijalankan sudah dikembalikan ke uid 1000.

## Cara menjalankan

Pemeriksaan di laporan ini bisa diulang tanpa torch, dari folder root project:

```
git check-ignore -v ai-service/.venv-indobert/x
ai-service/.venv/bin/python -m pip index versions torch --index-url https://download.pytorch.org/whl/cpu
sha256sum ai-service/keluaran/indobert/model/*
ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test
python3 -m unittest discover -s data/skrip
```

Pengukuran CPU dan `evaluasi_indobert.py uji` **belum boleh** dijalankan. Keduanya menunggu persetujuan venv dan keputusan tentang butir 4.

## Hasil pengujian yang benar-benar dijalankan

| Perintah | Hasil |
|---|---|
| `ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test` | `Ran 145 tests` … `OK` |
| `python3 -m unittest discover -s data/skrip` | `Ran 46 tests` … `OK` |
| `git check-ignore -v ai-service/.venv-indobert/x` | `.gitignore:19:/ai-service/.venv-indobert/	ai-service/.venv-indobert/x` |
| Pencocokan SHA-256 `model/` dengan `model_disimpan` benih 18 | 4 dari 4 cocok, tidak ada berkas lain |
| `periksa_label_konfigurasi` pada `model/config.json` | Tidak ada masalah |
| SHA-256 kode di 12 `metadata.json` dibandingkan dengan kode repo | 12 dari 12 sama |
| Benih 17: fase 1 dibandingkan dengan fase 2 | Loss dan macro-F1 sama sampai presisi penuh, `validasi_epoch_1..4.csv` identik per byte |
| `cadangan_fase1/log.txt` dibandingkan dengan 70 baris pertama `hasil/log.txt` | Identik per byte |
| Pemeriksaan bahwa `ai-service/.venv` belum berisi torch dan transformers | `torch None`, `transformers None` |

Yang **tidak** dijalankan:

- pemasangan paket dan pembuatan venv;
- `ukur_kecepatan_cpu.py`;
- `evaluasi_indobert.py uji`;
- bagian kode apa pun yang membutuhkan torch;
- resolver pip untuk daftar 43 paket.

## Kendala

- **Dry-run pip mengunduh wheel lengkap.** pip 24.0 memakai metadata PEP 658 untuk menyusun daftar, tetapi `install --dry-run` tetap mengunduh semua wheel ke folder sementara. Totalnya ± 253,4 MB, termasuk torch 196,3 MB. Ini **terjadi dua kali**, karena perintah diulang untuk menyimpan log lengkap. Tidak ada yang terpasang, karena `--no-cache-dir` dipakai. Setelahnya tidak ada sisa folder `pip-*` di `/tmp`. Cache pip hari ini hanya bertambah 11 berkas (± 1,1 MB) dari halaman indeks, dan `ai-service/.venv` tetap tanpa torch. Untuk pemeriksaan berikutnya dipakai API JSON PyPI dan permintaan Range, yang tidak mengunduh wheel.
- **Peringatan memory efficient attention** tidak tercatat di berkas mana pun yang bisa dibaca di laptop. Isinya tidak bisa dipastikan atau dikutip.
- **Satu berkas di `.git` milik root**: `.git/gk/config`. Berkas itu dibuat oleh alat Git Anda sendiri, bukan oleh sesi ini. Perintah untuk mengembalikannya: `sudo chown -R 1000:1000 /home/ilhamfirmansyah/perkuliahan/reviewinsight/.git`.
- **README lain belum diperbarui.** Dua README masih menyebut status lama, tetapi keduanya di luar cakupan prompt ini, jadi tidak diubah:
  - `README.md` di root, baris 199, hanya menyebut uji asap pertama dan perbaikan skrip;
  - `ai-service/README.md` baris 8 menulis "versi laporan 023 dan pelatihan penuh belum".

## Langkah berikutnya

1. **Putuskan perilaku `uji` (butir 4).** Ada dua pilihan:
   - **A.** Biarkan apa adanya. Skor uji ketiga benih ikut dilaporkan sebagai gambaran variasi benih, sedangkan keputusan tetap terkunci di `keputusan_validasi.json`. Aturan di laporan perlu ditulis ulang supaya sesuai kode.
   - **B.** Ubah `evaluasi_indobert.py` supaya hanya membaca dan menilai `prediksi_uji.csv` benih 18, lalu tambah tes untuk itu. Perubahan ini tidak menyentuh berkas yang dicatat manifest.

   Saya menyarankan **B**, karena sesuai dengan aturan yang Anda tulis. Keduanya butuh persetujuan, dan `uji` sebaiknya baru dijalankan sesudahnya.
2. **Setujui atau ubah rencana venv (bagian 2):** Python 3.12.3, 43 paket terkunci ke versi Colab dengan torch `2.14.1+cpu`, dan scikit-learn 1.6.1. Setelah disetujui, buat berkas daftar paket, pasang, lalu jalankan `HF_HUB_OFFLINE=1 ai-service/.venv-indobert/bin/python ai-service/indobert/ukur_kecepatan_cpu.py` dua kali (bawaan dan `--thread 2`).
3. Opsional: setujui pemeriksaan kecocokan prediksi CPU di validasi (bagian 2e) dan pemeriksaan SHA-256 folder `model/` di `ukur_kecepatan_cpu.py` (bagian 3b). Keduanya mengubah atau menambah kode.
4. **Syarat 4 (lisensi):** pastikan lisensi Multilabel ke penulis atau Zenodo, dan lisensi kamus IndoCollex.
5. Setelah syarat 3 dan 4 jelas, perbarui `README.md` root dan `ai-service/README.md`.
