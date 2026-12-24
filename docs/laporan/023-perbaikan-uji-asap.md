# 023 — Perbaikan setelah uji asap IndoBERT pertama

Tanggal: 23 Desember 2026

## Ringkasan

Pemilik repo menjalankan uji asap fase 1 (`--uji-asap`, model indobert-base-p1, tiga laju belajar) di Google Colab dengan GPU Tesla T4, torch 2.14.1+cu130, transformers 5.24.1, dan Python 3.13. Uji asap itu memakai kode versi laporan 022 dan selesai tanpa galat. **Pelatihan penuh belum dijalankan.**

Log uji asap memperlihatkan empat hal yang perlu diperiksa:

1. macro-F1 validasi 0,3333 dan loss 0,9737, sama persis untuk ketiga laju belajar;
2. peringatan `num_labels=3 ... incompatible ... id2label map of length 5`;
3. run 1 mengunduh `pytorch_model.bin`, sedangkan di run 2 muncul unduhan `model.safetensors`;
4. peringatan bahwa *memory efficient attention* tidak deterministik.

Laporan ini menjawab ketujuh poin permintaan. Semua perubahan kode hanya diuji di laptop **tanpa torch dan transformers asli**: dengan tes unit dan dengan uji kering memakai pustaka tiruan. **Bagian yang butuh torch belum dijalankan dengan pustaka asli setelah perubahan ini**, jadi uji asap di Colab perlu diulang.

## 1. Sumber data di `data/README.md`

Bagian "Sumber data" ditulis ulang. Kalimat lama "Tidak ada berkas dataset yang diunduh" diganti. Sekarang tertulis bahwa semua berkas di `mentah/` diunduh sendiri oleh pemilik repo, sedangkan Claude hanya membaca halaman dan API sumbernya.

| Dataset | Isi baru |
|---|---|
| PRDECT-ID | Asal berkas `https://data.mendeley.com/datasets/574v66hf2v` (DOI 10.17632/574v66hf2v.1), CC BY 4.0 |
| Edelweiss | Asal berkas `https://data.mendeley.com/datasets/6r3m2r8m65/1`: DOI 10.17632/6r3m2r8m65.1, CC BY 4.0, versi 1, terbit 29 Januari 2026. Deskripsi menyebut `RAW.csv` dan `CLEAN.csv`, tetapi berkas yang diunduh berbentuk XLSX dengan lembar RAW dan CLEAN. Daftar berkas di halaman tidak terbaca. API Mendeley mencantumkan satu XLSX 369.912 byte, sama dengan berkas lokal. Cara pemberian label CLEAN tidak dinyatakan |
| Multilabel | Asal berkas Zenodo DOI 10.5281/zenodo.8268213. Lisensi tetap **belum terpastikan** |
| SmSA | Folder `dataset/smsa_doc-sentiment-prosa/` di `https://github.com/IndoNLP/indonlu` |
| Example Dataset For Review | Ditulis apa adanya: **asal belum diketahui** |

**Koreksi klaim lama tentang Zenodo.** Laporan 018 dan README lama menulis bahwa rekaman Zenodo "isinya kode, bukan CSV dataset". Sumber primer membantah klaim itu, jadi klaimnya diganti. Bukti yang dibaca pada 23 Desember 2026:

- API `https://zenodo.org/api/records/8268213`: tipe *Software*, versi "CreateCodeForPaper", terbit 21 Agustus 2023, lisensi `other-open` ("Other (Open)"). Isinya satu berkas zip berukuran 826.155 byte, dengan md5 `6be2e2fa22942d06c349c2e1ce606627`.
- Pratinjau zip di halaman Zenodo. Isinya `Data Scrapping Code/Data_Scrapping_for_GitHub.ipynb`, `LICENSE` (17,5 kB), `Readme.md`, dan `README.md`. Ada juga folder `Multilabel Sentiment and Emotion Dataset from Indonesian Mobile Application Review/` berisi CSV dataset (2,4 MB), serta folder `Partial Example Data from Main Dataset for Review/` berisi `Example Dataset For Review (Indo-English).csv` (83,2 kB).
- Berkas lokal: Multilabel 2.377.115 byte dan Example 83.164 byte. Angkanya cocok dengan ukuran yang dibulatkan, tetapi kesamaan per byte **belum diperiksa**, karena checksum Zenodo hanya ada untuk zip-nya.

Isi berkas `LICENSE` di zip belum dibaca, jadi lisensinya tetap ditulis "belum terpastikan". Untuk Example, temuan berkas bernama sama di zip itu dicatat sebagai catatan, tetapi asalnya tetap ditulis "belum diketahui". Laporan 017 dan 018 tidak diubah, karena laporan adalah catatan pada saat itu.

## 2. Pemeriksaan fase 2

| Syarat | Keadaan sebelum laporan ini | Perubahan |
|---|---|---|
| (a) Keputusan IndoBERT melawan baseline memakai skor validasi tiga run segar fase 2, bukan skor fase 1 | **Sudah sesuai.** `putuskan` menghitung skor dari `prediksi_validasi.csv` setiap run di `hasil/fase2/`. Skor fase 1 di `pilihan_fase1.json` tidak dibaca. Run fase 2 dilatih ulang dari awal di folder `fase2/`, karena `rencana_fase2` tidak membaca hasil fase 1 | Kode tidak diubah. Ditambah tes `test_keputusan_memakai_validasi_fase2_bukan_fase1`: run fase 1 benih 17 dengan skor sempurna dan `skor_validasi` 1,0 di pilihan tidak ikut dihitung |
| (b) Bobot ketiga benih disimpan | **Belum sesuai.** Bawaannya disimpan, tetapi pilihan `--tanpa-model` memungkinkan bobot dilewati | `--tanpa-model` dihapus, dan fase 2 selalu menyimpan `model/`. Run baru ditandai selesai setelah model tersimpan dan label `config.json`-nya diperiksa. SHA-256 berkas model dicatat di `metadata.json` (`model_disimpan`). `putuskan` menolak run tanpa catatan itu. Tes: `test_fase2_tidak_punya_pilihan_tanpa_model` dan `test_run_fase2_tanpa_bobot_tersimpan_ditolak` |
| (c) Data uji dibuka sekali setelah berkas keputusan ditulis, juga bila IndoBERT tidak lolos | **Sudah sesuai.** `nilai_uji` mewajibkan `keputusan_validasi.json` dan tidak melihat status lolos | Kode tidak diubah. Ditambah tes `test_uji_dibuka_sekali_juga_jika_tidak_lolos`: IndoBERT tidak lolos, uji dibuka sekali, kesimpulan "Baseline tetap dipakai" ikut di hasil, dan pembukaan kedua ditolak |

## 3. Uji asap: macro-F1 0,3333 dan loss 0,9737 yang sama

**Cara subset diambil: urut dari baris awal.** Kode versi 022 di `muat_data` memakai `isi["teks"][:batasi]` dan `isi["label"][:batasi]`, yaitu 64 baris pertama berkas.

**Kelas di 64 baris itu: hanya negatif.** Dihitung di laptop dari `data/olahan/siap/`:

| Berkas | 64 baris pertama | Susunan berkas |
|---|---|---|
| `latih.csv` (16.652 baris) | 64 negatif, 0 netral, 0 positif | 1.471 blok label berurutan; blok pertama 2.662 negatif, lalu 4.265 positif |
| `validasi.csv` (2.081 baris) | 64 negatif, 0 netral, 0 positif | 187 blok; blok pertama 329 negatif, lalu 535 positif |

**Cara macro-F1 dihitung jika ada kelas tanpa data.** `metrik.macro_f1` merata-rata F1 ketiga kelas di `LABEL`. F1 satu kelas adalah 2TP / (2TP + FP + FN), dan bernilai 0 jika penyebutnya 0. Aturan ini sama dengan `zero_division=0` di scikit-learn. Jadi kelas yang tidak punya data benar dan tidak pernah ditebak tetap ikut dirata-rata dengan nilai 0. Jika validasi hanya berisi negatif, macro-F1 = F1_negatif / 3. Angka 0,3333 berarti F1_negatif = 1, yaitu **ke-64 baris validasi ditebak negatif**. Diperiksa di laptop: `macro_f1(64 × negatif, 64 × negatif)` = 0,333333. Satu tebakan positif saja sudah membuatnya 0,330709. Model itu dilatih dengan 64 baris yang semuanya negatif, jadi tebakan itu wajar.

**Mengapa loss sama untuk ketiga laju belajar.** 64 baris dengan batch 32 menghasilkan 2 langkah. Pemanasan 10% dibulatkan ke atas menjadi 1 langkah, dan pengali laju belajar di langkah 0 adalah 0 (`faktor_laju(0, 2, 1)` = 0). Akibatnya:

1. batch 1: loss dihitung dengan bobot awal, lalu bobot diperbarui dengan laju 0, sehingga tidak berubah;
2. batch 2: loss dihitung dengan bobot yang masih sama dengan bobot awal, lalu diperbarui dengan laju penuh.

Kedua loss yang dirata-rata dihitung sebelum ada perubahan bobot yang bergantung pada laju belajar. Benihnya sama, jadi kepala klasifikasi awal, dropout, dan urutan batch juga sama. Karena itu loss 0,9737 identik. Validasi dihitung setelah langkah 2, yang memang bergantung pada laju belajar, tetapi ketiganya tetap menebak semua negatif.

**Perbaikan.** Subset diganti menjadi **acak berstratifikasi dengan benih tetap 17** (`alat.subset_berstrata`). Jatah tiap kelas sebanding dengan sebarannya: bagian bulat kuota lebih dulu, lalu sisa baris diberikan ke pecahan terbesar, dan setiap kelas mendapat sedikitnya satu baris. Teks uji dan lintas domain di uji asap fase 2 tidak berlabel, jadi diambil acak biasa dengan benih yang sama (`alat.subset_acak`). Hasilnya pada data asli, dihitung di laptop dari paket baru:

| Berkas | Subset uji asap baru |
|---|---|
| `latih.csv` | 23 negatif, 22 netral, 19 positif |
| `validasi.csv` | 23 negatif, 22 netral, 19 positif |

Log `fase 1 dimulai` kini mencetak sebaran label ini. Perlu dicatat: **loss uji asap tetap akan sama untuk ketiga laju belajar**, karena jumlah langkahnya tetap 2. Itu wajar dan bukan galat. Pada pelatihan penuh, satu epoch berisi 521 langkah, dan pemanasannya 209 dari 2.084 langkah untuk 4 epoch.

## 4. Peringatan `num_labels=3 ... id2label map of length 5`

**Penyebab (dari kode sumber transformers 5.24.1, `configuration_utils.py`).** Kode lama **sudah** memberikan `id2label` dan `label2id` secara eksplisit bersama `num_labels=3`. Masalahnya ada di urutan proses dalam transformers:

- `from_dict` (baris 1076 dan 1092) memasukkan `num_labels` ke isi config lalu memanggil `cls(**config_dict)`;
- di `__init__` (baris 454–462), `num_labels=3` dibandingkan dengan `id2label` dari `config.json` asli, yang berisi lima label (`LABEL_0` sampai `LABEL_4`, dibaca dari `config.json` revisi yang dikunci). Saat itulah peringatan muncul;
- `id2label` dan `label2id` dari argumen baru dipasang sesudahnya.

Menurut kode sumber itu, labelnya kemungkinan akhirnya benar. Namun `config.json` asli juga membawa `"_num_labels": 5`, yang disimpan apa adanya ke `config.json` model hasil latih. Hal ini **belum diperiksa di Colab**, karena fase 1 tidak menyimpan model.

**Perbaikan.**

- Konfigurasi dimuat lebih dulu (`AutoConfig.from_pretrained`). Lalu `alat.atur_label_konfigurasi` mengganti `id2label` menjadi `{0: negatif, 1: netral, 2: positif}` dan mengganti `label2id`. Setelah itu baru `num_labels` diatur ke 3 (di transformers 5, pengatur `num_labels` mengganti label menjadi `LABEL_i` jika jumlahnya berbeda), dan `_num_labels` disamakan menjadi 3.
- Model dimuat dengan `config=` tanpa argumen `num_labels`, jadi peringatan itu seharusnya tidak muncul lagi.
- `alat.periksa_label_konfigurasi` memeriksa label setelah model dimuat, setelah model disimpan (`model/config.json` di fase 2), dan di `ukur_kecepatan_cpu.py` sebelum pengukuran.

Tesnya ada di `UjiLabelKonfigurasi` (termasuk tiruan perilaku `num_labels` transformers 5), `test_model_tersimpan_diperiksa_labelnya_dan_dicatat_sha256`, dan `test_model_dengan_label_bawaan_ditolak`.

## 5. Bobot `pytorch_model.bin` dan unduhan `model.safetensors`

**Kesimpulan:** menurut kode sumber transformers 5.24.1, **ketiga run memuat `pytorch_model.bin` dari revisi yang dikunci**. Unduhan `model.safetensors` di run 2 berasal dari utas latar yang hasilnya tidak dipakai. Kesimpulan ini berasal dari pembacaan kode sumber dan log, **bukan dari catatan saat run berjalan**, karena log versi 022 tidak mencatat berkas bobot yang dimuat.

Buktinya:

1. **Revisi yang dikunci tidak punya safetensors.** Daftar berkas dari API pohon Hugging Face (`/api/models/<repo>/tree/<revisi>`), dibaca 23 Desember 2026, hanya memuat bobot berikut. SHA-256 di bawah adalah `lfs.oid` dari API itu.

   | Model | `pytorch_model.bin` | SHA-256 | Bobot lain |
   |---|---|---|---|
   | indobert-base-p1 @ `c2cd0b51` | 497.810.400 byte | `725fead20c01d47e0192426ac1474eff19e993b52b971c05bca5e96054be41f8` | `tf_model.h5`, `flax_model.msgpack` |
   | indobert-lite-base-p1 @ `5b3f705b` | 46.739.879 byte | `5e934d3f0a095dff24acf3349458c72ae1297ca71f92f70e70e3430d005018ac` | `tf_model.h5` |
   | indolem-base-uncased @ `7ccb3cd0` | 444.780.374 byte | `f8b5cef307af1f6953a241c7d993104418321ca56f7155681b0656f7a2bc62c3` | `flax_model.msgpack` |

2. **Cara transformers memilih berkas** (`modeling_utils.py`, `_get_resolved_checkpoint_files`). Transformers mencari `model.safetensors` di revisi itu, lalu indeksnya. Jika keduanya tidak ada, ia beralih ke `pytorch_model.bin` di revisi yang sama (baris 698: "This repo has no safetensors file of any kind, we switch to PyTorch").

3. **Utas konversi di latar.** Jika berkas yang dimuat adalah `.bin` dan revisi itu tidak punya safetensors, transformers menjalankan `Thread-auto_conversion` (baris 661 dan 727). Syaratnya: tidak offline, `DISABLE_SAFETENSORS_CONVERSION` tidak diatur, dan tidak ada subfolder. Di `safetensors_conversion.py`, utas itu menjalankan langkah berikut:
   - mencari PR terbuka berjudul "Adding `safetensors` variant of this model" buatan SFconvertbot;
   - jika tidak ada, memanggil `spawn_conversion` (baris 72), yang meminta Space `safetensors-convert.hf.space` **membuka PR baru di repositori model**;
   - mengunduh `model.safetensors` dari `refs/pr/<nomor>` (baris 82 dan 112). Hasilnya tidak dipakai oleh pemuatan yang sedang berjalan.

4. **Cocok dengan log.** indobert-base-p1 punya PR SFconvertbot yang masih terbuka (#3, #4, #5), dan `model.safetensors` di PR itu berukuran 497.787.752 byte. Di log, progres unduhan `model.safetensors` baru muncul **setelah** LOAD REPORT run 2, jadi bobot run 2 sudah dimuat sebelum unduhan itu. Di run 3 tidak ada unduhan, karena berkasnya sudah ada di cache.

**Risiko jika dibiarkan.** Untuk indolem, satu-satunya PR safetensors (#2) dibuat pengguna lain, bukan SFconvertbot. Utas itu akan memanggil `spawn_conversion`, yang bisa membuka PR baru di repositori milik orang lain. Selain itu, PR bukan revisi yang dikunci.

**Perbaikan.**

- `DISABLE_SAFETENSORS_CONVERSION=1` diatur sebelum transformers dipakai.
- Setiap model diunduh sekali per proses dengan `huggingface_hub.snapshot_download(repo, revision=<revisi terkunci>, allow_patterns=[config.json, vocab.txt, special_tokens_map.json, tokenizer_config.json, added_tokens.json, pytorch_model.bin])`, lalu dimuat dari folder lokal itu dengan `local_files_only=True` dan `use_safetensors=False`. Dari folder lokal, transformers tidak menjalankan utas konversi.
- Sebelum dipakai di setiap run, `periksa_unduhan` memeriksa tiga hal: ukuran `pytorch_model.bin` sama dengan `byte_bobot`, SHA-256-nya sama dengan `sha256_bobot` yang kini ada di `alat.MODEL`, dan tidak ada `*.safetensors` di folder itu. Jika tidak cocok, proses berhenti.
- `metadata.json` setiap run mencatat `bobot_awal` (repo, revisi, berkas, byte, SHA-256), dan log mencetak, misalnya, `bobot awal pytorch_model.bin 497810400 byte, SHA-256 725fead20c01 cocok dengan revisi c2cd0b51ddce`. Dengan begitu, kesamaan bobot di semua run bisa dibuktikan dari hasilnya, bukan hanya dari kode sumber.

## 6. Baris per detik dan panjang token maksimum

**Baris per detik.** Setiap epoch kini mencatat `baris_per_detik_latih` dan `baris_per_detik_validasi` di `metadata.json` (`alat.baris_per_detik`, bernilai None jika waktunya 0). Baris log epoch dibuat oleh `pesan_epoch`, contohnya:

```text
indobert-base-p1_lr2e-05_b32_s17 epoch 2/4: loss 0.5123, macro-F1 validasi 0.7812, latih 400 detik (41.6 baris/detik), validasi 10 detik (208.1 baris/detik)
```

**Panjang token maksimum dari seluruh data latih.** Ada empat lapis pengaman:

1. Tanpa `--uji-asap`, `muat_data` menolak berjalan jika jumlah baris `latih.csv` dan `validasi.csv` berbeda dengan `jumlah_baris` di manifest (16.652 dan 2.081).
2. `langkah0_<model>.json` kini menyimpan `jumlah` dan `sidik_teks_latih`, yaitu SHA-256 daftar teks, bukan teksnya. Berkas lama dipakai ulang hanya jika sidiknya cocok dengan teks yang sedang dipakai (`siapkan_langkah0`). Berkas dari uji asap atau dari versi 022 (tanpa sidik) dihitung ulang. Berkas uji asap lama di Drive termasuk yang akan dihitung ulang.
3. Log mencetak `langkah 0 <model> (dihitung|dari berkas): dari <N> baris latih, ...`.
4. Setiap run fase 1 mencatat `langkah0` (jumlah dan sidik) di `metadata.json`. `evaluasi_indobert.py pilih` mencocokkannya dengan `latih.csv` di laptop dan menolak run yang panjang tokennya tidak dihitung dari seluruh data latih.

## 7. Tambahan: run lama dari kode lain menghentikan proses

Perubahan ini memunculkan satu risiko baru. Folder `hasil/asap/fase1/` di Drive masih berisi tiga run uji asap versi 022 yang punya `selesai.json`. Dengan kode lama, run seperti itu dilewati diam-diam, sehingga uji asap ulang tidak akan menjalankan kode baru. Kini `run_sudah_selesai` membandingkan `sha256_kode` di `metadata.json` run itu dengan kode yang sedang berjalan. Jika berbeda, proses berhenti dengan pesan "dikerjakan dengan kode yang berbeda" dan saran untuk memindahkan foldernya. Tesnya ada di `UjiRunSelesai`.

## Paket fase 1 baru

`ai-service/keluaran/indobert/paket_fase1.zip` dibuat ulang (721.317 byte):

```text
SHA-256: d2dde88d3ac730258e303ba39dcf8d1462afcc383414f2f72f531b59d34a97bb
```

Paket lama (`71ba8b0dacd8ef688a571fcb758a80b88521da00fa7caf08529c592bdb0edbf9`) tidak bisa dipakai lagi, karena skrip Colab menolak kode yang berbeda dengan manifest. Data di dalamnya tidak berubah: latih `81c1ecc8…`, validasi `aa15143c…`. Yang berubah hanya kode:

| Berkas di paket | SHA-256 |
|---|---|
| `kode/latih_indobert_colab.py` | `0d9f6ba42b078a723ddaa48bc736a9a792187aa9f3cf524785b4ffc5d320bb3f` |
| `kode/alat_indobert.py` | `1a6c1a5c809a019d0413cff4e31fdfefd9dc3201977f00d8be0f173a3f494609` |
| `kode/metrik.py` | `272abf06b0d7c04abe9252311acdb4be1baf887fb5355a26bb9835fed2773553` (tidak berubah) |
| `kode/prapemrosesan.py` | `db12ba6cda5b4168b44381b97be9fdbf6418689cc55d51c618a5e07604d26ac4` (tidak berubah) |

SHA-256 zip akan berbeda setiap kali paket dibuat ulang, karena manifest mencatat waktu pembuatan.

## Berkas yang diubah

| Berkas | Perubahan |
|---|---|
| `ai-service/indobert/alat_indobert.py` | `sha256_bobot` per model, `BERKAS_BOBOT`, `POLA_UNDUHAN`, `PETA_ID_LABEL`/`PETA_LABEL_ID`, `subset_berstrata`, `subset_acak`, `atur_label_konfigurasi`, `periksa_label_konfigurasi`, `periksa_folder_bobot`, `sidik_teks`, `langkah0_masih_berlaku`, `baris_per_detik` |
| `ai-service/indobert/latih_indobert_colab.py` | Subset uji asap acak berstratifikasi; jumlah baris penuh dicocokkan dengan manifest; `siapkan_langkah0`, `pesan_epoch`, `pesan_data`, `periksa_unduhan`, `periksa_model_tersimpan`, `run_sudah_selesai`; unduhan snapshot revisi terkunci; konfigurasi label sebelum model dimuat; baris per detik; `--tanpa-model` dihapus; `DISABLE_SAFETENSORS_CONVERSION=1`; versi `huggingface_hub` dicatat |
| `ai-service/indobert/evaluasi_indobert.py` | `pilih` memeriksa `langkah0`; `putuskan` menolak run fase 2 tanpa `model_disimpan`; komentar pembuka |
| `ai-service/indobert/ukur_kecepatan_cpu.py` | Label `config.json` diperiksa sebelum torch diimpor |
| `ai-service/test/test_alat_indobert.py` | 21 tes baru |
| `ai-service/test/test_latih_indobert_colab.py` | 14 tes baru; satu tes lama (`test_batasi_untuk_uji_asap`) diganti `test_batasi_mengambil_subset_berstratifikasi_bukan_baris_awal` |
| `ai-service/test/test_evaluasi_indobert.py` | 5 tes baru; pembuat hasil palsu kini menulis `langkah0` dan `model_disimpan` |
| `ai-service/test/test_ukur_kecepatan_cpu.py` | 1 tes baru; `config.json` palsu kini berlabel tiga kelas |
| `data/README.md` | Bagian "Sumber data" (poin 1) dan kalimat lisensi di bagian atas |
| `ai-service/indobert/README.md` | Status, konsep bobot dan label, uji asap berstratifikasi, cara memindahkan hasil uji asap lama, isi log, bobot fase 2 selalu disimpan |
| `ai-service/test/README.md`, `ai-service/README.md`, `README.md` | Status dan isi tes diperbarui |
| `docs/laporan/023-perbaikan-uji-asap.md` | Laporan ini |

Berkas yang diabaikan Git: `ai-service/keluaran/indobert/paket_fase1.zip` (dibuat ulang).

## Cara menjalankan

Di laptop, dari folder root project:

```bash
ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test
python3 -m unittest discover -s data/skrip
ai-service/.venv/bin/python ai-service/indobert/buat_paket_colab.py fase1
```

Di Colab (langkah lengkapnya di `ai-service/indobert/README.md`):

1. Unggah `paket_fase1.zip` baru ke `MyDrive/reviewinsight/` untuk menggantikan yang lama.
2. Pindahkan hasil uji asap lama, supaya tidak tercampur dengan kode baru:
   ```text
   !mv /content/drive/MyDrive/reviewinsight/hasil/asap /content/drive/MyDrive/reviewinsight/hasil/asap_lama_022
   ```
3. Ekstrak paket ke `/content/paket`, lalu jalankan uji asap lagi:
   ```text
   !python /content/paket/kode/latih_indobert_colab.py fase1 --paket /content/paket --keluaran /content/drive/MyDrive/reviewinsight/hasil --model indobert-base-p1 --uji-asap
   ```
4. Periksa log:
   - `fase 1 dimulai` menyebut 23/22/19 untuk latih dan validasi;
   - setiap run mencetak `bobot awal pytorch_model.bin 497810400 byte, SHA-256 725fead20c01 cocok dengan revisi c2cd0b51ddce`;
   - peringatan `num_labels=3 ... incompatible` tidak muncul;
   - tidak ada unduhan `model.safetensors`;
   - baris epoch memuat `baris/detik`.

## Hasil pengujian yang benar-benar dijalankan

| Pengujian | Hasil |
|---|---|
| `ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test` | **145 tes lulus** (sebelumnya 104; 41 tes baru) |
| `python3 -m unittest discover -s data/skrip` | **46 tes lulus** |
| Pemeriksaan docstring dengan `ast` pada semua berkas `ai-service/indobert/*.py` dan tes IndoBERT | Tidak ada fungsi atau kelas tanpa docstring |
| `muat_data` dari `paket_fase1.zip` baru yang diekstrak, dengan kode dari dalam paket itu, tanpa torch | Penuh: latih 16.652 (6.092/5.676/4.884), validasi 2.081 (761/709/611), cocok dengan manifest. Uji asap: 64 baris latih dan 64 baris validasi, masing-masing 23/22/19. Teks tidak dicetak |
| Uji kering dengan torch, transformers, dan huggingface_hub **TIRUAN** (skrip di scratchpad, bukan di repo) pada data karangan 120/90 baris | Berjalan tanpa traceback: uji asap fase 1, fase 1 penuh 9 run, `pilih`, uji asap fase 2, fase 2 penuh 3 benih, `putuskan`, `uji` sekali (pembukaan kedua ditolak), dan syarat ukur CPU. Diperiksa: langkah 0 uji asap yang terbawa ke folder penuh dihitung ulang dari 120 baris; `config.json` tersimpan berisi tiga label bernama dan `_num_labels` 3; `model_disimpan` tercatat untuk ketiga benih; `model/` tidak ikut zip; run selesai dengan kode sama dilewati, sedangkan run dengan sidik kode lain menghentikan proses; `--tanpa-model` ditolak |

**Yang tidak diuji.** Bagian yang membutuhkan torch dan transformers asli **belum dijalankan setelah perubahan ini**:

- `unduh_model` dengan `snapshot_download` asli;
- `AutoConfig` dan `from_pretrained` dengan `use_safetensors=False`;
- `model.config.to_dict()` di transformers 5.24.1;
- pelatihan, `save_pretrained`, dan pengukuran CPU.

Uji kering di atas hanya membuktikan bahwa urutan langkah dan pemeriksaan di skrip saling cocok. Uji kering tidak membuktikan perilaku pustaka asli. Uji asap di Colab yang menentukan.

**Catatan TDD.** Untuk semua fungsi baru, tes ditulis lebih dulu dan terlihat gagal karena fungsinya belum ada:

| Berkas tes | Gagal lebih dulu |
|---|---|
| `test_alat_indobert.py` | 21 galat |
| `test_latih_indobert_colab.py` | 12, lalu 3 untuk `run_sudah_selesai` |
| `test_evaluasi_indobert.py` | 3 |
| `test_ukur_kecepatan_cpu.py` | 1 |

Dua tes evaluasi untuk poin 2a dan 2c langsung lulus, karena perilakunya memang sudah benar. Keduanya adalah tes pencatat perilaku, bukan bukti perubahan kode. Bagian torch tidak punya tes yang bisa dijalankan di laptop.

## Kendala

- **Shell tanpa jaringan.** Perintah `curl` ke API Hugging Face gagal (kode 000). Daftar berkas revisi dan isi `config.json` diambil dengan agen pembaca web, yang mengembalikan JSON mentahnya.
- **Peringatan *memory efficient attention* tidak deterministik** muncul karena `torch.use_deterministic_algorithms(True, warn_only=True)`. Peringatan ini tidak diubah. Akibatnya, hasil GPU bisa sedikit berbeda antarjalankan dengan benih yang sama, seperti yang sudah dicatat di laporan 022. Jika ingin deterministik penuh, pilihannya adalah memakai `attn_implementation="eager"`, yang lebih lambat. Ini perlu keputusan Anda.
- **Peringatan Hugging Face tanpa token.** Unduhan tanpa token tetap berjalan, tetapi batas kecepatannya lebih rendah. Tidak ada token yang disimpan atau diperlukan di repo.
- **Lisensi Multilabel** tetap belum terpastikan. Isi `LICENSE` di zip Zenodo belum dibaca.
- Bobot ketiga benih fase 2 memakan sekitar 1,5 GB di Drive untuk model base.

## Langkah berikutnya

1. Unggah paket baru, pindahkan `hasil/asap`, lalu jalankan ulang uji asap fase 1 dan periksa kelima hal di log (bagian "Cara menjalankan").
2. Jika uji asap lulus, jalankan fase 1 penuh untuk indobert-base-p1 dan catat waktu per run serta baris per detik.
3. Lanjutkan sesuai `ai-service/indobert/README.md` langkah 4 sampai 7.
4. Lisensi: baca isi `LICENSE` di zip Zenodo Multilabel jika Anda menyetujuinya, karena itu berarti mengunduh zip-nya.
