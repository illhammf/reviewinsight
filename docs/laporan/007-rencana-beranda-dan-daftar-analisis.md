# Laporan 007: Rencana Beranda dan Daftar Analisis

Tanggal: 12 Desember 2026

Status: **Menunggu persetujuan.** Belum ada kode yang ditulis.

## Yang dikerjakan

Menyusun rencana Mobile Tahap 3 berdasarkan PRD bagian 5.5, 6.1, 6.3, 7.3 sampai 7.5, 8, 10, dan 11, serta desain mobile 07 dan 08. Desain 09, 14, dan 16 dilihat sebagai pembanding.

## Alur halaman

```text
Masuk ──> Halaman utama dengan menu bawah
          ├── Beranda ──> Analisis Baru*, Detail Analisis*
          ├── Analisis ─> Analisis Baru*, Detail Analisis*, hapus
          ├── Topik*
          └── Profil* ──(Keluar)──> Masuk

* penanda sementara
```

- Profil sementara menampilkan nama, email, dan tombol Keluar. Letaknya sesuai PRD 6.1 dan desain 14.
- Topik juga dibuat sebagai penanda, karena menunya ada di PRD dan desain.
- Tombol kembali di HP membuka Beranda lebih dulu. Dari Beranda, tombol itu menutup aplikasi.

## Perbedaan PRD dan desain

### Beranda (desain 07)

| Hal | PRD | Desain | Usulan |
|---|---|---|---|
| Sumber angka | Ringkasan analisis **terbaru** (6.1) | "Berikut ringkasan analisis Anda", bisa dikira gabungan semua analisis | Ikuti PRD. Tulisannya menjadi "Ringkasan dari Ulasan Gojek" |
| Analisis terbaru belum selesai | Ada status menunggu, diproses, dan gagal (6.3) | Tidak digambarkan | Angka dan kartu "Analisis Terbaru" memakai analisis **selesai** yang terbaru. Di bawahnya ada baris "2 analisis belum selesai" yang membuka tab Analisis |
| Isi kartu sentimen | Jumlah **dan** persentase (7.3) | Hanya persentase | Tambahkan jumlah kecil di bawah persentase, misalnya "775 ulasan" |
| Keterbatasan AI | Pengguna diberi keterangan (9) | Tidak ada | Tambahkan tulisan kecil "Hasil prediksi AI dapat keliru." |

### Daftar Analisis (desain 08)

| Hal | PRD | Desain | Usulan |
|---|---|---|---|
| Status | Menunggu, diproses, selesai, gagal (6.3) | Tidak ada | Tambahkan label status di kartu, dengan warna mengikuti desain web 16 |
| Alasan gagal | Ditampilkan kepada pengguna (8 dan 10) | Tidak ada | Tampilkan alasannya di kartu yang gagal |
| Hapus analisis | Ada (7.5) | Tidak ada tombolnya | Ganti panah kanan dengan tombol titik tiga berisi "Hapus". Seluruh kartu tetap bisa ditekan untuk membuka detail |
| Nama aplikasi | Disimpan terpisah dari nama analisis (6.3 dan 8) | Tidak terlihat | Tampilkan di baris keterangan: "Gojek • 1.250 ulasan • 20 Jun 2025" |
| Pencarian | Hanya disebut untuk ulasan (7.5) | Ada "Cari analisis..." | Ikuti desain. Pencarian memeriksa nama analisis dan nama aplikasi |
| Tombol Analisis Baru | Hanya disebut di Beranda (6.1) | Ada juga di daftar | Ikuti desain |
| Urutan | Tidak disebut | Terbaru di atas | Ikuti desain |

### Keduanya

| Hal | PRD | Desain | Usulan |
|---|---|---|---|
| Memuat, kosong, dan gagal | Wajib ada (10) | Tidak digambar | Dibuat dengan gaya yang sama. Isinya ada di bagian berikutnya |
| Tanggal analisis | Tidak ada di tabel `analisis` (8) | Selalu tampil | Ikuti desain. Backend nanti perlu kolom `dibuat_pada` |
| Jumlah ulasan sebelum selesai | Tidak disebut | Selalu tampil | Hanya tampil setelah selesai, seperti desain web 16 |
| Logo aplikasi | Tidak ada datanya | Desain 07 memakai logo ReviewInsight, desain 09 memakai logo Gojek | Selalu pakai logo ReviewInsight. Logo aplikasi lain adalah merek dagang dan datanya tidak tersedia |

Menu bawah di PRD dan desain sudah sama: Beranda, Analisis, Topik, dan Profil.

Catatan untuk tahap lain: desain 11 menghitung topik dari semua ulasan, sedangkan PRD 7.4 hanya dari ulasan negatif. Desain web 16 juga memakai angka Shopee yang berbeda dari desain 08. Yang dipakai di sini adalah angka desain 08.

## Empat keadaan

| Keadaan | Beranda | Daftar Analisis |
|---|---|---|
| Memuat | Putaran di tengah | Putaran di tengah |
| Kosong | "Belum ada analisis", penjelasan singkat, dan tombol Analisis Baru | Sama, tanpa kolom cari |
| Gagal | "Data tidak dapat dimuat. Periksa internet Anda." dan tombol Coba lagi | Sama |
| Ada data | Empat kartu angka dan Analisis Terbaru | Kolom cari dan daftar kartu |

Keadaan khusus:

- **Belum ada yang selesai.** Beranda tidak menampilkan angka 0%. Tulisannya "Belum ada analisis yang selesai."
- **Pencarian tidak menemukan apa pun.** Tulisannya "Tidak ada analisis yang cocok." Ini dibedakan dari keadaan kosong.
- **Memuat ulang.** Daftar dapat ditarik ke bawah, dan dimuat ulang setiap tabnya dibuka. Data lama tetap terlihat selama menunggu. Jika gagal, data lama tidak hilang dan muncul pesan singkat.

## Hapus analisis

1. Pengguna menekan titik tiga, lalu **Hapus**.
2. Muncul konfirmasi: "Hapus Ulasan Gojek? Hasil analisis dan ulasannya akan dihapus permanen." Pilihannya **Batal** dan **Hapus**.
3. Selama proses, kartu itu tidak bisa ditekan.
4. Jika berhasil, kartu hilang dan muncul "Analisis dihapus." Angka di Beranda ikut berubah.
5. Jika gagal, kartu tetap ada dan muncul "Analisis gagal dihapus. Coba lagi."

Semua status boleh dihapus, karena PRD tidak membatasinya. Backend nanti harus menghentikan analisis yang sedang diproses sebelum menghapusnya.

## Susunan kode

```text
lib/aplikasi/
  kerangka_utama.dart            menu bawah dan keempat tab
lib/inti/
  format.dart                    "1.250" dan "20 Jun 2025"
  keadaan_halaman.dart           tampilan memuat, kosong, dan gagal
  halaman_sementara.dart         penanda untuk unggah, detail, dan topik
lib/fitur/analisis/
  model/
    analisis.dart                data satu analisis, status, dan hasil sentimen
    layanan_analisis.dart        antarmuka: ambilDaftar dan hapus
    layanan_analisis_contoh.dart data contoh, nanti diganti API
  presenter/                     daftar, cari, dan hapus
  tampilan/                      halaman daftar, kartu, label status, kontrak
lib/fitur/beranda/
  presenter/                     memilih analisis untuk ringkasan
  tampilan/                      halaman Beranda dan kartu angka
lib/fitur/profil/
  presenter/                     Keluar, dipindahkan dari Beranda
  tampilan/                      halaman sementara
```

Rute baru: `unggah` dan `detailAnalisis`. `Rute.beranda` tetap dipakai, tetapi sekarang membuka halaman utama.

Tidak ada package baru. Format angka dan tanggal cukup ditulis dalam fungsi kecil.

## Data milik pengguna sendiri

`LayananAnalisis` tidak menerima email atau nomor pengguna. Layananlah yang mengetahui siapa yang sedang masuk, sehingga halaman tidak bisa meminta data milik orang lain. Saat memakai API, tanda pengenalnya adalah token.

- `LayananAkunContoh` ditambah catatan pengguna yang sedang masuk. Catatan itu dihapus saat Keluar.
- `LayananAnalisisContoh` hanya mengembalikan analisis milik pengguna tersebut.
- Menghapus analisis milik orang lain ditolak dengan jawaban yang sama seperti analisis yang tidak ada.

Ini baru meniru aturannya. Perlindungan yang sebenarnya tetap harus dibuat di backend (PRD 11 nomor 6).

## Data contoh

| Akun | Yang terlihat |
|---|---|
| `demo@contoh.com` | Enam analisis dengan semua status |
| `gagal@contoh.com` | Pemuatan pertama gagal, lalu **Coba lagi** berhasil dan menampilkan satu analisis |
| Akun yang baru didaftarkan | Keadaan kosong |

Kata sandi kedua akun contoh adalah `demo12345`. Akun `gagal@contoh.com` dibuat agar keadaan gagal bisa dicoba di HP tanpa mengubah kode.

Analisis milik akun demo:

| Nama | Aplikasi | Tanggal | Status | Ulasan | Positif | Netral | Negatif |
|---|---|---|---|---|---|---|---|
| Ulasan BRImo | BRImo | 22 Jun 2025 | Menunggu | - | - | - | - |
| Ulasan DANA | DANA | 21 Jun 2025 | Diproses | - | - | - | - |
| Ulasan Gojek | Gojek | 20 Jun 2025 | Selesai | 1.250 | 775 (62%) | 150 (12%) | 325 (26%) |
| Ulasan Shopee | Shopee | 18 Jun 2025 | Selesai | 2.000 | 1.100 (55%) | 300 (15%) | 600 (30%) |
| Ulasan Tokopedia | Tokopedia | 17 Jun 2025 | Gagal | - | - | - | - |
| Ulasan Traveloka | Traveloka | 15 Jun 2025 | Selesai | 650 | 403 (62%) | 117 (18%) | 130 (20%) |

Analisis milik akun `gagal@contoh.com` adalah Ulasan Blibli: 10 Jun 2025, selesai, 500 ulasan, yaitu 300 positif (60%), 75 netral (15%), dan 125 negatif (25%).

Aturan yang dijaga:

- Total ulasan dihitung dari positif + netral + negatif, bukan ditulis terpisah. Keduanya tidak mungkin berbeda (PRD 11 nomor 4).
- Persentase dibulatkan sedemikian rupa sehingga jumlahnya selalu 100%.
- Semua analisis berada di bawah batas 5.000 ulasan (PRD 7.2).
- Analisis yang selesai punya minimal 20 ulasan negatif, sehingga topiknya bisa dibuat pada tahap berikutnya (PRD 7.4).
- Alasan gagal Ulasan Tokopedia adalah "Proses analisis terhenti. Unggah ulang file untuk mencoba lagi." File yang salah format tidak dipakai sebagai contoh, karena menurut PRD 6.3 file itu ditolak sebelum analisis disimpan.

Semua angka hanya contoh dan bukan penilaian terhadap aplikasi tersebut. Karena memakai nama aplikasi sungguhan, Beranda menampilkan label kecil "Data contoh". Seperti kotak "Mode contoh", label ini hilang sendiri saat memakai API.

Analisis yang dihapus muncul lagi setelah aplikasi dibuka ulang. Status menunggu dan diproses juga tidak berubah, karena belum ada proses yang berjalan.

## Daftar pengujian

Ditulis sebelum kodenya.

**Format dan hitungan**

- 0, 650, 1.250, dan 1.000.000 ditulis dengan titik.
- Kedua belas nama bulan ditulis dalam bahasa Indonesia.
- Persentase selalu berjumlah 100%, termasuk untuk 1/1/1 dan total 0.

**Layanan contoh**

- Semua status tersedia di akun demo, dan data contoh memenuhi aturan PRD di atas.
- Akun baru mendapat daftar kosong.
- Pengguna tidak melihat dan tidak bisa menghapus analisis milik akun lain.
- Setelah Keluar, data tidak bisa diambil.
- Analisis yang dihapus tidak muncul lagi dalam daftar.

**Presenter**

- Keempat keadaan muncul pada waktu yang tepat, dan Coba lagi memuat ulang.
- Beranda memilih analisis selesai yang terbaru, bukan yang masih diproses.
- Beranda tanpa analisis selesai tidak menampilkan angka.
- Pencarian mengabaikan huruf besar dan spasi di ujung, serta memeriksa nama aplikasi.
- Pemuatan ulang yang gagal tidak menghilangkan data lama.
- Hapus gagal mempertahankan kartu, dan ketukan ganda hanya menghapus sekali.
- Halaman yang sudah ditutup tidak diperintah lagi.

**Alur layar**

- Akun demo melihat semua status. Akun baru melihat keadaan kosong.
- Memilih Batal tidak menghapus apa pun. Memilih Hapus menghilangkan kartu dan memperbarui Beranda.
- Menghapus semua analisis memunculkan keadaan kosong.
- Keluar dari tab Profil, lalu masuk dengan akun lain, tidak memperlihatkan data akun sebelumnya.
- Tombol kembali di HP berpindah ke Beranda sebelum menutup aplikasi.
- Label "Data contoh" tidak muncul saat memakai layanan API.
- Semua halaman dapat dipakai di layar 320 x 568 dan dengan huruf 2x. Empat kartu angka berubah menjadi dua baris jika tidak muat.

Pengujian lama tetap dijalankan. Pengujian Keluar disesuaikan karena tombolnya pindah ke Profil. Setelah itu dijalankan `flutter analyze`, `flutter test`, build APK, uji dengan merusak kode secara sengaja, dan perbandingan gambar dengan desain 07 dan 08.

## File yang dibuat/diubah

Pada tahap rencana ini hanya laporan ini yang dibuat.

Saat dikerjakan:

- **README baru:** `lib/fitur/analisis/` dan `lib/fitur/profil/`, beserta subfoldernya.
- **README diperbarui:** `lib/`, `lib/aplikasi/`, `lib/aplikasi/tema/`, `lib/inti/`, `lib/fitur/`, `lib/fitur/akun/` dan `model/`, `lib/fitur/beranda/` dan subfoldernya, `test/`, `mobile/`, dan README utama.
- **Laporan hasil:** `008-beranda-dan-daftar-analisis.md`.

## Cara menjalankan

Belum ada yang dapat dijalankan pada tahap rencana.

## Hasil pengujian

Belum ada pengujian. Yang diperiksa hanya hitungan data contoh: setiap total sama dengan positif + netral + negatif, dan setiap persentase berjumlah 100%.

## Kendala

- Desain tidak menggambarkan status, hapus, dan ketiga keadaan selain ada data. Bentuknya mengikuti gaya halaman yang sudah ada.
- PRD perlu dilengkapi dengan kolom tanggal pada tabel `analisis`.

## Langkah berikutnya

Menunggu persetujuan, terutama untuk empat hal ini:

1. Beranda memakai analisis **selesai** yang terbaru.
2. Panah kanan di Daftar Analisis diganti tombol titik tiga untuk Hapus.
3. Nama aplikasi ditampilkan di kartu.
4. Akun `gagal@contoh.com` dan label "Data contoh" ditambahkan.
