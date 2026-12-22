# Presenter Unggah

Keputusan untuk Unggah Dataset dan Status Proses dibuat di sini. Seperti presenter lain, file di folder ini tidak mengimpor Flutter, sehingga bisa diuji tanpa layar.

| File | Penjelasan | Diuji di | Diubah jika |
|---|---|---|---|
| `presenter_unggah.dart` | Membuka pemilih file, memeriksa file, memeriksa isian, lalu mengirim | `test/presenter_unggah_test.dart` | Urutan atau pesan pemeriksaan berubah |
| `presenter_status_proses.dart` | Menanyakan status setiap 3 detik sampai Selesai atau Gagal | `test/presenter_status_proses_test.dart` | Cara atau jarak bertanya berubah |

## Presenter Unggah

### Yang diingat

| Data | Artinya |
|---|---|
| `_berkas` | File yang terakhir dipilih |
| `_hasil` | Hasil pemeriksaan `_berkas`. `null` berarti masih diperiksa |
| `_putaran` | Nomor file, untuk membuang hasil pemeriksaan file lama |
| `_kesalahan` | Pesan kesalahan setiap kolom isian yang sedang tampil |
| `_memilih`, `_mengirim` | Pemilih file sedang terbuka, atau file sedang dikirim |

### Memilih file

```text
pilihBerkas()
├── sedang memilih atau mengirim? ──> abaikan
├── buka pemilih
│   ├── gagal  ──> pesan "File tidak dapat dibuka. Coba lagi."
│   └── batal  ──> file lama tetap dipakai
├── kotak file: "Memeriksa file..."
└── periksa di latar
    ├── lolos   ──> ukuran, jumlah baris, dan kolom
    ├── ditolak ──> alasan dan petunjuk
    └── pemeriksaan sendiri rusak ──> "File tidak dapat diperiksa."
```

Batal memilih tidak menghapus file lama. Pengguna yang membuka pemilih lalu berubah pikiran tidak kehilangan pilihannya.

Kesalahan di bawah kotak file, misalnya "Pilih file CSV.", dihapus begitu file baru dipilih. Kesalahan nama tetap ada, karena memilih file tidak memperbaiki nama.

### Hasil pemeriksaan yang datang terlambat

Memeriksa file 5 MB bisa memakan waktu. Bayangkan pengguna memilih file besar A, lalu cepat-cepat menggantinya dengan file kecil B:

```text
1. Pemeriksaan A dimulai (putaran 1)
2. Pemeriksaan B dimulai (putaran 2)
3. B selesai lebih dulu: "lolos", tampil
4. A baru selesai: "ditolak"
```

Jika hasil A dipakai, kotak bertuliskan nama B tetapi berisi penolakan A. Karena itu setiap pemeriksaan mengingat nomor putarannya, dan hasilnya dibuang jika nomornya bukan yang terbaru. Cara yang sama dipakai di presenter Daftar Ulasan untuk kata kunci pencarian.

### Mengirim

`kirim()` memeriksa semuanya dulu, lalu menampilkan **semua** kesalahan sekaligus, bukan satu per satu. Pengguna yang lupa mengisi dua kolom langsung melihat keduanya.

| Keadaan file | Pesan di bawah kotak file |
|---|---|
| Belum dipilih | Pilih file CSV. |
| Masih diperiksa | Tunggu sampai file selesai diperiksa. |
| Ditolak | Ganti dengan file CSV yang benar. |

Pesan untuk file yang ditolak sengaja pendek, karena alasan lengkapnya sudah tampil di dalam kotak file.

Selama mengirim, tombol Mulai Analisis menampilkan putaran dan tidak bisa ditekan lagi, dan file tidak bisa diganti. Hasilnya:

| Jawaban | Yang terjadi |
|---|---|
| Diterima | Halaman berganti ke Status Proses |
| `DatasetDitolak` (backend menjawab 422) | Alasan tampil di kotak file seperti penolakan aplikasi. Isian tetap ada. File dianggap ditolak, jadi harus diganti sebelum dikirim lagi |
| Gangguan lain | Pesan "File gagal dikirim. Periksa internet Anda, lalu coba lagi." File dan isian tetap ada |

Spasi di ujung nama dibuang sebelum dikirim. Nama yang tersimpan menjadi rapi tanpa pengguna harus menghapus spasinya sendiri.

## Presenter Status Proses

### Polling

Analisis bisa memakan waktu beberapa menit. Backend tidak bisa mengabari aplikasi saat statusnya berubah, karena aplikasilah yang selalu memulai percakapan. Jadi aplikasi yang **bertanya berulang-ulang**: "Sudah selesai?" setiap 3 detik. Cara ini disebut **polling**.

```text
mulai()
  │ tampilkan status awal
  ▼
tunggu 3 detik ──> tanya ──> tampilkan jawaban
  ▲                              │
  └──── belum selesai ───────────┤
                                 └── Selesai atau Gagal ──> berhenti
```

Pertanyaan berikutnya baru dijadwalkan **setelah** jawaban sebelumnya datang, bukan setiap 3 detik tanpa peduli. Jika internet lambat dan satu jawaban butuh 5 detik, pertanyaan tidak menumpuk.

Jadwal memakai `Timer` dari `dart:async`. Timer dibatalkan saat halaman ditutup, agar tidak ada pertanyaan ke server dari halaman yang sudah tidak terlihat.

### Berhenti dan lanjut

Polling menghabiskan baterai dan kuota. Karena itu pertanyaan berhenti pada empat keadaan:

| Keadaan | Dipicu oleh | Lanjut lagi? |
|---|---|---|
| Status Selesai atau Gagal | Jawaban server | Tidak, statusnya tidak akan berubah lagi |
| Analisis tidak ditemukan, misalnya sudah dihapus | Jawaban server | Tidak |
| Halaman ditutup | `tutup()` | Tidak |
| Aplikasi ke latar belakang | `jeda()` | Ya, lewat `lanjut()` saat aplikasi dibuka lagi |

Saat aplikasi dibuka lagi, `lanjut()` langsung bertanya tanpa menunggu 3 detik, karena status bisa saja sudah berubah selama aplikasi ditinggal.

### Gangguan sementara

Jika satu pertanyaan gagal karena internet, status terakhir tetap tampil dengan catatan "Status belum dapat diperbarui." Pertanyaan tetap dijadwalkan lagi, sehingga begitu internet kembali, status pulih sendiri tanpa pengguna menekan apa pun.

Jawaban "tidak ditemukan" dibedakan dari gangguan. Analisis yang sudah dihapus tidak akan muncul lagi, jadi halaman menampilkan "Analisis tidak ditemukan" dengan tombol Kembali, dan pertanyaan dihentikan.

### Jawaban yang terlambat

Sama seperti presenter Unggah, setiap pertanyaan punya nomor putaran. Misalnya aplikasi ke latar belakang saat satu pertanyaan masih di jalan, lalu dibuka lagi dan langsung bertanya. Jawaban pertanyaan lama yang datang belakangan dibuang, agar status yang tampil tidak mundur.
