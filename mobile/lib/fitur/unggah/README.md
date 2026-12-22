# Fitur Unggah

Fitur ini mengurus jalan sebuah file CSV dari HP pengguna sampai menjadi analisis. Ada dua halaman:

| Halaman | Isinya | Dibuka dari |
|---|---|---|
| Unggah Dataset | Nama analisis, nama aplikasi, dan file CSV, lalu tombol Mulai Analisis | Tombol **Analisis Baru** di Beranda dan Daftar Analisis |
| Status Proses | Langkah File diterima, Menunggu atau Diproses, dan Selesai atau Gagal | Otomatis setelah file terkirim, atau dari kartu analisis yang belum selesai |

Kedua halaman ini tidak ada di folder desain. Bentuknya mengikuti rencana di `docs/laporan/013-rencana-unggah-dan-filter-topik.md` dan memakai komponen yang sama dengan halaman lain, misalnya `KolomIsian`, `KartuPutih`, dan `TombolUtama`.

## Pembagian kode

- [`model/`](model/README.md) membaca CSV, memeriksa file, memeriksa nama, dan membuka pemilih file milik Android.
- [`presenter/`](presenter/README.md) memutuskan kapan file diperiksa, kapan dikirim, dan kapan status ditanyakan lagi.
- [`tampilan/`](tampilan/README.md) menggambar kedua halaman dan berisi kontrak antara presenter dan halaman.

Pengiriman file sendiri (`unggah()`) dan pengambilan status (`ambilAnalisis()`) ada di [model analisis](../analisis/model/README.md), karena hasilnya adalah sebuah `Analisis`. Fitur ini hanya memakainya.

## Perjalanan sebuah file

```text
Pengguna menekan "Pilih file CSV"
  │
  ▼
Pemilih file Android  ──batal──>  file lama tetap dipakai
  │ file dipilih
  ▼
Pemeriksaan di aplikasi (di latar, tanpa internet)
  ├── ditolak ──> kotak file merah, alasan, dan petunjuk
  └── lolos   ──> ukuran, jumlah baris, dan kolom yang dikenali
  │
  ▼ tombol Mulai Analisis
Pemeriksaan nama ──salah──> pesan di bawah kolom isian
  │
  ▼
Kirim ke backend (POST /api/v1/datasets)
  ├── ditolak (422) ──> kotak file merah, isian tetap ada
  ├── gangguan       ──> pesan "File gagal dikirim..."
  └── diterima       ──> Status Proses
                            │ tanya status setiap 3 detik
                            ▼
                         Selesai ──> tombol Lihat Hasil
                         Gagal   ──> tombol Unggah Ulang
```

## Pemeriksaan dibagi dua

File diperiksa dua kali: sekali di aplikasi, sekali lagi di backend. Keduanya punya tugas berbeda.

**Aplikasi** memeriksa hal yang bisa dinilai dari file saja, tanpa bertanya ke server. Tujuannya agar pengguna langsung tahu salahnya, tanpa menunggu file besar terkirim dulu. Pemeriksaannya berurutan, dan berhenti di kesalahan pertama:

1. Akhiran `.csv`.
2. Ukuran paling besar 5 MB, yaitu 5.242.880 byte.
3. Pengodean UTF-8.
4. Tanda kutip yang dibuka juga ditutup.
5. Ada baris judul dengan kolom `ulasan`.
6. Ada 1 sampai 5.000 baris data.

**Backend** tetap memeriksa semuanya lagi. Alasannya, permintaan bisa saja tidak berasal dari aplikasi ini, misalnya dari orang yang memanggil API langsung. Server tidak boleh percaya begitu saja. Selain itu backend juga mengerjakan hal yang hanya bisa dilakukan di sana: membuang baris kosong dan duplikat, memeriksa rating dan tanggal, menolak file yang tidak menyisakan satu ulasan pun, lalu menjalankan AI.

Aturan lengkap membaca CSV ditulis di [`docs/contoh_csv/README.md`](../../../../docs/contoh_csv/README.md), dan menjadi acuan saat backend dibuat.

## Mencoba fitur ini

Selama backend belum ada, file yang diunggah diproses oleh tiruan di `analisis/model/unggahan_contoh.dart`. Statusnya Menunggu selama 2 detik, Diproses 4 detik, lalu Selesai. Sentimennya ditebak dari daftar kata sederhana, jadi hasilnya jauh dari AI sungguhan. Tiruan ini hanya untuk mencoba alurnya.

File contoh untuk dicoba ada di [`docs/contoh_csv/`](../../../../docs/contoh_csv/README.md), lengkap dengan cara memindahkannya ke HP dan hasil yang seharusnya muncul. Unggahan contoh hanya disimpan di memori, jadi hilang saat aplikasi ditutup.
