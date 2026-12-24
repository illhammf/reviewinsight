# 026 — Hasil pengukuran CPU acuan IndoBERT (2 thread)

Tanggal: 24 Desember 2026

## Ringkasan

Pemilik repo menjalankan pengukuran CPU acuan di laptop, dengan 2 thread sesuai aturan (b) laporan 024. Perintahnya dari laporan 025 bagian 3:

```bash
HF_HUB_OFFLINE=1 ai-service/.venv-indobert/bin/python ai-service/indobert/ukur_kecepatan_cpu.py --thread 2
mv ai-service/keluaran/indobert/kecepatan_cpu.json ai-service/keluaran/indobert/kecepatan_cpu_thread2.json
```

Hasilnya ada di `ai-service/keluaran/indobert/kecepatan_cpu_thread2.json`:

- 4.054 byte;
- SHA-256 `b0f3a5686378a3c3b5160497e57879a495a9c5e66f6c845644561b39b602bddb`;
- `dibuat` 2026-12-24T11:14:36+00:00.

**Syarat CPU (syarat 3) lolos untuk waktu dan RAM.**

- Waktu muat median ditambah waktu proses median batch tercepat adalah **364,68 detik**, dari ambang 600 detik.
- RAM puncak **1.216,23 MB**, dari ambang 3.072 MB.

Kedua hasil jauh di luar rentang ±15% dari ambang. Menurut aturan (b), pengukuran tidak perlu diulang.

Semua angka di bawah diambil dari `kecepatan_cpu_thread2.json`, kecuali yang sumbernya disebut lain. Pengukuran tidak dijalankan ulang, `evaluasi_indobert.py uji` tidak dijalankan, dan tidak ada kode `.py` yang diubah. Laporan ini tidak memuat teks dataset.

## Kecocokan isi berkas

Angka turunan di berkas dihitung ulang dari nilai per ulangan, dan semuanya cocok:

- median `detik_proses` setiap batch sama dengan `median_detik_proses`;
- `baris_per_detik` sama dengan 5.000 dibagi median;
- `median_detik_muat` sama dengan median ketiga waktu muat;
- `batch_tercepat` (32) adalah batch dengan median terkecil;
- `penilaian.detik_total` sama dengan median muat ditambah median proses batch 32.

Lingkungan dan masukan yang tercatat:

- thread: diminta 2, `torch_get_num_threads` 2, `torch_get_num_interop_threads` 4;
- CPU: AMD Ryzen 3 3250U with Radeon Graphics, `os_cpu_count` 4, `Linux-6.6.87.2-microsoft-standard-WSL2-x86_64-with-glibc2.39`;
- versi: Python 3.12.3, torch 2.14.1+cpu, transformers 5.24.1;
- masukan: 5.000 baris acak berstratifikasi dari `latih.csv` dengan benih 17;
  - label 1.829 negatif, 1.704 netral, 1.467 positif;
  - `sha256_sumber` `81c1ecc8…`, sama dengan `sha256_data` latih di `pilihan_fase1.json`.

Statistik panjang token di berkas sama dengan pemeriksaan terpisah di laporan 025: rata-rata 21,5032, p50 14, p90 48, p95 65, maks 172, terpotong 1,34%. Bagian `jalankan` yang di laporan 025 tercatat belum pernah berjalan dengan model kini sudah berjalan tanpa galat di tangan pemilik repo. Bagian itu adalah statistik panjang token, `torch_get_num_interop_threads`, dan cetakan di layar. Buktinya: semua kunci itu ada di berkas, dan cetakannya muncul di layar.

Pesan `mv: cannot stat 'ai-service/keluaran/indobert/kecepatan_cpu.json'` di terminal tidak menandakan masalah. `mv` pertama di blok perintah sudah mengganti nama berkas, jadi `mv` kedua tidak menemukan apa-apa. `kecepatan_cpu.json` memang tidak ada, dan waktu ubah `kecepatan_cpu_thread2.json` (18:14:36 +0700) sama dengan `dibuat`.

## Waktu proses per batch

Setiap ulangan memproses seluruh 5.000 baris. Satu ulangan terdiri atas tokenisasi dan inferensi.

| Batch | Ulangan 1 (detik) | Ulangan 2 | Ulangan 3 | Median proses | Baris/detik (dari median) | Baris/detik per ulangan | Rentang antarulangan |
|---|---|---|---|---|---|---|---|
| 16 | 451,7 | 407,1 | 373,9 | 407,08 | 12,28 | 11,07 / 12,28 / 13,37 | 77,9 detik (19,1% dari median) |
| **32** | 365,9 | 355,3 | 364,3 | **364,29** | **13,73** | 13,67 / 14,07 / 13,73 | 10,6 detik (2,9%) |
| 64 | 361,8 | 369,6 | 385,6 | 369,56 | 13,53 | 13,82 / 13,53 / 12,97 | 23,8 detik (6,4%) |

Tokenisasi hanya 0,18–0,45 detik per ulangan, jadi hampir seluruh waktu dipakai untuk inferensi. Batch 32 paling cepat dan paling stabil. Batch 16 paling lambat dan paling bervariasi, dengan ulangan pertama yang paling lambat.

## Waktu muat model

| Ulangan | Detik |
|---|---|
| 1 (dingin) | 5,184 |
| 2 | 0,389 |
| 3 | 0,387 |
| **Median (dipakai aturan)** | **0,389** |

Muat pertama sekitar 13 kali lebih lama daripada median. Penyebabnya tidak tercatat di berkas. Kemungkinan berkas model (± 498 MB) belum ada di cache sistem berkas, dan inisialisasi pustaka baru terjadi pada pemuatan pertama.

## RAM puncak

`ram_puncak_mb` = **1.216,23**. Angka ini adalah `ru_maxrss` seluruh proses dibagi 1024, jadi satuannya sebenarnya MiB, tetapi ditulis "MB". Ambang 3.072 memakai satuan yang sama.

Angka itu mencakup Python, pustaka, model yang dimuat tiga kali (dengan model lama dilepas lebih dulu), 5.000 teks, dan tokenisasi. Jadi angka ini cenderung batas atas.

## Penilaian terhadap ambang

| Ukuran | Hasil | Ambang | Sisa sampai ambang | Rentang ±15% (aturan b) | Dalam rentang? | Lolos |
|---|---|---|---|---|---|---|
| Waktu muat (median) + proses (median batch 32) | 0,39 + 364,29 = **364,68 detik** | 600 detik | 235,32 detik (39,2%) | 510–690 detik | Tidak | **Ya** |
| RAM puncak | **1.216,23 MB** | 3.072 MB | 1.855,77 MB (60,4%) | 2.611,2–3.532,8 MB | Tidak | **Ya** |

`penilaian` di berkas: `lolos_waktu: true`, `lolos_ram: true`, `lolos: true`.

**Kepekaan hasil.** Kombinasi yang tidak dipakai aturan pun masih di bawah 510 detik, batas bawah rentang ±15%:

- muat dingin ditambah median batch 32: 5,18 + 364,29 = 369,48 detik;
- muat dingin ditambah ulangan terlambat batch 32: 5,18 + 365,88 = 371,06 detik;
- muat dingin ditambah ulangan terlambat dari kesembilan proses (batch 16, ulangan 1): 5,18 + 451,74 = 456,92 detik.

## Kode yang membaca `kecepatan_cpu.json` (butir 1)

Perintah dan hasil grep:

```
$ grep -rn --include='*.py' --exclude-dir=.venv --exclude-dir=.venv-indobert 'kecepatan_cpu\.json' .
ai-service/indobert/ukur_kecepatan_cpu.py:34:# kecepatan_cpu.json ditimpa setiap kali dijalankan; ganti namanya sebelum
ai-service/indobert/ukur_kecepatan_cpu.py:159:    """[BELUM DIJALANKAN LOKAL] Mengukur waktu muat, ...; menulis kecepatan_cpu.json."""
ai-service/indobert/ukur_kecepatan_cpu.py:233:    alat.tulis_json(keluaran / "kecepatan_cpu.json", hasil)
```

Ketiganya ada di skrip pengukuran: satu komentar, satu docstring, dan satu tempat menulis. **Tidak ada kode yang membaca `kecepatan_cpu.json`.** Di luar berkas `.py` (selain `docs/laporan/`), nama itu hanya muncul di dokumentasi, yaitu `ai-service/indobert/README.md`.

**Dampak pada `putuskan`.** Tidak ada. `putuskan` hanya membaca `pilihan_fase1.json`, `validasi.csv`, prediksi baseline, dan `metadata.json` fase 2. Fungsi ini sudah dijalankan dan tidak bisa dijalankan lagi, karena `keputusan_validasi.json` dikunci (`FileExistsError`).

**Dampak pada `uji`.** Perhitungannya tidak terpengaruh, karena `uji` tidak membaca hasil CPU. Ada satu dampak tidak langsung: `perbandingan_akhir.json` menyalin `syarat` dari `keputusan_validasi.json` (`evaluasi_indobert.py:428`):

```python
428        "keputusan_validasi": {k: keputusan[k] for k in ("benih_median", "selisih_validasi", "syarat", "kesimpulan")},
```

Akibatnya, `perbandingan_akhir.json` akan tetap menulis `syarat.cpu.status: "belum diukur"`, yaitu keadaan saat `putuskan` dijalankan, walaupun CPU sekarang sudah diukur dan lolos.

**Usulan tanpa mengubah kode** (belum dijalankan):

1. **Jangan** menyalin hasil ke `kecepatan_cpu.json`. Tidak ada kode yang membacanya. Pengukuran 4 thread berikutnya juga menulis ke nama itu, jadi salinan acuan akan tertimpa diam-diam.
2. Kunci berkas acuan supaya tidak sengaja terubah:

   ```
   chmod a-w ai-service/keluaran/indobert/kecepatan_cpu_thread2.json
   ```

   Berkas itu ditandai dengan SHA-256 di atas.
3. Saat melaporkan hasil `uji`, sebutkan bahwa status syarat 3 diambil dari laporan ini dan dari `kecepatan_cpu_thread2.json`. Status `syarat.cpu` di `perbandingan_akhir.json` adalah keadaan saat `putuskan`. Mengubah atau menimpa `keputusan_validasi.json` tidak diusulkan, karena berkas itu sengaja dikunci sebelum hasil terlihat.

## Keterbatasan

1. **WSL2 pada laptop pengembangan.** Laptopnya AMD Ryzen 3 3250U dengan 2 core dan 4 thread. RAM yang terlihat oleh WSL 6,7 GiB, menurut `free -h` di terminal pemilik repo sebelum pengukuran (bukan dari berkas). Ini bukan server produksi, jadi angka di sini hanya perkiraan untuk server backend.
2. **Aplikasi lain tetap terbuka.** Menurut pemilik repo, VS Code dan Chrome tetap terbuka selama pengukuran. Keduanya ikut memakai CPU, jadi hasilnya cenderung lebih lambat daripada di mesin yang kosong. Perbedaan antarulangan, misalnya 77,9 detik di batch 16, mungkin sebagian karena hal ini. Penyebab pastinya tidak bisa dipastikan dari berkas.
3. **Muat pertama dingin.** Muat pertama makan 5,18 detik, sedangkan aturan memakai median 0,39 detik. Dengan muat dingin pun hasilnya tetap lolos: 369,48 detik.
4. **Hanya thread intra-op yang dikunci.** `torch.set_num_threads(2)` hanya mengatur thread di dalam operasi. Thread antar-operasi tetap bawaan, yaitu `torch_get_num_interop_threads` 4. Backend perlu memakai pengaturan yang sama supaya hasilnya sebanding.
5. **Sampel sedikit lebih pendek.** Rata-rata sampel masukan 21,50 token. Rata-rata seluruh data latih 22,08 token (laporan 025, dihitung dengan tokenizer yang sama), atau sekitar 2,7% lebih panjang. p90 dan p95 sampel juga lebih pendek: 48 dan 65, dibanding 51 dan 68 di `langkah0_indobert-base-p1.json`. Pengaruhnya pada waktu belum diukur, tetapi kecil dibanding sisa 39,2% sampai ambang.
6. **Teks dari data latih, bukan unggahan nyata.** Masukan diambil dari data latih Multilabel yang sudah dibersihkan. Unggahan pengguna, yang menurut PRD 7.2 paling banyak 5.000 baris atau 5 MB, bisa berbeda panjang dan isinya.
7. **Yang belum diukur:** pengelompokan topik (K-Means), beban bersamaan (beberapa analisis sekaligus), dan overhead API (unggah, membaca berkas, menulis ke database). Pengukuran ini memakai 2 thread untuk satu proses. Disarankan backend memakai **antrean satu job**, yaitu satu analisis berjalan pada satu waktu dan analisis lain menunggu. Dengan begitu, dua analisis tidak berebut dua core yang sama. Itu sejalan dengan PRD 10: "Analisis berjalan di latar belakang".
8. **Pengukuran 4 thread belum dijalankan.** Pengukuran dengan thread bawaan hanya untuk informasi dan belum dijalankan. Perintahnya ada di laporan 025 bagian 3.
9. **Waktu dinding jauh lebih lama daripada yang dinilai.** Seluruh skrip berjalan sekitar 63 menit (1 jam 3 menit 25 detik menurut terminal pemilik repo, bukan dari berkas). Skrip menjalankan 9 proses penuh (3 ukuran batch × 3 ulangan) ditambah 3 kali muat model. Yang dinilai hanya satu proses (median batch 32) ditambah median muat.
   - Dari berkas, kesembilan proses berjumlah 3.435,1 detik (57,25 menit), dan ketiga muat 5,96 detik.
   - Sisanya, sekitar 6 menit, tidak tercatat di berkas. Kemungkinan isinya impor, tiga pemanasan, dan tokenisasi untuk statistik panjang, tetapi tidak bisa dirinci.

## Berkas yang dibuat atau diubah

| Berkas | Perubahan |
|---|---|
| `docs/laporan/026-hasil-pengukuran-cpu.md` | Baru (laporan ini) |
| `docs/laporan/025-venv-cpu-dan-masukan-pengukuran.md` | "Kendala" dan "Langkah berikutnya" butir 1: thread backend sudah ditetapkan 2 |
| `README.md` | Baris AI: IndoBERT: syarat CPU sudah diukur dan lolos, lisensi belum dipastikan, data uji belum dibuka |
| `ai-service/README.md` | Kalimat status di paragraf pembuka dan butir "Yang belum dikerjakan" |
| `ai-service/indobert/README.md` | Blok Status dan kolom status `ukur_kecepatan_cpu.py` di tabel berkas |

Laporan 024 juga masih berisi perubahan yang belum di-commit dari prompt sebelumnya: aturan (b) menetapkan 2 thread.

Tidak diubah: semua berkas `.py`, `keputusan_validasi.json`, dan `kecepatan_cpu_thread2.json`. Semua berkas yang diubah milik uid 1000.

## Cara menjalankan

Pengukuran tidak perlu diulang untuk syarat 3. Untuk pengukuran informasi dengan thread bawaan (4), dari folder root project:

```bash
HF_HUB_OFFLINE=1 ai-service/.venv-indobert/bin/python ai-service/indobert/ukur_kecepatan_cpu.py
mv ai-service/keluaran/indobert/kecepatan_cpu.json ai-service/keluaran/indobert/kecepatan_cpu_thread_bawaan.json
```

## Hasil pengujian yang benar-benar dijalankan

| Perintah | Hasil |
|---|---|
| Hitung ulang median, baris/detik, batch tercepat, dan penilaian dari nilai per ulangan di `kecepatan_cpu_thread2.json` | Semua cocok |
| `sha256sum ai-service/keluaran/indobert/kecepatan_cpu_thread2.json` | `b0f3a568…bddb` |
| `grep -rn --include='*.py' ... 'kecepatan_cpu\.json' .` | 3 baris, semuanya di `ukur_kecepatan_cpu.py` (komentar, docstring, menulis). Tidak ada yang membaca |
| `ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test`, sebagai uid 1000 | `Ran 156 tests` … `OK` |
| `python3 -m unittest discover -s data/skrip`, sebagai uid 1000 | `Ran 46 tests` … `OK` |

Pengukuran CPU dijalankan oleh pemilik repo, bukan oleh Claude. Yang tidak dijalankan: pengukuran ulang, pengukuran 4 thread, dan `evaluasi_indobert.py uji`.

## Kendala

- `perbandingan_akhir.json` nanti akan menulis status CPU "belum diukur" yang disalin dari `keputusan_validasi.json`. Lihat usulan di bagian butir 1.
- Penanda `[BELUM DIJALANKAN LOKAL]` di `ukur_kecepatan_cpu.py`, termasuk komentar pembuka dan docstring `jalankan`, belum diperbarui walaupun skripnya sudah dijalankan. Kode `.py` tidak boleh diubah di prompt ini.

## Langkah berikutnya

1. Opsional: kunci berkas acuan dengan `chmod a-w`, dan jalankan pengukuran 4 thread sebagai informasi.
2. Pastikan lisensi data Multilabel dan kamus IndoCollex (syarat 4). Hanya syarat ini yang masih terbuka sebelum IndoBERT boleh dipakai di backend.
3. Setelah itu, dan hanya sekali, jalankan `evaluasi_indobert.py uji`. Laporkan benih 18 sebagai angka utama (laporan 024, aturan sebelum data uji dibuka).
4. Jika diizinkan mengubah kode, perbarui penanda `[BELUM DIJALANKAN LOKAL]` di `ukur_kecepatan_cpu.py`.
