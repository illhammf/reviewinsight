# 018 — Alur Data Latih dari Dua Kolom

## Catatan tentang permintaan

Pesan untuk tahap ini hanya berisi bagian "Tambahan" dengan dua butir: status lisensi Multilabel dan alur data dua kolom. Prompt utama laporan 018 tidak ikut terkirim. Karena itu, tahap ini dikerjakan sebagai tahap tersendiri yang hanya mencakup dua butir tersebut. Belum ada model yang dilatih.

## Status lisensi Multilabel

Dicatat apa adanya, tanpa kesimpulan tambahan:

- **Lisensi data belum dipastikan.**
- Artikel Data in Brief (DOI 10.1016/j.dib.2023.109576) menyebut data ini untuk **penelitian nirlaba** dan tidak boleh diperjualbelikan.
- Lisensi CC BY pada artikel berlaku untuk artikelnya, bukan datanya.
- Rekaman Zenodo yang disebut artikel (DOI 10.5281/zenodo.8268213) berlisensi "Other (Open)", tetapi isinya kode, bukan CSV dataset.
- Asal tepat CSV di `data/mentah/` belum diketahui.

Laporan ini **tidak** menyimpulkan bahwa data Multilabel bebas dipakai. Multilabel dipakai di bawah hanya untuk mencoba jalannya alur data. Sebelum dataset dipilih untuk melatih model (PRD 5.2, Iterasi 1, dan risiko "lisensinya tidak jelas" di PRD 12), lisensinya perlu dipastikan dulu ke pemilik data. Status ini juga ditulis di komentar `data/pengaturan_dataset.toml` dan di bagian "Sumber data" pada `data/README.md`.

## Yang dikerjakan

1. **Satu tempat untuk nama kolom.** Di `data/pengaturan_dataset.toml` ditulis nama berkas, `kolom_teks`, `kolom_label`, pemetaan label, dan perbandingan pembagian data. Kode tidak menyebut nama kolom dataset mana pun.
2. **Alur dua kolom** di `data/skrip/siapkan_data.py`:
   - Hanya kolom teks dan label yang dibaca. Kolom lain, termasuk nama pengulas, tidak diambil.
   - Label dipetakan ke `positif`, `netral`, dan `negatif` tanpa membedakan huruf besar. Label yang tidak tercantum di peta dibuang dan dihitung, bukan ditebak.
   - Teks kosong dan duplikat dibuang. Duplikat dibandingkan setelah huruf kecil dan spasi berlebih dirapikan.
   - Teks yang sama dengan label berbeda dibuang semua kemunculannya.
   - Data dibagi menjadi latih, validasi, dan uji per label dengan benih tetap.
   - Hasilnya berkolom tetap `teks,label`, jadi langkah sesudahnya tidak perlu tahu dataset mana yang dipakai.
3. **Pesan jika pengaturan salah.** Jika kolom tidak ada, skrip berhenti dan menyebutkan kolom yang tersedia. Jika kunci pengaturan kurang, namanya disebutkan. Jika perbandingan pembagian tidak berjumlah 1, skrip juga menolaknya.
4. **Pengujian** `data/skrip/test_siapkan_data.py` dengan 16 kasus. Ditulis lebih dulu dan gagal sebelum kode dibuat.

## Hasil dengan pengaturan sekarang (Multilabel)

> **Diperbarui pada tahap 020.** Sejak laporan 020, duplikat dibandingkan dengan kunci terkuat, yaitu teks setelah pembersihan dan normalisasi kamus IndoCollex (`[kunci_ulasan]` di `data/pengaturan_dataset.toml`). Akibatnya, angka berubah. Angka semula tahap 018 tetap dicatat di bawah sebagai riwayat.

Angka dari `data/olahan/siap/ringkasan.json` (dijalankan ulang pada tahap 020):

| Tahap | Aturan sekarang (020) | Semula (018) |
|---|---|---|
| Baris di berkas sumber | 21.697 | 21.697 |
| Dibuang: label tidak dikenal | 0 | 0 |
| Dibuang: teks kosong | 0 | 0 |
| Dibuang: kosong setelah dibersihkan | 18 | – |
| Dibuang: duplikat | 614 | 254 |
| Dibuang: label bertentangan | 251 | 67 |
| **Dipakai** | **20.814** | **21.376** |

Sekarang:

| Bagian | Jumlah | negatif | netral | positif |
|---|---|---|---|---|
| Latih | 16.652 | 6.092 | 5.676 | 4.884 |
| Validasi | 2.081 | 761 | 709 | 611 |
| Uji | 2.081 | 761 | 709 | 611 |
| **Total** | **20.814** | **7.614** | **7.094** | **6.106** |

Semula (018):

| Bagian | Jumlah | negatif | netral | positif |
|---|---|---|---|---|
| Latih | 17.102 | 6.147 | 5.878 | 5.077 |
| Validasi | 2.137 | 768 | 735 | 634 |
| Uji | 2.137 | 768 | 735 | 634 |
| **Total** | **21.376** | **7.683** | **7.348** | **6.345** |

Label `negative` (huruf kecil, 6 baris menurut laporan 017) ikut terpetakan ke `negatif`, jadi tidak ada label yang tidak dikenal.

### Selisih dengan angka di laporan 017

Bagian ini menjelaskan angka semula tahap 018. Selisih antara aturan 018 dan aturan 020 dibahas di laporan 020.

Laporan 017 mencatat 97 duplikat teks dan 10 teks dengan label bertentangan untuk Multilabel. Di sini jumlahnya lebih besar karena cara membandingkannya berbeda:

| Cara membandingkan teks | Baris berulang | Teks bertentangan | Baris di teks bertentangan |
|---|---|---|---|
| Sama persis setelah spasi di ujung dibuang (laporan 017) | 97 | 10 | 20 |
| Huruf kecil dan spasi berlebih dirapikan (alur ini) | 291 | 30 | 67 |

Dari 291 baris berulang, 37 berada di teks yang labelnya bertentangan dan ikut terbuang sebagai "label bertentangan". Sisanya, 254, dibuang sebagai duplikat. Jumlah yang dibuang menjadi 254 + 67 = 321, dan 21.697 − 321 = 21.376. Angka cocok persis (97 dan 10) dihitung ulang dari hasil alur ini dan sama dengan laporan 017.

## Uji mengganti dataset tanpa mengubah kode

Tiga berkas pengaturan sementara dibuat di luar repository. Kode tidak diubah. Berkas-berkas ini tidak berisi `[kunci_ulasan]`, sehingga angkanya memakai aturan 018 dan tidak berubah oleh tahap 020.

| Pengaturan | Kolom | Hasil |
|---|---|---|
| PRDECT-ID | `Customer Review`, `Sentiment` (peta hanya positive dan negative) | 5.400 baris, 112 duplikat dibuang, 5.288 dipakai (negatif 2.746, positif 2.542). Latih 4.230, validasi 529, uji 529 |
| SmSA `train_preprocess.tsv` (tanpa judul) | `kolom 1`, `kolom 2`, `ada_judul = false` | 11.000 baris, 67 duplikat dibuang, 10.933 dipakai (negatif 3.412, netral 1.138, positif 6.383). Latih 8.747, validasi 1.093, uji 1.093 |
| PRDECT-ID dengan kolom salah | `ulasan` | Berhenti dengan kode keluar 1: `Kolom 'ulasan' tidak ada di PRDECT-ID Dataset.csv. Kolom yang tersedia: ['Category', 'Product Name', 'Location', 'Price', 'Overall Rating', 'Number Sold', 'Total Review', 'Customer Rating', 'Customer Review', 'Sentiment', 'Emotion'].` |

Ketiga hasil berbentuk `teks,label`. Status lisensi SmSA juga masih "belum diperiksa untuk datasetnya" (lihat `data/README.md`). Uji ini tidak berarti SmSA dipilih.

## Yang tidak cocok dengan PRD atau perlu diputuskan

| Hal | Keterangan |
|---|---|
| Perbandingan latih, validasi, dan uji | PRD hanya menyebut model dievaluasi dengan data uji dan metrik accuracy, precision, recall, macro-F1, dan confusion matrix. Perbandingannya tidak disebutkan. 80/10/10 dengan benih 17 adalah pilihan saya, dan bisa diubah di `[pembagian]` |
| Definisi duplikat | PRD 7.2 mendefinisikan duplikat unggahan sebagai teks, rating, dan tanggal yang sama. Data latih hanya punya teks dan label, jadi duplikat di sini dibandingkan dari teks saja. Cara merapikan teksnya sama dengan aplikasi |
| Teks yang labelnya bertentangan | PRD tidak mengatur hal ini. Saya memilih membuang semua kemunculannya |
| Kelas netral | PRD meminta tiga label. PRDECT-ID tidak punya kelas netral, jadi hasilnya hanya dua label. Tidak ada label yang dikarang |
| Tanda kutip di teks Multilabel | Teks dipertahankan apa adanya, termasuk tanda kutip yang memang bagian dari ulasan (lihat laporan 017). Membersihkan teks lebih lanjut adalah keputusan untuk tahap model |

## File yang dibuat atau diubah

| File | Perubahan |
|---|---|
| `data/pengaturan_dataset.toml` | Baru. Satu-satunya tempat nama berkas dan nama kolom, beserta catatan status lisensi Multilabel |
| `data/skrip/siapkan_data.py` | Baru. Alur data dua kolom |
| `data/skrip/test_siapkan_data.py` | Baru. 16 pengujian |
| `data/README.md` | Python 3.11 ke atas (karena `tomllib`), berkas baru di tabel, bagian "Alur data latih yang hanya bergantung pada dua kolom", dan cara mengganti dataset |
| `README.md` | Baris kemajuan Data diperbarui |
| `docs/laporan/018-alur-data-latih.md` | Laporan ini |

Hasil di `data/olahan/siap/` (`latih.csv`, `validasi.csv`, `uji.csv`, `ringkasan.json`) tidak masuk Git karena `data/olahan/` diabaikan.

## Cara menjalankan

Dari folder root project:

```bash
python3 data/skrip/siapkan_data.py                                   # memakai data/pengaturan_dataset.toml
python3 data/skrip/siapkan_data.py --pengaturan jalur/lain.toml --keluaran folder/hasil
python3 -m unittest discover -s data/skrip                           # semua pengujian skrip data
```

Untuk mengganti dataset, ubah bagian `[dataset]` dan `[label]` di `data/pengaturan_dataset.toml`.

## Hasil pengujian

- `python3 -W error::ResourceWarning -m unittest discover -s data/skrip` menjalankan 38 tes (22 lama + 16 baru), hasilnya `OK`.
- Sebelum kode dibuat, `test_siapkan_data` gagal dengan 16 error karena fungsinya belum ada. Pada percobaan pertama setelah kode dibuat, satu tes gagal: berkas pengaturan yang kurang `kolom_label` dilaporkan sebagai bagian `[pembagian]` yang hilang. Urutan pemeriksaan diubah mengikuti urutan berkas, lalu semua tes lulus.
- `python3 data/skrip/siapkan_data.py` dengan Multilabel selesai dalam sekitar 2 detik dan menghasilkan angka di atas.
- Uji ganti dataset (PRDECT-ID, SmSA, dan kolom salah) dijalankan dengan hasil seperti tabel di atas.

## Kendala

- Prompt utama 018 tidak terlihat. Jika ada permintaan lain di prompt itu, misalnya melatih model, belum dikerjakan.
- `tomllib` baru ada sejak Python 3.11. Di mesin ini terpasang Python 3.12.3. Sebelumnya README menyebut 3.10, dan sudah diperbaiki.
- Hasil `data/olahan/siap/` sempat dibuat oleh root dan sudah diubah pemiliknya ke `ilhamfirmansyah`.

## Langkah berikutnya

1. Pastikan lisensi Multilabel ke pemilik data atau penulis artikel. Sampai itu jelas, Multilabel jangan dianggap bebas dipakai.
2. Periksa lisensi dataset SmSA di README IndoNLU, karena SmSA adalah pilihan lain dengan tiga label.
3. Putuskan dataset final dan perbandingan pembagiannya, lalu ubah `data/pengaturan_dataset.toml`.
4. Lanjut ke tahap model: melatih model dasar dari `latih.csv`, memilih pengaturan dengan `validasi.csv`, dan melaporkan metrik PRD per kelas dari `uji.csv`.
