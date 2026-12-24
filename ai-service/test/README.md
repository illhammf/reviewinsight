# Pengujian Layanan AI

Folder ini berisi pengujian otomatis untuk modul di `ai-service/`. Pengujiannya memakai `unittest` bawaan Python dan **data karangan kecil**, bukan dataset asli. Karena itu, pengujian cepat (beberapa detik) dan tidak membutuhkan `data/mentah/`.

## Isi folder

| Berkas | Yang diuji |
|---|---|
| `test_prapemrosesan.py` | Pembersihan teks, pemuatan kamus beserta alasan baris yang dilewati, dan normalisasi kata |
| `test_metrik.py` | Akurasi, precision, recall, macro-F1, dan confusion matrix (angka harapan dihitung tangan); bootstrap yang bisa diulang; aturan netral untuk set lintas domain |
| `test_latih_baseline.py` | Aturan memilih kombinasi saat skor seri; aturan memilih lengan dari bootstrap; pelatihan yang **tidak membutuhkan `uji.csv`**; penolakan kamus yang berubah |
| `test_evaluasi_baseline.py` | Data uji hanya bisa dibuka sekali, pembukaan ulang wajib memakai alasan, dan hasil uji serta lintas domain ditulis lengkap |
| `test_alat_indobert.py` | Aturan panjang token maksimum, urutan batch yang bisa diulang, jadwal laju belajar, format berkas prediksi, manifest SHA-256, ambang CPU, dan pengaturan sesuai laporan 022. Sejak laporan 023 juga: subset acak berstratifikasi uji asap (misalnya sebaran latih asli menjadi 23/22/19), peta label konfigurasi model (termasuk tiruan perilaku `num_labels` transformers 5), pemeriksaan folder bobot (ukuran, SHA-256, tanpa safetensors), sidik teks langkah 0, dan baris per detik |
| `test_buat_paket_colab.py` | Paket fase 1 tanpa data uji; paket fase 2 hanya setelah konfigurasi dipilih, berisi teks tanpa label; manifest cocok |
| `test_latih_indobert_colab.py` | Bagian skrip Colab yang **tidak** butuh torch: bisa diimpor tanpa torch, urutan run (indobert-base-p1 lebih dulu), pembacaan paket dan penolakan data atau kode yang berubah, subset uji asap yang bukan baris awal, jumlah baris latih penuh sesuai manifest, langkah 0 yang dihitung ulang jika teksnya berbeda, isi baris log (termasuk baris per detik), pemeriksaan bobot unduhan dan model tersimpan, run lama dari kode lain yang menghentikan proses, tidak adanya `--tanpa-model`, dan pengemasan hasil tanpa bobot model |
| `test_evaluasi_indobert.py` | Pemilihan konfigurasi dari validasi dan aturan seri, serta penolakan run yang panjang tokennya tidak dihitung dari seluruh data latih; benih median; aturan keputusan (selisih minimal 0,02 dan batas bawah di atas nol) dari validasi tiga run fase 2, bukan skor fase 1; penolakan run fase 2 tanpa bobot tersimpan; data uji hanya setelah keputusan dan hanya sekali, juga jika IndoBERT tidak lolos. Hasil Colab di sini dipalsukan |
| `test_simpan_prediksi_baseline.py` | Prediksi baseline disimpan sekali, pembukaan ulang tercatat dengan alasannya, model yang berubah ditolak, dan matriks hasilnya sama dengan evaluasi sebelumnya |
| `test_ukur_kecepatan_cpu.py` | Syarat sebelum pengukuran CPU: harus lolos aturan validasi, minimal 3 pengulangan, folder model ada, dan `config.json` model memakai tiga label bernama. Masukan dipilih acak berstratifikasi dengan benih `alat.BENIH` (bukan baris awal), statistik panjang token memakai aturan langkah 0, dan ringkasan masukan tidak memuat teks. Pengukurannya sendiri butuh torch dan tidak diuji |
| `data_karangan.py` | Bukan pengujian, tetapi pembantu: membuat folder data karangan berbentuk sama dengan `data/olahan/siap/` |

## Menjalankan

Dari folder root project:

```bash
ai-service/.venv/bin/python -m unittest discover -s ai-service/test
```

Untuk menjadikan peringatan, misalnya parameter scikit-learn yang usang, sebagai kegagalan:

```bash
ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test
```

Setiap berkas pengujian menambahkan folder `ai-service/` (dan `ai-service/indobert/` untuk pengujian IndoBERT) ke `sys.path` di bagian atasnya, supaya modul seperti `prapemrosesan` bisa diimpor dari folder ini.

Bagian yang membutuhkan `torch` dan `transformers` (pelatihan, tokenisasi, prediksi IndoBERT, dan pengukuran CPU) **tidak diuji di sini**, karena kedua pustaka itu tidak dipasang di laptop. Bagian itu diperiksa dengan `--uji-asap` di Colab. Uji asap terakhir dijalankan dengan kode versi laporan 022. Versi laporan 023 belum dijalankan dengan pustaka asli.

## Kapan diubah

Setiap kali perilaku modul di `ai-service/` diubah, tulis atau ubah pengujiannya **lebih dulu**, lalu pastikan pengujian itu gagal sebelum kodenya diubah. Contoh: jika aturan huruf berulang di `bersihkan_teks()` diganti, ubah dulu harapan di `test_huruf_berulang_tiga_kali_atau_lebih_disingkat`.
