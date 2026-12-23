# 022 — Persiapan IndoBERT: bagian tanpa Colab (Tahap AI-3)

Tahap ini mengerjakan semua yang tidak membutuhkan Google Colab: struktur berkas, skrip, pengujian, README, dan penyimpanan prediksi baseline per baris. Setelah itu pekerjaan **berhenti**. Pelatihan IndoBERT belum dijalankan, jadi belum ada angka IndoBERT di laporan ini. Langkah yang harus Anda lakukan di Colab ada di bagian "Langkah Anda di Colab".

Yang **tidak** dilakukan sesuai keputusan Anda: `torch` dan `transformers` tidak dipasang di laptop, tidak ada model yang dilatih, dan tidak ada commit atau push.

## Keputusan pengguna dan cara menjalankannya

| No | Keputusan (laporan 022) | Cara dijalankan |
|---|---|---|
| 1 | Bertahap: indobert-base-p1 dulu, ukur waktu per run, simpan ke Drive segera | `alat_indobert.URUTAN_MODEL` menaruh indobert-base-p1 paling depan, dan perintah Colab bisa dibatasi dengan `--model indobert-base-p1`. Setiap epoch langsung menulis `validasi_epoch_<n>.csv` dan `metadata.json` ke folder Drive. Log mencetak `selesai dalam ... menit` untuk setiap run. Run yang sudah punya `selesai.json` dilewati |
| 2 | Fase 1 hanya validasi; uji dan lintas domain hanya untuk konfigurasi terpilih; tiga benih | `fase1` tidak menerima data uji sama sekali, karena paket fase 1 hanya berisi latih dan validasi. Paket fase 2 baru bisa dibuat setelah `pilihan_fase1.json` ada, dan berisi teks uji serta lintas domain **tanpa label**. `fase2` melatih konfigurasi terpilih dengan benih 17, 18, dan 19 |
| 3 | Aturan keputusan +0,02, batas bawah > 0, CPU, lisensi | `evaluasi_indobert.lolos_aturan_validasi()` dan `keputusan_validasi.json`. Catatan "Angka 0,02 adalah pilihan pengguna, bukan standar" ditulis di kode, berkas keputusan, dan README |
| 4 | Tidak memasang torch; `.gitignore`; skrip `.py`; log tanpa teks; uji lokal tanpa torch | `.gitignore` ditambah `/ai-service/.venv-indobert/`. Skrip Colab berupa `.py`, dan fungsi yang memakai torch ditandai `[BELUM DIJALANKAN LOKAL]`. Log hanya menerima angka, nama run, dan nama berkas |
| 5 | Drive pribadi tanpa tautan berbagi; catat lisensi | Manifest paket dan README memuat catatannya. Lihat bagian "Data di Google Drive" |
| 6 | Ambang CPU 10 menit dan 3 GB; cek PRD 10; median dari ≥ 3 ulangan; jumlah thread; hanya jika lolos validasi | PRD bagian 10 hanya menulis "Kinerja: Analisis berjalan di latar belakang", tanpa angka, jadi dipakai 10 menit dan 3 GB. `ukur_kecepatan_cpu.py` menolak berjalan jika belum lolos aturan validasi atau jika pengulangannya kurang dari 3 |
| 7 | Prediksi per baris baseline | Dari pemeriksaan, belum tersimpan, karena laporan 020 hanya menyimpan ringkasan metrik. Satu pembukaan ulang yang tercatat sudah dijalankan. Lihat bagian berikut |
| 8 | Kerjakan dulu yang tanpa Colab, lalu berhenti | Laporan ini |

## Prediksi per baris baseline (butir 7)

Isi `ai-service/keluaran/` diperiksa lebih dulu. Hanya ada `metrik_uji.json` dan `lintas_domain.json`, yang berisi ringkasan dan matriks, tanpa prediksi per baris. Karena itu `simpan_prediksi_baseline.py` dijalankan **satu kali**.

- **Model dibekukan:** SHA-256 `model_baseline.joblib` diperiksa dulu, dan hasilnya sama dengan model saat uji pertama dibuka (`14d55ddd…792c9`). Model tidak dilatih ulang dan parameternya tidak diubah. Skrip juga memeriksa SHA-256 `latih.csv` dan kamus.
- **Pembukaan tercatat:** `ai-service/keluaran/uji_sudah_dibuka.json` kini berisi dua catatan.
  - 2026-12-23T11:36:20+00:00: "pembukaan pertama".
  - 2026-12-23T12:44:01+00:00: "menyimpan prediksi per sampel model baseline yang dibekukan (tanpa mengubah parameter) untuk perbandingan berpasangan dengan IndoBERT, laporan 021 dan 022".
  - Skrip menolak dijalankan lagi dengan alasan yang sama, walaupun folder hasilnya dihapus.
- **Bukti model sama:** label uji dibaca hanya untuk memverifikasi. Kedelapan verifikasi **cocok**:
  - di setiap set, tebakan dari peluang yang disimpan sama dengan `predict()` model;
  - matriks validasi sama dengan `pencarian_validasi.json`;
  - matriks uji sama dengan `metrik_uji.json`, yaitu [[659, 84, 18], [122, 511, 76], [42, 106, 463]];
  - matriks ketat PRDECT-ID dan Edelweiss sama dengan `lintas_domain.json`.
  - Artinya, macro-F1 uji baseline tetap **0,7832** dan tidak dihitung ulang dengan cara lain.
- **Keluaran** di `ai-service/keluaran/prediksi_baseline/` (diabaikan Git): prediksi validasi (2.081 baris), uji (2.081), PRDECT-ID (5.222), dan Edelweiss (1.327), ditambah `ringkasan.json`. Waktunya 8,1 detik dan RAM puncak 159 MB (`/usr/bin/time`). Lognya ada di `ai-service/keluaran/log_prediksi_baseline.txt`.
- **Izin folder:** folder hasil semula dibuat oleh `tempfile.mkdtemp` dengan izin 700. Saya ubah menjadi 755 dengan `chmod`, dan kodenya diberi baris `os.chmod` yang sama. Baris itu ditambahkan **setelah** skrip dijalankan; selain itu kodenya sama.

Dengan ini, baseline di validasi bernilai macro-F1 **0,7689**. Agar lolos aturan, IndoBERT benih median perlu sedikitnya sekitar **0,789** di validasi, dan batas bawah intervalnya harus di atas nol.

## Aturan keputusan (ditulis sebelum ada hasil)

IndoBERT dipakai di backend hanya jika keempat syarat ini terpenuhi:

1. Selisih macro-F1 validasi (IndoBERT benih median dikurangi baseline) **≥ +0,02**. Angka 0,02 adalah pilihan pengguna, bukan standar.
2. Batas bawah interval 95% bootstrap berpasangan (1.000 ulangan, benih 17) **> 0**.
3. Lolos ambang CPU: waktu muat model ditambah waktu proses 5.000 baris **≤ 600 detik**, dan RAM puncak **≤ 3.072 MB**.
4. Lisensi aman.

Jika satu saja tidak terpenuhi, baseline tetap dipakai. Hasil uji dan lintas domain hanya dilaporkan, dengan interval bootstrap untuk kedua model dan selisih berpasangan, dan tidak mengubah keputusan.

Cara menerapkan aturan Anda yang saya pilih sendiri (mohon dikoreksi sebelum ada hasil):

| Hal | Pilihan saya | Alasan |
|---|---|---|
| Benih yang dipakai untuk keputusan dan backend | Benih dengan macro-F1 validasi **median** dari tiga benih. Selisih per benih tetap dilaporkan | Tidak memilih benih yang kebetulan paling beruntung |
| Waktu CPU | Waktu muat dijumlahkan dengan waktu proses median batch tercepat, walaupun keduanya dilaporkan terpisah | Lebih ketat |
| Urutan langkah setelah fase 2 | `putuskan` (validasi), lalu CPU jika lolos, lalu `uji` | Uji dibuka setelah keputusan dikunci |
| Skor seri di fase 1 | Selisih < 0,001 dianggap seri (sama dengan baseline). Seri diputus dengan bobot model terkecil, lalu laju belajar terkecil. Epoch yang seri memakai epoch lebih awal | Kartu IndoLEM tidak menyebut jumlah parameter, jadi ukuran berkas bobot yang dipakai |
| Bobot model | Fase 1 tidak menyimpan bobot. Fase 2 menyimpan bobot ketiga benih (safetensors) di Drive | Menghemat Drive. Base sekitar 0,5 GB per benih |
| Benih 17 di fase 2 | Dilatih ulang, bukan memakai run fase 1 | Bobot fase 1 tidak disimpan. Skornya bisa sedikit berbeda dari fase 1 karena GPU tidak sepenuhnya deterministik |
| Masukan model | Teks asli diubah ke huruf kecil, tanpa pembersihan lengan A/B dan tanpa kamus | Ketiga model *uncased* dan punya tokenizer sendiri |
| Memori GPU kurang | Jalankan ulang dengan `--batch 16` secara manual, lalu catat | Tidak ada penurunan otomatis, supaya pengaturan setiap run jelas |
| Daftar package IndoBERT | Belum ada `requirements-indobert*.txt`. Skrip Colab menulis `pip_freeze_colab.txt` otomatis. Daftar package CPU baru dibuat dari `pip freeze` setelah pemasangan disetujui | Tidak ada yang dipasang, jadi tidak ada versi yang bisa dicatat dengan jujur |

## Data di Google Drive

Yang akan diunggah ke Drive:

- `paket_fase1.zip`: `latih.csv` dan `validasi.csv` Multilabel, beserta kode;
- `paket_fase2.zip`: teks uji, PRDECT-ID, dan Edelweiss tanpa label.

**Lisensi data Multilabel belum pasti** (laporan 017 dan 020). Menurut artikelnya, data itu untuk riset nirlaba. Lisensi kamus IndoCollex, yang menentukan pembagian data, juga belum pasti.

Simpan hanya di folder *My Drive* pribadi, tanpa tautan berbagi, dan sebaiknya hapus (termasuk dari *Trash*) setelah eksperimen selesai. Walaupun tidak dibagikan, data tetap berpindah ke layanan pihak ketiga. Di Colab, data diekstrak ke `/content/`, yaitu disk sementara yang hilang saat sesi berakhir.

## File yang dibuat atau diubah

| File | Perubahan |
|---|---|
| `ai-service/indobert/alat_indobert.py` | Baru. Pengaturan dan fungsi bersama tanpa torch |
| `ai-service/indobert/buat_paket_colab.py` | Baru. Paket fase 1 dan 2 beserta manifest SHA-256 |
| `ai-service/indobert/latih_indobert_colab.py` | Baru. Perintah `fase1`, `fase2`, dan `kemas` untuk Colab |
| `ai-service/indobert/evaluasi_indobert.py` | Baru. Perintah `pilih`, `putuskan`, dan `uji` di laptop |
| `ai-service/indobert/simpan_prediksi_baseline.py` | Baru. Prediksi per baris baseline yang dibekukan |
| `ai-service/indobert/ukur_kecepatan_cpu.py` | Baru. Pengukuran CPU, belum dijalankan |
| `ai-service/indobert/README.md` | Baru. Konsep, isi folder, dan langkah lengkap |
| `ai-service/test/test_alat_indobert.py`, `test_buat_paket_colab.py`, `test_latih_indobert_colab.py`, `test_evaluasi_indobert.py`, `test_simpan_prediksi_baseline.py`, `test_ukur_kecepatan_cpu.py` | Baru. 73 tes |
| `ai-service/README.md`, `ai-service/test/README.md`, `README.md` | Diperbarui untuk folder `indobert/` dan status IndoBERT |
| `.gitignore` | Ditambah `/ai-service/.venv-indobert/` |
| `docs/laporan/022-persiapan-indobert.md` | Baru (laporan ini) |

Berkas yang dibuat di folder yang diabaikan Git:

- `ai-service/keluaran/prediksi_baseline/` dan `ai-service/keluaran/log_prediksi_baseline.txt`;
- `ai-service/keluaran/indobert/paket_fase1.zip` (716.302 byte, SHA-256 `71ba8b0dacd8ef688a571fcb758a80b88521da00fa7caf08529c592bdb0edbf9`).

Manifest paket itu mencatat `latih.csv` 16.652 baris dan `validasi.csv` 2.081 baris. SHA-256 keduanya sama dengan yang dicatat saat baseline dilatih (`81c1ecc8…` dan `aa15143c…`). Saya juga sudah memeriksa bahwa kode di paket sama dengan kode sekarang.

## Langkah Anda di Colab

Perintah lengkap ada di [`ai-service/indobert/README.md`](../../ai-service/indobert/README.md) bagian "Langkah lengkap". Ringkasnya:

1. **Unggah paket.** Buka drive.google.com, buat folder `reviewinsight` di *My Drive* tanpa membagikannya, lalu unggah `ai-service/keluaran/indobert/paket_fase1.zip`. Folder itu bisa dibuka dari WSL dengan `explorer.exe ai-service/keluaran/indobert`.
2. **Siapkan sesi Colab.** Buat notebook baru dan pilih *Runtime > Change runtime type > GPU*. Lalu jalankan `drive.mount('/content/drive')`, periksa GPU dan versi pustaka, dan ekstrak paket ke `/content/paket`.
3. **Uji asap dulu.** Jalankan `fase1 --model indobert-base-p1 --uji-asap` (64 baris, 1 epoch). Ini pertama kalinya bagian torch berjalan dengan pustaka asli. Jika ada galat, kirimkan pesan galatnya kepada saya.
4. **Latih indobert-base-p1.** Jalankan `fase1 --model indobert-base-p1`, lalu catat waktu setiap run dari log (`selesai dalam ... menit`) dan nama GPU-nya. Setelah itu putuskan apakah model lain dilanjutkan dengan `--model indobert-lite-base-p1 indolem-base-uncased`.
5. **Bawa hasil fase 1 ke laptop.** Jalankan `kemas --fase 1`, unduh `hasil_fase1.zip` dari Drive, dan ekstrak ke `ai-service/keluaran/indobert/hasil/`.
6. **Pilih konfigurasi di laptop.** Jalankan `evaluasi_indobert.py pilih`, lalu `buat_paket_colab.py fase2`. Unggah `paket_fase2.zip` ke folder Drive yang sama.
7. **Jalankan fase 2 di Colab.** Ekstrak kedua paket, jalankan `fase2 --uji-asap`, lalu `fase2`, lalu `kemas --fase 2`. Unduh `hasil_fase2.zip` dan ekstrak ke folder hasil yang sama.
8. **Putuskan di laptop.** Jalankan `evaluasi_indobert.py putuskan`. Jika lolos, saya akan meminta persetujuan untuk memasang venv CPU dan mengukur kecepatan. Setelah itu, atau jika tidak lolos, jalankan `evaluasi_indobert.py uji` (data uji IndoBERT dibuka sekali).

Bawa kembali ke saya:

- isi `log.txt` atau pesan galat (keduanya tidak memuat teks ulasan);
- `hasil_fase1.zip` yang sudah diekstrak di laptop;
- keputusan Anda apakah model lain dilanjutkan.

## Cara menjalankan bagian lokal

Dari folder root project:

```bash
ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test
python3 -m unittest discover -s data/skrip
ai-service/.venv/bin/python ai-service/indobert/buat_paket_colab.py fase1
```

`simpan_prediksi_baseline.py` sudah dijalankan dan akan menolak jika dijalankan lagi. Itu memang disengaja.

## Hasil pengujian yang benar-benar dijalankan

- **`ai-service/test`:** 104 tes lulus dengan `-W error` (31 tes lama dan 73 tes baru), dalam 3,7 detik.
- **`data/skrip`:** 46 tes lulus.
- **Kompilasi:** keenam skrip di `ai-service/indobert/` lolos `py_compile`. `torch` dan `transformers` tidak ada di `ai-service/.venv`.
- **Komentar:** semua berkas baru punya komentar pembuka. Pemindaian AST menemukan empat fungsi pembantu tes tanpa docstring, dan keempatnya sudah diberi docstring.
- **Uji alur dengan torch TIRUAN**, di scratchpad dan bukan di repo:
  - Saya membuat `torch` dan `transformers` palsu berbasis numpy. Tidak ada pelatihan sungguhan, dan logit-nya acak. Data yang dipakai data karangan pengujian, bukan dataset.
  - Dengan itu, alur dijalankan dari awal sampai akhir: `buat_paket_colab fase1`, `fase1 --uji-asap` (langkah 0 dan 3 run), menjalankan ulang (run yang selesai dilewati), `kemas`, `evaluasi_indobert pilih`, `buat_paket_colab fase2`, `fase2 --uji-asap` (3 benih dan model disimpan), `kemas` (bobot tidak ikut), `putuskan`, `uji`, dan `uji` kedua yang ditolak.
  - `ukur_kecepatan_cpu.jalankan` juga dijalankan pada 60 baris dengan 4 thread.
  - Satu galat yang muncul berasal dari tiruan saya, bukan dari skrip, dan sudah dibetulkan di tiruannya.
  - Uji ini **hanya** membuktikan bahwa nama berkas, kunci JSON, dan urutan pemanggilan saling cocok. Uji ini **tidak** membuktikan bahwa pemanggilan torch dan transformers asli benar.
- **Data asli:** `simpan_prediksi_baseline.py` dijalankan sekali, dengan delapan verifikasi cocok. `paket_fase1.zip` dibuat.

Yang **belum dijalankan sama sekali**:

- semua pemanggilan torch dan transformers asli (pelatihan, tokenisasi, prediksi, penyimpanan model);
- semua perintah Colab;
- `ukur_kecepatan_cpu.py` dengan model asli;
- `evaluasi_indobert.py` pada hasil asli.

Tentang urutan TDD: tes untuk `alat_indobert`, `simpan_prediksi_baseline`, `buat_paket_colab`, dan `evaluasi_indobert` ditulis lebih dulu dan terlihat gagal karena modulnya belum ada. Tes `latih_indobert_colab` ditulis **setelah** kodenya. Tes `ukur_kecepatan_cpu` ditulis bersamaan dengan kodenya dan tidak dijalankan dalam keadaan gagal lebih dulu.

## Kendala

- Bagian torch hanya bisa diperiksa di Colab, jadi kemungkinan ada galat pada percobaan pertama. Uji asap dibuat supaya galat seperti itu ketahuan dalam satu atau dua menit, bukan setelah satu jam pelatihan.
- Versi `transformers` di Colab tidak bisa saya ketahui sekarang. Skrip memakai `BertTokenizerFast`, dan jika kelas itu tidak ada, memakai `BertTokenizer`. Kartu model IndoLEM menyebut "tested with transformers==3.5.1", jadi kecocokannya baru terlihat di Colab.
- Bobot ketiga model berformat pickle (`pytorch_model.bin`). Versi `transformers` baru mungkin meminta `torch` versi tertentu untuk membukanya, dan itu juga baru terlihat di uji asap.
- GPU Colab gratis tidak dijamin tersedia, dan sesinya bisa terputus. Run yang terputus di tengah diulang dari awal.
- Lama satu run belum diketahui. Itu sebabnya indobert-base-p1 dijalankan lebih dulu.

## Langkah berikutnya

1. Anda menjalankan langkah 1–4 di Colab dan mengirimkan log uji asap serta waktu per run indobert-base-p1.
2. Laporan 023 berisi hasil fase 1 dan konfigurasi terpilih. Setelah fase 2 selesai, keputusan validasi, perbandingan uji, dan lintas domain ditulis menyusul.
3. Jika IndoBERT lolos aturan validasi, saya akan meminta persetujuan untuk memasang `torch` (CPU) dan `transformers` di `ai-service/.venv-indobert/` dan mengukur kecepatan CPU.
