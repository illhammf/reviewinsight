# 025 — Venv CPU IndoBERT dan perbaikan masukan pengukuran CPU

Tanggal: 24 Desember 2026

## Ringkasan

Prompt ini melanjutkan laporan 024. Keputusan pemilik repo:

1. venv CPU disetujui dengan syarat tertentu;
2. `evaluasi_indobert.py` **tidak diubah**;
3. pemilihan masukan pengukuran CPU diperbaiki;
4. status lama di dua README diperbarui.

Hasilnya:

- `ukur_kecepatan_cpu.py` sekarang memilih 5.000 baris **acak berstratifikasi** dari data latih dengan benih `alat.BENIH`, bukan 5.000 baris pertama. Ada 11 tes baru.
- Venv `ai-service/.venv-indobert/` sudah terpasang sebagai uid 1000. Isinya Python 3.12.3, torch 2.14.1+cpu dari indeks CPU PyTorch, dan 42 paket lain dari PyPI dengan versi yang sama dengan Colab. Resolver pip tidak menemukan konflik.
- `HF_HUB_OFFLINE=1` ditunjukkan lewat kutipan kode pustaka yang terpasang. Selain itu ada uji langsung dengan soket dijaga: memuat tokenizer dan model dari folder lokal tidak mencoba membuka koneksi jaringan sama sekali.
- `perbandingan_akhir.json` mengambil angka utama, selisih, dan intervalnya dari benih median. Benih lain hanya ikut dicatat.
- Bagian "Aturan sebelum data uji dibuka" ditambahkan ke laporan 024, dan status IndoBERT di README root dan `ai-service/README.md` diperbarui.

**Tidak dijalankan:** `ukur_kecepatan_cpu.py` (pengukurannya dijalankan pemilik repo sendiri) dan `evaluasi_indobert.py uji`. Data uji IndoBERT masih belum dibuka. Laporan ini tidak memuat teks dataset.

## 1. Masukan pengukuran CPU

### Cara lama

Masukan dibaca dari `data/olahan/siap/latih.csv` (`DATA_BAWAAN = ROOT / "data" / "olahan" / "siap"`, `ukur_kecepatan_cpu.py:48`), di `periksa_syarat` baris 81 versi sebelumnya:

```python
81    teks = alat.baca_kolom(folder_data / "latih.csv", ["teks"])["teks"][:baris]
```

Jadi yang dipakai adalah 5.000 baris **pertama**, bukan pilihan acak berstratifikasi. Masalahnya, `latih.csv` tersusun berkelompok menurut label.

### Kode Colab tidak terpengaruh

`ukur_kecepatan_cpu.py` tidak termasuk dalam manifest SHA-256 paket Colab. Daftarnya diambil dari dua sumber:

- `BERKAS_KODE` di `buat_paket_colab.py:44-48`:

  ```python
  44  BERKAS_KODE = {
  45      "kode/latih_indobert_colab.py": FOLDER_INI / "latih_indobert_colab.py",
  46      "kode/alat_indobert.py": FOLDER_INI / "alat_indobert.py",
  47      "kode/metrik.py": FOLDER_AI / "metrik.py",
  48      "kode/prapemrosesan.py": FOLDER_AI / "prapemrosesan.py",
  ```

- kunci `kode` di `manifest_fase1.json` (dalam `paket_fase1.zip`) dan `manifest_fase2.json` (dalam `paket_fase2.zip`). Keduanya berisi empat berkas yang sama: `kode/alat_indobert.py`, `kode/latih_indobert_colab.py`, `kode/metrik.py`, dan `kode/prapemrosesan.py`.

Karena itu `ukur_kecepatan_cpu.py` boleh diubah tanpa membatalkan run di Colab. `alat_indobert.py` termasuk dalam manifest, jadi berkas itu tidak diubah. Fungsinya, `alat.subset_berstrata` dan `alat.persentil`, hanya dipanggil.

### Perubahan di `ukur_kecepatan_cpu.py`

- **`pilih_masukan(teks, label, baris, benih=alat.BENIH)`** (baru). Fungsi ini memanggil `alat.subset_berstrata`, sehingga jatah tiap label sebanding dengan sebarannya di data latih, dan baris dalam label dipilih acak dengan benih 17. Fungsi mengembalikan teks terpilih dan jumlah baris per label. Pemilihan ditolak jika jumlah teks dan label berbeda, atau jika baris latih kurang dari yang diminta.
- **`statistik_panjang_token(panjang, panjang_maks)`** (baru). Fungsi ini menghitung rata-rata, persentil 50/90/95, maks, dan persen yang terpotong. Aturannya sama dengan langkah 0 pelatihan: persentil cara peringkat terdekat (`alat.persentil`), dan teks dihitung terpotong jika panjangnya lebih dari panjang maksimum.
- **`periksa_syarat`** sekarang mengembalikan ringkasan masukan tanpa teks: `sumber`, `sha256_sumber`, `cara`, `benih`, `jumlah`, dan `sebaran_label`.
- **`jalankan`** sekarang mencatat empat hal tambahan di `kecepatan_cpu.json`:
  - `masukan.panjang_token`, dihitung dari `colab.tokenisasi` tanpa pemotongan, di luar bagian yang diukur waktunya;
  - `thread.torch_get_num_interop_threads`;
  - catatan baru tentang cara memilih masukan;
  - cetakan ringkasan masukan dan versi di layar.

  `thread.diminta`, `thread.torch_get_num_threads`, dan versi Python, torch, serta transformers sudah tercatat sebelumnya. Fungsi ini tetap `[BELUM DIJALANKAN LOKAL]`.
- Komentar pembuka diperbarui: venv sudah dipasang, cara memilih masukan, dan perintah dengan `HF_HUB_OFFLINE=1`.

### Perbandingan masukan lama dan baru

Pemeriksaan ini tidak mengukur kecepatan. Saya memanggil `pilih_masukan`, `statistik_panjang_token`, dan `colab.tokenisasi` dengan tokenizer dari `ai-service/keluaran/indobert/model/` (skrip sementara di luar repo, uid 1000, `HF_HUB_OFFLINE=1`). Yang dicetak hanya angka.

| Masukan | negatif | netral | positif | Rata-rata token | p50 | p90 | p95 | Maks | Terpotong pada 96 |
|---|---|---|---|---|---|---|---|---|---|
| Lama: 5.000 baris pertama | 2.662 | **0** | 2.338 | 22,99 | 15 | 51 | 68 | 295 | 1,80% |
| **Baru: acak berstratifikasi, benih 17** | 1.829 | 1.704 | 1.467 | 21,50 | 14 | 48 | 65 | 172 | 1,34% |
| Seluruh data latih (16.652 baris) | 6.092 | 5.676 | 4.884 | 22,08 | 14 | 51 | 68 | 295 | 1,48% |

Ada tiga hal yang terlihat dari tabel:

- Untuk seluruh data latih, angka dari fungsi baru **sama** dengan `hasil/fase1/langkah0_indobert-base-p1.json` (p50 14, p90 51, p95 68, maks 295, terpotong 1,483%). Jadi aturan hitungnya cocok dengan pelatihan.
- Sebaran label masukan baru sebanding dengan data latih.
- Panjang token masukan baru sedikit lebih pendek di ujung sebaran daripada seluruh data latih: p90 48 dibanding 51, p95 65 dibanding 68, dan rata-rata 21,50 dibanding 22,08. Ini variasi pengambilan sampel dengan benih 17. Akibatnya waktu proses bisa sedikit lebih cepat daripada untuk campuran ulasan seluruh data latih. Cara memilih dan benihnya ditetapkan pemilik repo, jadi tidak diubah.

### Tes baru di `ai-service/test/test_ukur_kecepatan_cpu.py`

Semua tes ini berjalan tanpa torch.

- `UjiPilihMasukan` (6 tes): sebaran label sebanding (60/30/10 menjadi 30/15/5), bukan baris awal berkas, sama dengan `alat.subset_berstrata(label, n, alat.BENIH)`, hasil selalu sama, baris kurang ditolak, dan jumlah teks berbeda dengan jumlah label ditolak.
- `UjiStatistikPanjangToken` (3 tes): angka statistik untuk contoh kecil, panjang yang sama dengan batas tidak dihitung terpotong, dan daftar kosong ditolak.
- `UjiRingkasanMasukan` (2 tes): `periksa_syarat` mengembalikan sebaran 10/10/10 dari data karangan, sumber, benih, dan SHA-256 tanpa mengimpor torch, dan ringkasannya tidak memuat teks.

Tes ditulis lebih dulu, dan kegagalannya sudah dilihat: `ImportError: cannot import name 'pilih_masukan'`. Setelah kode diubah, ke-17 tes di berkas itu lulus.

### `HF_HUB_OFFLINE=1`

Kutipan berikut berasal dari pustaka yang terpasang di `ai-service/.venv-indobert/lib/python3.12/site-packages/`, yaitu huggingface_hub 1.33.0 dan transformers 5.24.1.

**Variabel lingkungan dibaca huggingface_hub** (`huggingface_hub/constants.py`):

```python
194  HF_HUB_OFFLINE = _is_true(os.environ.get("HF_HUB_OFFLINE") or os.environ.get("TRANSFORMERS_OFFLINE"))
197  def is_offline_mode() -> bool:
213      return HF_HUB_OFFLINE
```

**Setiap permintaan HTTP ke Hub ditolak di klien HTTP-nya** (`huggingface_hub/utils/_http.py`). Klien bawaan memasang kait ini pada setiap permintaan (baris 336, `event_hooks={"request": [hf_request_event_hook]}`):

```python
273  def hf_request_event_hook(request: httpx.Request) -> None:
...
283      if constants.is_offline_mode():
284          raise OfflineModeIsEnabled(
285              f"Cannot reach {request.url}: offline mode is enabled. ..."
```

**transformers memaksa `local_files_only`** dalam mode luring:

- `transformers/utils/hub.py:453-455`, di `cached_files`, yang dipakai untuk config, bobot, dan berkas tokenizer:

  ```python
  453      if is_offline_mode() and not local_files_only:
  454          logger.info("Offline mode: forcing local_files_only=True")
  455          local_files_only = True
  ```

- `transformers/modeling_utils.py:4189-4190`, dengan isi yang sama, di `from_pretrained` model.

**Untuk folder lokal, berkas diambil langsung dari folder** (`transformers/utils/hub.py:465-479`). Jika jalurnya folder, berkas diambil dari sana, lalu fungsi berhenti sebelum bagian yang menghubungi Hub:

```python
465          if os.path.isdir(path_or_repo_id):
466              resolved_file = os.path.join(path_or_repo_id, filename)
...
478      if os.path.isdir(path_or_repo_id):
479          return existing_files if existing_files else None
```

Tokenizer juga memeriksa `is_local = os.path.isdir(...)` (`tokenization_utils_base.py:1641`). Untuk folder lokal, templat chat dicari di folder (baris 1701-1705). Daftar berkas Hub (`hf_api().list_repo_files`) hanya diminta jika `not is_local and not local_files_only` (baris 1719-1721).

**Konversi safetensors di latar** hanya bisa berjalan jika `not is_offline_mode()` (`modeling_utils.py:661-662`). Bagian itu pun hanya ada di jalur unduhan dari Hub, bukan jalur folder lokal (`is_local`, baris 571-573).

**Akses jaringan langsung di luar huggingface_hub.** Di seluruh paket transformers, satu-satunya berkas yang mengimpor `requests`, `httpx`, atau `urllib.request` secara langsung adalah `integrations/integration_utils.py`. Berkas itu berisi integrasi pemantauan pelatihan, bukan pemuatan model.

**Uji langsung dengan soket dijaga.** `socket.connect`, `connect_ex`, `getaddrinfo`, dan `create_connection` diganti dengan fungsi yang mencatat lalu menggagalkan setiap percobaan. Setelah itu `AutoTokenizer.from_pretrained` dan `AutoModelForSequenceClassification.from_pretrained` dipanggil pada `ai-service/keluaran/indobert/model`, sebagai uid 1000:

| Lingkungan | `is_offline_mode()` | Hasil | Percobaan jaringan |
|---|---|---|---|
| `HF_HUB_OFFLINE=1` | `True` | `BertTokenizer`, `BertForSequenceClassification`, label `{0: 'negatif', 1: 'netral', 2: 'positif'}` | **0** |
| Tanpa `HF_HUB_OFFLINE` | `False` | sama | **0** |

Thread lain yang hidup hanya `tqdm._monitor.TMonitor`, yaitu pemantau batang progres, bukan `Thread-auto_conversion`.

Kesimpulannya ada tiga:

- Untuk folder lokal, transformers 5.24.1 tidak mencoba jaringan, bahkan tanpa variabel itu (setidaknya pada uji ini).
- `HF_HUB_OFFLINE=1` adalah pengaman tambahan yang cukup untuk semua akses ke Hub, karena semua akses Hub lewat klien huggingface_hub yang menolak permintaan dalam mode luring.
- Pengaman ini tidak mencakup kode yang membuka koneksi sendiri di luar huggingface_hub. Kode seperti itu tidak ditemukan di jalur pemuatan, dan uji soket tidak mencatat percobaan apa pun.

## 2. Venv CPU

Semua perintah dijalankan dari folder root project sebagai uid 1000, lewat `runuser -u ilhamfirmansyah -- env -i HOME=/home/ilhamfirmansyah PATH=/usr/bin:/bin LANG=C.UTF-8 ...`. Lingkungan bersih ini mencegah pengaturan milik root ikut terbawa. uid 1000 tidak punya berkas pengaturan pip, dan `pip config list` kosong.

**Batas versi dari Colab.** `ai-service/keluaran/indobert/konstrain_colab.txt` dibuat dari `hasil/pip_freeze_colab.txt`. Isinya 700 pin `nama==versi`. Ada lima baris yang dibuang:

- `en_core_web_sm`, `google-colab`, dan `jupyter_kernel_gateway`, karena bukan pin biasa;
- `torch==2.14.1+cu130` dan `triton==3.8.0`, karena khusus build CUDA.

**Langkah 1: venv dan torch dari indeks CPU PyTorch saja.**

```
/usr/bin/python3 -m venv ai-service/.venv-indobert
  -> Python 3.12.3, pip 24.0
ai-service/.venv-indobert/bin/python -m pip install --no-cache-dir --disable-pip-version-check --progress-bar off \
  --only-binary :all: --no-deps --index-url https://download.pytorch.org/whl/cpu "torch==2.14.1+cpu"
  -> Looking in indexes: https://download.pytorch.org/whl/cpu
  -> Downloading .../torch-2.14.1%2Bcpu-cp312-cp312-manylinux_2_28_x86_64.whl (196.3 MB)
  -> Successfully installed torch-2.14.1+cpu
```

**Langkah 2: paket lain dari PyPI saja**, dibatasi versi Colab. `--extra-index-url` tidak dipakai.

```
ai-service/.venv-indobert/bin/python -m pip install --no-cache-dir --disable-pip-version-check --progress-bar off \
  --only-binary :all: --index-url https://pypi.org/simple -c ai-service/keluaran/indobert/konstrain_colab.txt \
  "torch==2.14.1+cpu" "transformers==5.24.1" "tokenizers==0.23.3" "safetensors==0.8.0" "huggingface_hub==1.33.0" \
  "numpy==2.4.6" "scikit-learn==1.6.1" "scipy==1.16.3"
  -> Requirement already satisfied: torch==2.14.1+cpu ... (2.14.1+cpu)
  -> Successfully installed MarkupSafe-3.0.4 annotated-doc-0.0.7 ... scikit-learn-1.6.1 scipy-1.16.3 ...
     tokenizers-0.23.3 tqdm-4.67.3 transformers-5.24.1 typer-0.29.4 typing-extensions-4.16.0 typing-inspection-0.4.5
ai-service/.venv-indobert/bin/python -m pip check
  -> No broken requirements found.
```

Penjelasan langkah 2:

- `torch==2.14.1+cpu` disebut lagi supaya resolver ikut memeriksa dependensi torch. PyPI tidak punya build `+cpu`, jadi yang dipakai adalah torch yang sudah terpasang.
- `--only-binary :all:` mencegah paket dibangun dari kode sumber.
- Resolver tidak menemukan konflik, jadi tidak ada versi yang dilonggarkan.
- Log lengkapnya ada di `ai-service/keluaran/indobert/log_pasang_venv_cpu.txt`.
- Yang diunduh 43 wheel, totalnya 302,4 MB menurut log. Laporan 024 memperkirakan ± 302,5 MB.

**Hasil.** Tiga pemeriksaan sesudah pemasangan:

- `pip freeze` disimpan ke `ai-service/keluaran/indobert/pip_freeze_cpu.txt` (43 paket). Dibandingkan dengan freeze Colab, semua versi sama kecuali tanda build torch (`2.14.1+cpu` dan `2.14.1+cu130`). Tidak ada paket yang tidak ada di Colab.
- Satu baris versi:

  ```
  $ ai-service/.venv-indobert/bin/python -c "import torch, transformers, sklearn; print(torch.__version__, torch.cuda.is_available(), transformers.__version__, sklearn.__version__)"
  2.14.1+cpu False 5.24.1 1.6.1
  ```

- Berkas di `ai-service/.venv-indobert/` yang bukan milik uid 1000: 0. Ukurannya (`du -sh`) 1,4 GB, di batas atas perkiraan laporan 024 (1,2–1,4 GB).

**Daftar paket di repo.** `ai-service/indobert/kebutuhan_cpu.txt` berisi ke-43 pin dari `pip_freeze_cpu.txt`, ditambah komentar tentang cara memasang dua langkah di atas. Daftar itu sudah dicek sesuai dengan venv lewat `pip install --dry-run --no-index -r ai-service/indobert/kebutuhan_cpu.txt`: 43 baris "Requirement already satisfied", tanpa unduhan, dan kode keluar 0. Pemasangan baru dari berkas itu di venv kosong **belum dijalankan**.

## 3. Perintah pengukuran

Argumen skrip sudah dicek di `main()`:

- `--model` bawaan `ai-service/keluaran/indobert/model`;
- `--data` bawaan `data/olahan/siap`;
- `--keluaran` bawaan `ai-service/keluaran/indobert`;
- `--batch` bawaan 16, 32, dan 64;
- `--thread` bawaan `os.cpu_count()`, yaitu 4 di laptop ini;
- `--ulangan` bawaan 3.

Bawaannya sudah benar, jadi hanya `--thread` yang perlu diberikan. `kecepatan_cpu.json` ditimpa setiap kali skrip dijalankan (baris 233), dan tidak ada kode lain yang membacanya, jadi namanya aman diganti setelah setiap pengukuran.

Jalankan dari folder root project sebagai pengguna biasa (bukan `sudo`), dengan aplikasi lain ditutup:

```bash
HF_HUB_OFFLINE=1 ai-service/.venv-indobert/bin/python ai-service/indobert/ukur_kecepatan_cpu.py
mv ai-service/keluaran/indobert/kecepatan_cpu.json ai-service/keluaran/indobert/kecepatan_cpu_thread_bawaan.json

HF_HUB_OFFLINE=1 ai-service/.venv-indobert/bin/python ai-service/indobert/ukur_kecepatan_cpu.py --thread 2
mv ai-service/keluaran/indobert/kecepatan_cpu.json ai-service/keluaran/indobert/kecepatan_cpu_thread2.json
```

Lama pengukuran belum diketahui, karena skrip ini belum pernah dijalankan.

## 4. `perbandingan_akhir.json` memakai benih median

Kutipan dari `ai-service/indobert/evaluasi_indobert.py`, yang tidak diubah:

```python
380    benih_m = keputusan["benih_median"]
...
386    per_benih = {}
387    for benih, peluang in peluang_indobert.items():
388        tebak = alat.tebakan(peluang["uji"])
389        per_benih[str(benih)] = metrik_klasifikasi(label, tebak)
390        per_benih[str(benih)]["interval_95_macro_f1"] = list(bootstrap_macro_f1(label, tebak, LABEL, ulangan, alat.BENIH))
...
396        "indobert": {"benih_median": benih_m, "per_benih": per_benih},
397        "baseline": metrik_b,
398        "selisih_indobert_kurang_baseline": bootstrap_selisih(
399            label, tebak_b, alat.tebakan(peluang_indobert[benih_m]["uji"]), LABEL, ulangan, alat.BENIH
400        ),
```

Untuk lintas domain, metrik dan selisih IndoBERT juga dari benih median, sedangkan benih lain hanya macro-F1:

```python
407        m_i, t_i, p_i = _nilai_lintas(label, peluang_indobert[benih_m][nama], ulangan)
411            "indobert": m_i,
412            "indobert_per_benih_macro_f1": {
...
420            "selisih_ketat": bootstrap_selisih(label, t_b, t_i, DUA_KELAS, ulangan, alat.BENIH),
421            "selisih_paksa_dua_kelas": bootstrap_selisih(label, p_b, p_i, DUA_KELAS, ulangan, alat.BENIH),
```

Ringkasan yang dicetak juga mengambil benih median:

```python
467            mi = u["indobert"]["per_benih"][str(u["indobert"]["benih_median"])]
```

Catatan berkasnya (baris 427): "Hasil uji dan lintas domain hanya dilaporkan. Keputusan backend sudah ditetapkan dari validasi (keputusan_validasi.json)."

**Tidak ada rata-rata atau benih terbaik.** Satu-satunya `max(...)` di berkas itu ada di `pilih` (baris 129 dan 167, fase 1, validasi). `sorted` di baris 217 memilih benih median dari skor validasi. Tidak ada yang dihitung dari skor uji. Jadi keadaannya sesuai dengan yang Anda nyatakan, dan pekerjaan tidak dihentikan.

Satu hal kecil: di `per_benih`, benih 17 dan 19 dicatat dengan metrik dan interval yang sama lengkapnya dengan benih 18. `perbandingan_akhir.json` tidak punya kunci khusus bernama "utama". Angka utama ditunjuk lewat `uji.indobert.benih_median`.

## 5. Laporan 024

Bagian "Aturan sebelum data uji dibuka" ditambahkan sebelum "Keterbatasan". Isinya empat aturan dari pemilik repo:

- (a) angka utama uji adalah benih 18;
- (b) syarat CPU dinilai pada pengaturan thread backend, dengan aturan ±15%;
- (c) skor uji tidak mengubah keputusan;
- (d) pengukuran dilakukan di WSL2 pada laptop pengembangan.

Ada dua tambahan dari saya:

- rentang ±15% dihitung dari ambang di `keputusan_validasi.json`: 510–690 detik dan 2.611,2–3.532,8 MB;
- catatan bahwa pengaturan thread backend belum ditetapkan, karena backend belum dibuat.

Saya menafsirkan "hasil dalam ±15% dari ambang" sebagai salah satu dari waktu atau RAM. Bagian lain laporan 024 tidak diubah (`git diff`: 13 baris ditambah, 0 dihapus).

## 6. README

- **`README.md` root, baris 199 (AI: IndoBERT):** fase 1 dan fase 2 selesai di Colab, IndoBERT lolos aturan validasi, serta pengukuran CPU dan pembukaan data uji belum dijalankan. Tidak ada angka hasil uji.
- **`ai-service/README.md`:**
  - baris 3 memuat kalimat status yang sama ("uji asap ... pelatihan penuhnya belum dijalankan"), jadi ikut diganti;
  - butir di baris 8 ("Yang belum dikerjakan") diganti menjadi pengukuran CPU dan perbandingan akhir di data uji;
  - **baris 23 juga diubah, di luar permintaan butir 6.** Baris itu menulis `.venv-indobert/` "**Belum dibuat**; menunggu persetujuan", yang sudah tidak benar setelah butir 2. Sekarang tertulis "Sudah dipasang (laporan 025)", dan baris itu menunjuk ke `indobert/kebutuhan_cpu.txt`.

Karena isi foldernya berubah, README lain ikut diperbarui sesuai aturan proyek:

- `ai-service/indobert/README.md`: kalimat Status tentang torch di laptop, baris tabel `ukur_kecepatan_cpu.py`, baris baru `kebutuhan_cpu.txt`, langkah 7 dengan perintah pengukuran, dan tabel isi `keluaran/indobert/`;
- `ai-service/test/README.md`: baris `test_ukur_kecepatan_cpu.py`;
- komentar `.gitignore` baris 18: "belum dipasang" menjadi "dipasang di laporan 025".

## Berkas yang dibuat atau diubah

| Berkas | Perubahan |
|---|---|
| `ai-service/indobert/ukur_kecepatan_cpu.py` | Masukan acak berstratifikasi, ringkasan masukan dan statistik panjang token, thread antar-operasi, dan komentar pembuka |
| `ai-service/test/test_ukur_kecepatan_cpu.py` | 11 tes baru dan komentar pembuka |
| `ai-service/indobert/kebutuhan_cpu.txt` | Baru: 43 pin venv CPU dan cara memasang |
| `ai-service/indobert/README.md`, `ai-service/test/README.md` | Lihat bagian 6 |
| `README.md`, `ai-service/README.md` | Status IndoBERT (dan baris 23 `ai-service/README.md`) |
| `docs/laporan/024-hasil-pelatihan-indobert.md` | Bagian "Aturan sebelum data uji dibuka" |
| `docs/laporan/025-venv-cpu-dan-masukan-pengukuran.md` | Baru (laporan ini) |
| `.gitignore` | Komentar baris 18 |

Di luar Git (`ai-service/.venv-indobert/` dan `ai-service/keluaran/` diabaikan):

- `ai-service/.venv-indobert/`;
- `ai-service/keluaran/indobert/konstrain_colab.txt`;
- `ai-service/keluaran/indobert/log_pasang_venv_cpu.txt`;
- `ai-service/keluaran/indobert/pip_freeze_cpu.txt`.

Tidak diubah: `evaluasi_indobert.py`, `alat_indobert.py`, `latih_indobert_colab.py`, `metrik.py`, `prapemrosesan.py`, dan `buat_paket_colab.py`.

Semua berkas di repo, termasuk `__pycache__` dan `.git`, sekarang milik uid 1000. Ada 0 berkas dengan pemilik atau grup lain. Yang dikembalikan meliputi dua berkas `.pyc` milik root dari tes yang saya jalankan sebagai root, serta `.git/gk/config` dan dua berkas commit-graph di `.git/objects/info/commit-graphs/`.

## Cara menjalankan

Dari folder root project:

```
ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test
python3 -m unittest discover -s data/skrip
ai-service/.venv-indobert/bin/python -m pip check
```

Perintah pengukuran CPU ada di bagian 3.

## Hasil pengujian yang benar-benar dijalankan

| Perintah | Hasil |
|---|---|
| `ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test -p test_ukur_kecepatan_cpu.py`, sebelum kode diubah | Gagal: `ImportError: cannot import name 'pilih_masukan'` |
| Perintah yang sama, sesudah kode diubah | `Ran 17 tests` … `OK` |
| `ai-service/.venv/bin/python -W error -m unittest discover -s ai-service/test`, sebagai uid 1000 | `Ran 156 tests` … `OK` |
| `python3 -m unittest discover -s data/skrip`, sebagai uid 1000 | `Ran 46 tests` … `OK` |
| Pemasangan venv dan `pip check` | `No broken requirements found.` |
| Satu baris versi | `2.14.1+cpu False 5.24.1 1.6.1` |
| `pip install --dry-run --no-index -r ai-service/indobert/kebutuhan_cpu.txt` | 43 baris "already satisfied", kode keluar 0 |
| Memuat tokenizer dan model dengan soket dijaga, dengan dan tanpa `HF_HUB_OFFLINE=1` | Keduanya dimuat, 0 percobaan jaringan |
| Statistik masukan lama dan baru dengan tokenizer asli | Tabel di bagian 1. Statistik seluruh data latih sama dengan langkah 0 fase 1 |
| `git check-ignore -v ai-service/.venv-indobert/x` | `.gitignore:19:/ai-service/.venv-indobert/` |

Yang **tidak** dijalankan:

- `ukur_kecepatan_cpu.py`, baik `main` maupun `jalankan`. Jadi bagian `jalankan` yang baru, yaitu statistik panjang token di `kecepatan_cpu.json`, `torch_get_num_interop_threads`, dan cetakan di layar, belum pernah berjalan dengan model.
- `evaluasi_indobert.py uji`.
- Pemasangan baru dari `kebutuhan_cpu.txt` di venv kosong.

## Kendala

- Masukan baru sedikit lebih pendek di ujung sebaran daripada seluruh data latih (bagian 1). Waktu proses bisa sedikit lebih optimistis. Cara memilih dan benihnya tidak diubah.
- Pengaturan thread backend yang menjadi acuan syarat CPU sudah ditetapkan pemilik repo, yaitu **2 thread** (`--thread 2`), sebelum pengukuran dijalankan (laporan 024, aturan (b)). Pengukuran dengan thread bawaan hanya dilaporkan sebagai informasi.
- Uji soket hanya membuktikan bahwa jalannya pemuatan kali ini tidak mencoba jaringan. Kutipan kode menunjukkan alasannya, tetapi tidak mencakup setiap kemungkinan jalur kode di pustaka.

## Langkah berikutnya

1. Pengaturan thread backend sudah ditetapkan: **2 thread** (`--thread 2`), sebelum pengukuran dijalankan (laporan 024, aturan (b)). Hasil pengukuran acuannya ada di laporan 026.
2. Jalankan kedua perintah pengukuran di bagian 3, lalu kirim kedua berkas `kecepatan_cpu_*.json` atau keluaran layarnya. Jika salah satu hasil berada dalam rentang ±15%, ulangi sekali.
3. Pastikan lisensi Multilabel dan kamus IndoCollex (syarat 4).
4. Setelah itu, dan hanya sekali, jalankan `evaluasi_indobert.py uji` dan laporkan angka benih 18 sebagai angka utama.
