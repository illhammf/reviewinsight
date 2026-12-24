# 027 — Hasil uji IndoBERT dan baseline (pembukaan pertama)

Tanggal: 24 Desember 2026

## Ringkasan

Pemilik repo menjalankan `evaluasi_indobert.py uji` sekali. Hasilnya ada di `ai-service/keluaran/indobert/perbandingan_akhir.json`:

- 19.418 byte;
- SHA-256 `e129078e96004caab0b2c63af67b9763fb2e8e10917c084eff6968b881e58c78`;
- `dibuat` 2026-12-24T12:08:21+00:00;
- `pembukaan_ke` 1.

**Angka utama (benih 18, 2.081 ulasan uji, 3 kelas):**

- IndoBERT: macro-F1 **0,8241** (interval 95%: 0,8081–0,8393);
- baseline: macro-F1 **0,7832** (interval 95%: 0,7672–0,8005);
- selisih berpasangan IndoBERT dikurangi baseline: **+0,0409**, interval 95% [+0,0236, +0,0580].

**Status syarat:** syarat 1–3 terpenuhi. Syarat 4 (lisensi) **terpenuhi bersyarat** untuk penggunaan akademik nonkomersial tanpa membagikan data atau bobot model, dan harus diklarifikasi sebelum rilis publik atau komersial. Keputusan syarat 4 dibuat atas dasar lisensi, bukan skor uji.

**Keputusan backend** mengikuti aturan yang ditulis sebelum ada hasil (laporan 022). Menurut aturan itu, IndoBERT benih 18 menjadi model sentimen backend, dengan batas pemakaian dari syarat 4. Backend belum dibuat, jadi IndoBERT belum benar-benar dipakai aplikasi.

Semua angka diambil dari `perbandingan_akhir.json` dan `keputusan_validasi.json`, kecuali yang sumbernya disebut lain. Saya tidak menjalankan `evaluasi_indobert.py uji` dan tidak mengubah kode `.py`. Laporan ini tidak memuat teks dataset.

## Kecocokan isi berkas

Sebelum angkanya dipakai, saya memeriksa hal berikut:

- **Penanda pembukaan.** `ai-service/keluaran/indobert/uji_sudah_dibuka.json` (203 byte) memuat satu catatan: waktu 2026-12-24T12:08:17+00:00 dan alasan "pembukaan pertama". Nilai `sidik_model`-nya, `c1fe4199…`, sama dengan SHA-256 `prediksi_uji.csv` benih 18 di `hasil/fase2/indobert-base-p1_lr2e-05_b32_s18/`. Nama kolomnya memang `sidik_model`, tetapi isinya adalah sidik berkas prediksi uji.
- **Blok keputusan.** `benih_median`, `selisih_validasi`, `syarat`, dan `kesimpulan` di `perbandingan_akhir.json` sama persis dengan `keputusan_validasi.json`.
- **Baseline sama dengan laporan 020.** Angka baseline di berkas ini sama dengan laporan 020, jadi baseline yang dibandingkan adalah model yang dibekukan:
  - uji: akurasi 0,7847, macro-F1 0,7832, interval 0,7672–0,8005;
  - lintas domain PRDECT-ID: akurasi ketat 0,7143, macro-F1 0,7824, 19,9% ditebak netral;
  - Edelweiss: akurasi ketat 0,6850, macro-F1 0,7775, 23,2% ditebak netral.
- **Selisih uji.** Macro-F1 benih 18 dikurangi macro-F1 baseline sama dengan `selisih` di berkas, yaitu +0,040858.
- **Matriks kebingungan.** Isi setiap matriks berjumlah 2.081. Jumlah per label 761 negatif, 709 netral, dan 611 positif, sama dengan laporan 020.
- **Bootstrap.** Semua interval dibuat dengan 1.000 ulangan dan benih acak 17 (`alat.BENIH`). Angka 17 ini benih pengambilan ulang baris, bukan benih pelatihan.

## Hasil uji Multilabel (3 kelas, 2.081 ulasan)

| Model | Akurasi | Macro-precision | Macro-recall | Macro-F1 | Interval 95% macro-F1 |
|---|---|---|---|---|---|
| **IndoBERT benih 18** (angka utama) | 0,8241 | 0,8254 | 0,8232 | **0,8241** | 0,8081–0,8393 |
| Baseline (TF-IDF + Logistic Regression) | 0,7847 | 0,7870 | 0,7815 | **0,7832** | 0,7672–0,8005 |

Ulasan yang ditebak benar: 1.715 oleh IndoBERT dan 1.633 oleh baseline.

**Selisih berpasangan** dihitung dengan bootstrap pada baris uji yang sama untuk kedua model: **+0,0409**, interval 95% **[+0,0236, +0,0580]**. Seluruh interval berada di atas nol.

F1 per kelas:

| Kelas | Jumlah | IndoBERT benih 18 | Baseline | Selisih |
|---|---|---|---|---|
| Negatif | 761 | 0,8544 | 0,8321 | +0,0223 |
| Netral | 709 | 0,7736 | 0,7248 | +0,0488 |
| Positif | 611 | 0,8443 | 0,7928 | +0,0515 |

Netral tetap kelas terlemah pada kedua model.

Matriks kebingungan (baris = label sebenarnya, kolom = tebakan):

| IndoBERT benih 18 | negatif | netral | positif |
|---|---|---|---|
| negatif | 663 | 80 | 18 |
| netral | 99 | 545 | 65 |
| positif | 29 | 75 | 507 |

| Baseline | negatif | netral | positif |
|---|---|---|---|
| negatif | 659 | 84 | 18 |
| netral | 122 | 511 | 76 |
| positif | 42 | 106 | 463 |

## Variasi antarbenih

Benih 17 dan 19 hanya dilaporkan sebagai variasi. Keduanya tidak dipakai untuk memilih apa pun (laporan 024, aturan 1).

| Benih | Macro-F1 validasi | Macro-F1 uji | Interval 95% uji | Selisih uji dengan baseline |
|---|---|---|---|---|
| 17 | 0,8146 | 0,8250 | 0,8096–0,8403 | +0,0418 |
| **18** | 0,8151 | **0,8241** | 0,8081–0,8393 | **+0,0409** |
| 19 | 0,8188 | 0,8248 | 0,8089–0,8404 | +0,0416 |

- Di uji, ketiga benih hanya berbeda 0,0009 (0,8241–0,8250). Di validasi bedanya 0,0041.
- Di uji, benih 18 kebetulan sedikit di bawah dua benih lainnya. Benih 18 tetap angka utama karena dipilih dari validasi sebelum uji dibuka.
- Selisih benih 17 dan 19 di kolom terakhir saya hitung sendiri, yaitu macro-F1 benih dikurangi macro-F1 baseline. Berkas hanya memuat interval selisih untuk benih 18.

## Hasil lintas domain (2 kelas)

Model dilatih dengan ulasan aplikasi tiga kelas. Set lintas domain hanya berlabel negatif dan positif. Hasilnya dinilai dengan dua cara (`metrik.metrik_lintas_domain`):

- **ketat:** tebakan netral dihitung salah, lalu macro-F1 dirata-rata dari negatif dan positif;
- **paksa dua kelas:** setiap teks diberi label negatif atau positif, tergantung peluang mana yang lebih besar. Peluang netral diabaikan.

Macro-F1 di sini adalah rata-rata dua kelas, jadi tidak bisa dibandingkan langsung dengan uji tiga kelas (laporan 020). Angka IndoBERT berasal dari benih 18.

| Set | Ukuran | IndoBERT benih 18 | Baseline | Selisih berpasangan |
|---|---|---|---|---|
| PRDECT-ID (5.222: 2.722 negatif, 2.500 positif) | Macro-F1 ketat | 0,8876 (0,8805–0,8949) | 0,7824 (0,7713–0,7926) | +0,1052 [+0,0953, +0,1152] |
| | Macro-F1 paksa dua kelas | 0,9606 (0,9553–0,9657) | 0,8516 (0,8418–0,8609) | +0,1090 [+0,0994, +0,1187] |
| | Ditebak netral | 15,9% (831) | 19,9% (1.040) | – |
| Edelweiss CLEAN (1.327: 336 negatif, 991 positif) | Macro-F1 ketat | 0,8275 (0,8069–0,8472) | 0,7775 (0,7552–0,7970) | +0,0500 [+0,0288, +0,0713] |
| | Macro-F1 paksa dua kelas | 0,8886 (0,8674–0,9081) | 0,8049 (0,7819–0,8273) | +0,0837 [+0,0622, +0,1044] |
| | Ditebak netral | 21,9% (291) | 23,2% (308) | – |

Persentase ulasan yang ditebak netral menurut label sebenarnya:

| Set | Model | Label negatif | Label positif |
|---|---|---|---|
| PRDECT-ID | IndoBERT | 7,2% | 25,4% |
| PRDECT-ID | Baseline | 13,1% | 27,4% |
| Edelweiss | IndoBERT | 12,5% | 25,1% |
| Edelweiss | Baseline | 12,2% | 26,9% |

Pada kedua model, ulasan berlabel positif lebih sering ditebak netral daripada ulasan berlabel negatif.

Macro-F1 lintas domain per benih:

| Set | Cara | Benih 17 | Benih 18 | Benih 19 | Rentang |
|---|---|---|---|---|---|
| PRDECT-ID | ketat | 0,9120 | 0,8876 | 0,8860 | 0,0260 |
| PRDECT-ID | paksa dua kelas | 0,9618 | 0,9606 | 0,9602 | 0,0016 |
| Edelweiss | ketat | 0,8168 | 0,8275 | 0,8325 | 0,0157 |
| Edelweiss | paksa dua kelas | 0,8874 | 0,8886 | 0,8862 | 0,0024 |

Antarbenih, skor ketat jauh lebih bervariasi daripada skor paksa dua kelas. Perbedaan kedua cara itu hanya pada tebakan netral. Jadi kemungkinan besar benih-benih itu terutama berbeda dalam seberapa sering menebak netral. Persentase netral benih 17 dan 19 tidak ada di berkas, jadi dugaan ini belum diperiksa langsung.

## Perbandingan dengan validasi

Validasi dan uji sama-sama berisi 2.081 ulasan dari pembagian yang sama (laporan 020).

| | Validasi | Uji | Uji dikurangi validasi |
|---|---|---|---|
| IndoBERT benih 18 | 0,8151 | 0,8241 | +0,0090 |
| Baseline | 0,7689 | 0,7832 | +0,0143 |
| Selisih berpasangan | +0,0462 [+0,0300, +0,0640] | +0,0409 [+0,0236, +0,0580] | −0,0054 |

- Skor uji kedua model lebih tinggi daripada validasi. Ketiga benih IndoBERT juga naik, antara +0,0060 dan +0,0104.
- Selisih IndoBERT dengan baseline turun 0,0054 di uji. Seandainya aturan validasi diterapkan pada uji, selisih +0,0409 tetap di atas +0,02 dan batas bawahnya tetap di atas nol. Ini hanya pemeriksaan kecocokan, bukan dasar keputusan (laporan 024, aturan 3).
- Skor validasi kedua model masih berada di dalam interval uji masing-masing (0,8151 di dalam 0,8081–0,8393; 0,7689 di dalam 0,7672–0,8005).

## Status keempat syarat

| Syarat (laporan 022) | Status | Dasar |
|---|---|---|
| 1. Selisih macro-F1 validasi ≥ +0,02 | **Terpenuhi** | +0,0462 (`keputusan_validasi.json`) |
| 2. Batas bawah interval 95% > 0 | **Terpenuhi** | +0,0300 (`keputusan_validasi.json`) |
| 3. Ambang CPU | **Terpenuhi** | Laporan 026: 364,68 detik dari ambang 600, dan RAM puncak 1.216,23 MB dari ambang 3.072 MB, dengan 2 thread. Berkas acuannya `kecepatan_cpu_thread2.json`, SHA-256 `b0f3a5686378a3c3b5160497e57879a495a9c5e66f6c845644561b39b602bddb`. Berkas itu sekarang hanya-baca (`-r--r--r--`) |
| 4. Lisensi aman | **Terpenuhi bersyarat** untuk penggunaan akademik nonkomersial tanpa membagikan data atau bobot model, dan harus diklarifikasi sebelum rilis publik atau komersial | Bagian berikut |

`perbandingan_akhir.json` masih menulis status CPU "belum diukur" dan status lisensi "belum dipastikan". Sebabnya, berkas itu menyalin `syarat` dari `keputusan_validasi.json` (`evaluasi_indobert.py` baris 428). `keputusan_validasi.json` ditulis pada 2026-12-24T04:04:59+00:00, sebelum CPU diukur (11:14:36+00:00) dan sebelum keputusan syarat 4. Berkas itu dikunci, jadi tidak ditulis ulang. Status yang berlaku adalah tabel di atas: syarat 3 dari laporan 026, syarat 4 dari laporan ini.

### Dasar keputusan syarat 4

Pemilik repo memilih status syarat 4 pada 24 Desember 2026, sesudah data uji dibuka. **Dasarnya lisensi, bukan skor uji.** Status ini berlaku sama untuk baseline, karena baseline dan IndoBERT sama-sama dilatih dari data Multilabel. Faktanya:

1. **Model IndoBERT** (`indobert-base-p1`) berlisensi MIT menurut halaman modelnya (laporan 024).
2. **Data Multilabel.**
   - Berkas `LICENSE` di repo GitHub penulis, [github.com/Ricco48/Multilabel-Sentiment-and-Emotion-Dataset-from-Indonesian-Mobile-Application-Review](https://github.com/Ricco48/Multilabel-Sentiment-and-Emotion-Dataset-from-Indonesian-Mobile-Application-Review), berisi teks CC BY-NC-ND 4.0.
     - Pemilik repo memeriksanya di peramban, dan saya memeriksanya lewat GitHub API. Keduanya pada 24 Desember 2026.
     - Menurut API, berkas itu berukuran 17.529 byte, cabang `main`, dan baris pertamanya "Attribution-NonCommercial-NoDerivatives 4.0 International".
     - Commit terakhir yang mengubahnya adalah `305d60b` ("Update LICENSE Into CC BY-NC-ND 4.0", 2023-07-24). Commit itu juga terlihat di tangkapan layar pemilik repo.
     - Pendeteksi lisensi GitHub tidak mengenali berkas itu dan mencatatnya sebagai "Other".
   - Rekaman Zenodo 8268213 menulis hak "Other (Open)" tanpa keterangan.
   - Artikel Data in Brief hanya menyatakan CC BY untuk artikelnya.
   - Lisensi CC BY-NC-ND 4.0 bagian 2(a)(1)(A) membolehkan Licensed Material digandakan dan dibagikan hanya untuk tujuan nonkomersial. Bagian 2(a)(1)(B) membolehkan "produce and reproduce, but not Share, Adapted Material for NonCommercial purposes only". Lisensi itu tidak menyebut model hasil pelatihan. Proyek ini tidak membagikan data maupun bobot model.
3. **Kamus IndoCollex** tercatat dengan dua lisensi: MIT di repo penulis dan CC BY-SA 4.0 di katalog SEACrowd (`data/README.md`). Kamus tidak dibagikan, tidak ada di Git, dan selalu disitasi.
4. **Set lintas domain**, yaitu PRDECT-ID dan Edelweiss, berlisensi CC BY 4.0 dan hanya dipakai untuk menilai model. Sumbernya wajib dicantumkan di laporan akhir.

Perlakuan proyek terhadap data Multilabel (dicatat juga di `data/README.md`):

- **Data mentah dan olahan tidak dibagikan dan tidak ada di Git.** `/data/mentah/`, `/data/olahan/`, dan `/ai-service/keluaran/` ada di `.gitignore`. `git ls-files` tidak menemukan berkas di ketiga folder itu, dan `git log --all --diff-filter=A` menunjukkan tidak ada berkas di sana yang pernah di-commit.
- **Folder Google Drive tanpa tautan berbagi.** Ini diatur dan dinyatakan pemilik repo. Saya tidak bisa memeriksanya.
- **Bobot model tidak dipublikasikan.** Bobot IndoBERT ada di Drive dan di `ai-service/keluaran/indobert/model/`. Model baseline ada di `ai-service/keluaran/`. Keduanya tidak masuk Git.

Hal ini penting karena repo GitHub proyek ini **publik** (`gh repo view`: `PUBLIC`). Yang ada di sana hanya kode dan dokumen.

Ini bukan nasihat hukum. Laporan ini hanya mencatat isi sumber dan keputusan pemilik repo.

## Keputusan backend

Keputusan backend mengikuti aturan yang ditulis sebelum ada hasil, yaitu "Aturan keputusan (ditulis sebelum ada hasil)" di laporan 022, ditambah aturan 3 di laporan 024:

- IndoBERT dipakai di backend hanya jika keempat syarat terpenuhi. Jika satu saja tidak terpenuhi, baseline tetap dipakai.
- Hasil uji dan lintas domain hanya dilaporkan dan tidak mengubah keputusan. `perbandingan_akhir.json` juga mencatatnya: "Hasil uji dan lintas domain hanya dilaporkan. Keputusan backend sudah ditetapkan dari validasi (keputusan_validasi.json)."

Syarat 1–3 terpenuhi, dan syarat 4 terpenuhi bersyarat. Jadi model sentimen backend adalah **IndoBERT benih 18** (`indobert-base-p1_lr2e-05_b32_s18`) dengan 2 thread (laporan 024, aturan 2), dalam batas syarat 4.

- Bobot di `ai-service/keluaran/indobert/model/` adalah bobot benih 18. SHA-256 keempat berkasnya cocok dengan `model_disimpan` benih 18 (laporan 024).
- Skor uji tidak ikut menentukan keputusan ini. Berapa pun skor ujinya, keputusan dari aturan itu tetap sama.

## Keterbatasan

1. **Uji IndoBERT dibuka sekali.**
   - Penanda IndoBERT mencatat satu pembukaan, dan `pembukaan_ke` bernilai 1. Pembukaan berikutnya akan ditolak, kecuali memakai `--ulang "<alasan>"`.
   - Data uji yang sama sudah dibuka dua kali untuk baseline, dengan model yang sama. Pembukaan pertama untuk evaluasi (laporan 020). Pembukaan kedua untuk menyimpan prediksi per baris (laporan 022).
   - Angka di laporan ini tidak boleh dipakai untuk memilih atau menyetel apa pun. Jika model diubah lalu dinilai lagi dengan `uji.csv`, hasilnya bukan lagi penilaian yang tidak bias, dan wajib dilaporkan dengan alasannya.
2. **Interval tidak mencakup variasi benih pelatihan.**
   - Bootstrap hanya mengambil ulang baris uji (1.000 ulangan, benih acak 17).
   - Variasi akibat benih pelatihan hanya terlihat dari tiga skor uji (0,8241–0,8250). Tiga angka terlalu sedikit untuk dibuat interval.
   - Di lintas domain, variasi antarbenih untuk cara ketat lebih besar, sampai 0,0260 di PRDECT-ID.
3. **Skor uji kedua model lebih tinggi daripada validasi**, yaitu +0,0090 untuk IndoBERT benih 18 dan +0,0143 untuk baseline. Ini berlawanan dengan dugaan awal:
   - Validasi dipakai untuk memilih konfigurasi, epoch, dan benih, jadi skornya cenderung optimistis (laporan 024, keterbatasan 2). Seharusnya skor uji lebih rendah.
   - Irisan uji mungkin sedikit lebih mudah daripada irisan validasi.
   - Skor validasi juga masih di dalam interval uji, jadi kenaikan ini bisa sekadar kebetulan pembagian baris.
   - Berkas yang ada tidak cukup untuk memastikan mana yang benar.

   Akibatnya, angka uji mutlak mungkin sedikit optimistis. Selisih berpasangan lebih sedikit terpengaruh, karena kedua model dinilai pada baris yang sama. Selisih itu hanya turun 0,0054.
4. **`perbandingan_akhir.json` menulis syarat CPU "belum diukur"**, karena berkas itu menyalin `keputusan_validasi.json` yang ditulis sebelum pengukuran. Status CPU yang berlaku ada di laporan 026, dengan berkas acuan SHA-256 `b0f3a568…`. Status lisensinya juga masih "belum dipastikan", padahal status yang berlaku ada di laporan ini.
5. **Prediksi uji dibuat di Colab, bukan di CPU.** Prediksi `prediksi_uji.csv` dibuat di GPU dengan presisi fp16 campuran. Backend akan berjalan di CPU dengan fp32, jadi prediksinya bisa sedikit berbeda (laporan 024, keterbatasan 5). Besar perbedaannya belum diukur.
6. **Data uji bukan unggahan pengguna sebenarnya.** Uji berasal dari sumber yang sama dengan data latih (Multilabel, dibagi sekali dengan benih 17). Ulasan dari aplikasi lain atau dari waktu lain bisa memberi skor berbeda. Set lintas domain hanya memberi gambaran untuk dua domain lain, yaitu ulasan produk dan rumah sakit.

## Berkas yang dibuat atau diubah

| Berkas | Perubahan |
|---|---|
| `docs/laporan/027-hasil-uji-indobert.md` | Baru: laporan ini |
| `data/README.md` | Bagian "Sumber data", baris Multilabel: fakta berkas `LICENSE` GitHub (CC BY-NC-ND 4.0) dan perlakuan proyek. Kalimat pembuka bagian itu juga menyebut pembacaan berkas `LICENSE` lewat GitHub API pada 24 Desember 2026 |
| `README.md` | Kalimat status IndoBERT. Di tabel folder, keterangan lama "baru uji asap yang dijalankan" diganti |
| `ai-service/README.md` | Kalimat status di paragraf pembuka dan daftar "Yang belum dikerjakan". Kata "nanti" untuk venv CPU dihapus, dan ditambah tautan ke laporan 027 |
| `ai-service/indobert/README.md` | Kalimat status, catatan bahwa `uji` sudah dijalankan sekali, dan keterangan di syarat 4 bahwa status "belum pasti" adalah keadaan saat aturan ditulis |

Berkas yang hanya dibaca: `perbandingan_akhir.json`, `keputusan_validasi.json`, kedua `uji_sudah_dibuka.json`, `evaluasi_indobert.py`, dan `metrik.py`. Saya juga membaca SHA-256 `kecepatan_cpu_thread2.json` dan `prediksi_uji.csv` benih 18. Salinan `LICENSE` dari GitHub API disimpan di folder sementara di luar repo. Tidak ada berkas `.py` yang diubah.

## Cara menjalankan

Tidak ada perintah baru yang perlu dijalankan. **Jangan menjalankan `evaluasi_indobert.py uji` lagi.** Perintah itu akan ditolak tanpa `--ulang "<alasan>"`, dan pembukaan kedua harus dilaporkan.

Membaca hasil:

```bash
python3 -m json.tool ai-service/keluaran/indobert/perbandingan_akhir.json | less
cat ai-service/keluaran/indobert/uji_sudah_dibuka.json
```

Memeriksa ulang berkas `LICENSE` Multilabel (perlu `gh` yang sudah masuk akun):

```bash
R=repos/Ricco48/Multilabel-Sentiment-and-Emotion-Dataset-from-Indonesian-Mobile-Application-Review
gh api -H "Accept: application/vnd.github.raw" "$R/contents/LICENSE?ref=main" | head -1
gh api "$R/commits?path=LICENSE" --jq '.[] | {sha: .sha[0:7], date: .commit.author.date, msg: .commit.message}'
```

## Hasil pengujian yang benar-benar dijalankan

- **Hitung ulang angka.** Saya menjalankan skrip Python satu kali pakai yang membaca kedua berkas JSON. Semua pemeriksaan di bagian "Kecocokan isi berkas" lolos: blok keputusan sama, selisih sama dengan beda macro-F1, dan setiap matriks berjumlah 2.081. Hal yang sama berlaku untuk selisih lintas domain.
- **`sha256sum`** keempat berkas JSON di `ai-service/keluaran/indobert/` dan `prediksi_uji.csv` benih 18. Hasilnya seperti yang ditulis di atas.
- **GitHub API.** Saya menjalankan `gh api` untuk berkas `LICENSE`, riwayat commit berkas itu, dan `gh repo view` untuk visibilitas repo proyek. Hasilnya ada di bagian "Dasar keputusan syarat 4".
- **Pemeriksaan Git.** `git ls-files data ai-service/keluaran` hanya menunjukkan README, pengaturan, dan skrip di `data/`. `git log --all --diff-filter=A` untuk `data/mentah`, `data/olahan`, dan `ai-service/keluaran` kosong.
- **Pengujian unit.** Keduanya dijalankan sebagai uid 1000:
  - `ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test`: **156 tes OK**;
  - `python3 -m unittest discover -s data/skrip`: **46 tes OK**.

## Kendala

- **Lisensi Multilabel belum dikonfirmasi penulis.** Syarat 4 hanya terpenuhi bersyarat. Belum jelas apa saja yang termasuk "rilis publik". Misalnya, belum jelas apakah backend yang bisa diakses umum termasuk rilis publik.
- **Status lama di `perbandingan_akhir.json`.** Status syarat 3 dan 4 di berkas itu sudah tidak berlaku (keterbatasan 4). Berkas itu tidak diubah.
- **Penanda `[BELUM DIJALANKAN LOKAL]`** di `ukur_kecepatan_cpu.py` masih belum diperbarui, karena kode `.py` tidak boleh diubah.

## Langkah berikutnya

1. **Klarifikasi lisensi ke penulis atau ke Zenodo** sebelum rilis publik atau komersial. Tanyakan juga apakah backend yang terbuka untuk umum boleh memakai model yang dilatih dari data ini.
2. **Backend (Iterasi 3).** Muat IndoBERT benih 18 dari `ai-service/keluaran/indobert/model/` dengan 2 thread. Bobot tetap di luar Git.
3. **Opsional, sebelum backend:** bandingkan prediksi CPU dengan prediksi Colab di data validasi (laporan 024, bagian 2e), untuk mengukur keterbatasan 5. Ini menambah kode dan perlu persetujuan.
4. **Perbaikan kelas netral** hanya boleh dinilai di data validasi, bukan di data uji.
5. **Cantumkan sumber** Multilabel, PRDECT-ID, Edelweiss, dan IndoCollex di laporan akhir.
