# Pengujian Layanan AI

Folder ini berisi pengujian otomatis untuk modul di `ai-service/`. Pengujiannya memakai `unittest` bawaan Python dan **data karangan kecil**, bukan dataset asli. Karena itu, pengujian cepat (beberapa detik) dan tidak membutuhkan `data/mentah/`.

## Isi folder

| Berkas | Yang diuji |
|---|---|
| `test_prapemrosesan.py` | Pembersihan teks, pemuatan kamus beserta alasan baris yang dilewati, dan normalisasi kata |
| `test_metrik.py` | Akurasi, precision, recall, macro-F1, dan confusion matrix (angka harapan dihitung tangan); bootstrap yang bisa diulang; aturan netral untuk set lintas domain |
| `test_latih_baseline.py` | Aturan memilih kombinasi saat skor seri; aturan memilih lengan dari bootstrap; pelatihan yang **tidak membutuhkan `uji.csv`**; penolakan kamus yang berubah |
| `test_evaluasi_baseline.py` | Data uji hanya bisa dibuka sekali, pembukaan ulang wajib memakai alasan, dan hasil uji serta lintas domain ditulis lengkap |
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

Setiap berkas pengujian menambahkan folder `ai-service/` ke `sys.path` di bagian atasnya, supaya modul seperti `prapemrosesan` bisa diimpor dari folder ini.

## Kapan diubah

Setiap kali perilaku modul di `ai-service/` diubah, tulis atau ubah pengujiannya **lebih dulu**, lalu pastikan pengujian itu gagal sebelum kodenya diubah. Contoh: jika aturan huruf berulang di `bersihkan_teks()` diganti, ubah dulu harapan di `test_huruf_berulang_tiga_kali_atau_lebih_disingkat`.
