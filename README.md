<h1 align="center">
PROJECT AKHIR PEMROGRAMAN MOBILE (CIE 511) <br>
REVIEWINSIGHT
</h1>

<p align="center">
  Sistem Analisis Ulasan Aplikasi Mobile Berbahasa Indonesia Berbasis Sentimen dan Topik Keluhan.
</p>

---

<p align="center">

<img src="https://img.shields.io/badge/Flutter-Android-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
<img src="https://img.shields.io/badge/Dart-3.13-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
<img src="https://img.shields.io/badge/FastAPI-Backend-009688?style=for-the-badge&logo=fastapi&logoColor=white" />
<img src="https://img.shields.io/badge/GraphQL-API-E10098?style=for-the-badge&logo=graphql&logoColor=white" />
<img src="https://img.shields.io/badge/Laravel-Web-FF2D20?style=for-the-badge&logo=laravel&logoColor=white" />
<img src="https://img.shields.io/badge/Filament-Admin%20Panel-F59E0B?style=for-the-badge" />
<img src="https://img.shields.io/badge/MariaDB-Database-003545?style=for-the-badge&logo=mariadb&logoColor=white" />
<img src="https://img.shields.io/badge/Docker-Container-2496ED?style=for-the-badge&logo=docker&logoColor=white" />

</p>

<p align="center">

<img src="https://img.shields.io/github/last-commit/illhammf/reviewinsight?style=for-the-badge" />
<img src="https://img.shields.io/github/repo-size/illhammf/reviewinsight?style=for-the-badge" />

</p>

---

## Tentang Project

**ReviewInsight** membantu pengguna memahami kumpulan ulasan aplikasi mobile berbahasa Indonesia. Pengguna mengunggah file ulasan, lalu sistem menentukan sentimen setiap ulasan dan mengelompokkan ulasan negatif menjadi topik keluhan, misalnya masalah login atau performa.

Hasilnya dilihat melalui aplikasi Android. Web dipakai sebagai halaman perkenalan dan panel admin.

Project ini dikembangkan sebagai **tugas akhir mata kuliah Pemrograman Mobile (CIE 511)** pada Program Studi Teknik Informatika, Fakultas Ilmu Komputer, Universitas Esa Unggul.

> **Status:** masih dalam pengembangan. Saat ini yang sudah dapat dijalankan hanya aplikasi mobile: akun, Beranda, Daftar dan Detail Analisis, ulasan, topik, Unggah Dataset, Status Proses, dan Profil. Semuanya masih memakai layanan contoh di HP. Backend, AI, web, dan masuk dengan Google belum dikerjakan.

---

## Informasi Project

| Informasi | Keterangan |
|---|---|
| Nama project | ReviewInsight |
| Jenis project | Project Akhir Pemrograman Mobile |
| Kode mata kuliah | CIE 511 |
| Pengembang | Ilham Firmansyah |
| NIM | 20240801102 |
| Program Studi | Teknik Informatika |
| Fakultas | Fakultas Ilmu Komputer |
| Universitas | Universitas Esa Unggul |
| Dosen Pembimbing | Jefry Sunupurwa Asri, S.Kom., M.Kom. |
| Repository | [github.com/illhammf/reviewinsight](https://github.com/illhammf/reviewinsight) |

---

## Latar Belakang

Ulasan pengguna berisi pujian, kritik, saran, dan laporan masalah. Ketika jumlahnya banyak, membacanya satu per satu menjadi kurang praktis. Ulasan tentang masalah yang sama juga sering ditulis dengan kata yang berbeda, sehingga polanya sulit dikenali.

ReviewInsight mengolah ulasan tersebut dengan *Natural Language Processing* (NLP) agar isinya lebih mudah dipahami. Hasil AI tetap bisa keliru, jadi teks asli setiap ulasan selalu disediakan untuk diperiksa.

---

## Rancangan Tampilan

Gambar berikut adalah desain, bukan hasil akhir. Halaman yang sudah dibuat dapat dilihat di bagian [Perkembangan](#perkembangan).

<p align="center">
  <img src="docs/design/01-Splash%20Screen.png" width="180" alt="Splash" />
  <img src="docs/design/02-Onboarding%201%20%E2%80%93%20Analisis%20Ulasan%20dengan%20AI.png" width="180" alt="Onboarding 1" />
  <img src="docs/design/03-Onboarding%202%20%E2%80%93%20Temukan%20Topik%20Keluhan.png" width="180" alt="Onboarding 2" />
  <img src="docs/design/04-Onboarding%203%20%E2%80%93%20Akses%20di%20Mana%20Saja.png" width="180" alt="Onboarding 3" />
</p>
<p align="center">
  <img src="docs/design/07-Dashboard.png" width="180" alt="Dashboard" />
  <img src="docs/design/09-Detail%20Analisis%20%E2%80%93%20Ringkasan.png" width="180" alt="Ringkasan analisis" />
  <img src="docs/design/10-Detail%20Analisis%20%E2%80%93%20Sentimen.png" width="180" alt="Sentimen" />
  <img src="docs/design/11-Detail%20Analisis%20%E2%80%93%20Topik.png" width="180" alt="Topik keluhan" />
</p>

Desain lengkap ada di [docs/design](docs/design).

---

## Fitur yang Direncanakan

### Aplikasi Mobile

- Daftar, masuk, masuk dengan Google, dan atur ulang kata sandi.
- Mengunggah file ulasan berformat CSV.
- Melihat status proses analisis.
- Melihat ringkasan dan persentase sentimen positif, netral, dan negatif.
- Melihat topik keluhan beserta contoh ulasannya.
- Mencari dan memfilter ulasan.
- Membuka kembali atau menghapus analisis lama.
- Mengubah profil dan kata sandi.

### Web dan Panel Admin

- Halaman perkenalan dan unduhan APK.
- Pengelolaan pengguna, analisis, ulasan, dan nama topik oleh admin.

### Backend dan AI

- Pemeriksaan file sebelum dianalisis.
- Klasifikasi sentimen dan pengelompokan topik di latar belakang.
- REST API dan GraphQL API dalam satu backend.

---

## Pengguna Sistem

| Pengguna | Peran |
|---|---|
| Pengunjung | Melihat informasi aplikasi di web |
| Pengguna | Mengunggah ulasan dan melihat hasil analisis miliknya sendiri |
| Admin | Mengelola data melalui panel admin, dengan akun yang terpisah dari akun pengguna |

---

## Alur Analisis

1. Pengguna masuk ke aplikasi dan memilih **Analisis Baru**.
2. Pengguna mengisi nama analisis dan nama aplikasi, lalu memilih file CSV.
3. Sistem memeriksa file. File yang tidak sesuai ditolak beserta alasannya.
4. Analisis disimpan dengan status menunggu, kemudian diproses.
5. Sistem menentukan sentimen setiap ulasan.
6. Sistem mengelompokkan ulasan negatif menjadi topik keluhan.
7. Status berubah menjadi selesai atau gagal.
8. Pengguna membuka hasil analisis.

### Format File CSV

| Kolom | Wajib | Keterangan |
|---|---|---|
| `ulasan` | Ya | Teks ulasan |
| `rating` | Tidak | Angka 1 sampai 5 |
| `tanggal` | Tidak | Format `YYYY-MM-DD` |

File memakai pengodean UTF-8 dengan batas awal 5 MB dan 5.000 baris. Topik hanya dibentuk jika ada minimal 20 ulasan negatif, dan persentasenya dihitung dari ulasan negatif saja.

---

## Arsitektur

```text
Aplikasi Flutter ── REST dan GraphQL ──> Backend FastAPI + AI ──> MariaDB
                                                                    ^
Web Laravel + panel admin Filament ─────────────────────────────────┘
```

| Jalur | Dipakai untuk |
|---|---|
| REST API | Akun, unggah file, status, dan daftar ulasan |
| GraphQL API | Ringkasan, sentimen, dan topik |

Aplikasi mobile memakai pola **Model-View-Presenter (MVP)**. Penjelasannya ada di [README fitur](mobile/lib/fitur/README.md).

---

## Teknologi

| Komponen | Teknologi |
|---|---|
| Aplikasi mobile | Flutter dan Dart |
| Backend | FastAPI (Python) |
| API | REST dan GraphQL |
| AI | TF-IDF, Logistic Regression, IndoBERT, dan K-Means (rancangan awal) |
| Web | Laravel Blade |
| Panel admin | Filament |
| Database | MariaDB |
| Menjalankan layanan | Docker Compose |

---

## Perkembangan

| Bagian | Status |
|---|---|
| PRD, BRD, dan desain | Selesai |
| Mobile: tema, splash, dan onboarding | Selesai |
| Mobile: masuk, daftar, dan lupa kata sandi | Halaman selesai, masih memakai data contoh |
| Mobile: masuk dengan Google | Tombol sudah ada, fungsinya belum |
| Mobile: Beranda dan Daftar Analisis | Halaman selesai, masih memakai data contoh |
| Mobile: Profil, Edit Profil, Ubah Kata Sandi, Tentang Aplikasi, dan Keluar | Halaman selesai, masih memakai layanan contoh. Nama dan kata sandi yang diubah hilang saat aplikasi ditutup |
| Mobile: Detail Analisis (keempat tab), Detail Topik, dan menu Topik | Halaman selesai, masih memakai data contoh |
| Mobile: daftar ulasan (cari, filter sentimen dan topik, dimuat bertahap), Ulasan Topik, dan Detail Ulasan | Halaman selesai, masih memakai data contoh |
| Mobile: Unggah Dataset dan Status Proses | Halaman selesai. File diperiksa di HP, lalu diproses oleh tiruan backend di HP. Hasil sentimen dan topiknya tebakan dari daftar kata, bukan AI, dan hilang saat aplikasi ditutup |
| Nama, logo, onboarding, dan Tentang dari server | Belum dikerjakan. Teksnya sudah dikumpulkan di satu file |
| Data: profil dataset, berkas contoh unggahan, dan alur data latih | Profil 10 berkas di `data/mentah/` selesai, dan PRDECT-ID serta Edelweiss sudah diubah ke format unggahan. Alur data latih (`data/skrip/siapkan_data.py`) hanya membaca kolom teks dan label yang ditulis di `data/pengaturan_dataset.toml`. Lisensi sebagian dataset belum dipastikan, jadi dataset final belum dipilih |
| AI: baseline sentimen | TF-IDF + Logistic Regression sudah dilatih dan diuji sekali pada data Multilabel (macro-F1 uji 0,78) serta diuji lintas domain pada PRDECT-ID dan Edelweiss. Masih eksperimen: lisensi data Multilabel dan kamus IndoCollex belum terpastikan. Pengelompokan topik dan penggabungan ke backend belum dikerjakan. Lihat [laporan 020](docs/laporan/020-baseline-sentimen.md) |
| AI: IndoBERT | Fase 1 (9 run) dan fase 2 (3 benih) sudah selesai di Colab (Tesla T4), dan IndoBERT lolos aturan validasi ([laporan 024](docs/laporan/024-hasil-pelatihan-indobert.md)). Syarat CPU sudah diukur di laptop dengan 2 thread dan lolos ([laporan 026](docs/laporan/026-hasil-pengukuran-cpu.md)). Data uji sudah dibuka sekali, dan hasilnya ada di [laporan 027](docs/laporan/027-hasil-uji-indobert.md). Syarat lisensi **terpenuhi bersyarat** sesuai laporan 027: hanya untuk penggunaan akademik nonkomersial tanpa membagikan data atau bobot model, dan harus diklarifikasi sebelum rilis publik atau komersial. Menurut aturan keputusan, IndoBERT benih 18 menjadi model sentimen backend, tetapi backend belum dibuat. Lihat juga [laporan 022](docs/laporan/022-persiapan-indobert.md) |
| Backend dan API | Belum dikerjakan |
| Web perkenalan dan panel admin | Ditunda |
| Docker Compose dan deployment | Belum dikerjakan |

Catatan setiap tahap ada di [docs/laporan](docs/laporan). Contoh file CSV untuk mencoba unggah, beserta aturan membacanya untuk backend, ada di [docs/contoh_csv](docs/contoh_csv/README.md).

---

## Struktur Folder

| Folder | Isi |
|---|---|
| [`mobile/`](mobile) | Aplikasi Android dengan Flutter |
| [`docs/`](docs) | PRD, BRD, desain, dan laporan pengerjaan |
| [`data/`](data/README.md) | Skrip untuk memeriksa dataset ulasan, membuat berkas contoh unggahan, dan menyiapkan data latih. Dataset dan kamusnya sendiri tidak masuk Git |
| [`ai-service/`](ai-service/README.md) | Baseline analisis sentimen (TF-IDF + Logistic Regression): prapemrosesan, pelatihan, dan evaluasi; serta eksperimen IndoBERT di `ai-service/indobert/` (pelatihan di Google Colab; fase 1, fase 2, pengukuran CPU, dan uji sudah dijalankan). Model hasil latih, data paket, dan virtual environment-nya tidak masuk Git |

Folder backend dan web akan muncul di repository setelah mulai dikerjakan.

---

## Menjalankan Aplikasi Mobile

Pastikan Flutter dan Android SDK sudah terpasang, lalu sambungkan HP atau buka emulator.

```bash
git clone https://github.com/illhammf/reviewinsight.git
cd reviewinsight/mobile
flutter pub get
flutter run
```

Panduan lebih lengkap ada di [mobile/README.md](mobile/README.md).

---

## Batasan Sistem

- Ulasan tidak diambil otomatis dari Google Play Store.
- Aplikasi mobile hanya ditujukan untuk Android.
- Analisis hanya untuk ulasan berbahasa Indonesia.
- Hasil prediksi AI dapat keliru dan perlu diperiksa kembali.

---

## Catatan Keamanan

Repository ini tidak boleh memuat file `.env`, kata sandi database, token, kunci penanda tangan APK, atau data pribadi penulis ulasan.

---

## Pengembang

**Ilham Firmansyah**  
NIM: 20240801102  
Program Studi Teknik Informatika  
Fakultas Ilmu Komputer  
Universitas Esa Unggul

GitHub: [@illhammf](https://github.com/illhammf)

---

## Lisensi

Repository ini digunakan untuk kebutuhan akademik. Hak penggunaan dan pengembangan source code berada pada pengembang. Font Inter di dalam aplikasi memakai [SIL Open Font License](mobile/assets/font/OFL.txt).
