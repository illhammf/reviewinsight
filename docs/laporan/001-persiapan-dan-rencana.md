# Laporan 001: Persiapan dan Rencana

Tanggal: 12 Desember 2026

Status: **Tahap 1 web ditunda.** Fokus pindah ke aplikasi mobile.

## Yang dikerjakan

Prompt pertama (fondasi web):

- Membaca PRD (versi 1.2) dan BRD (versi 1.0).
- Meng-clone `illhammf/boilerplate` (commit `aea26b9`) ke folder sementara di luar repo, lalu memeriksanya. Tidak ada file boilerplate yang disalin ke repo.
- Membuat `CLAUDE.md`.
- Menyusun rencana Tahap 1 web. Rencana belum disetujui dan belum dikerjakan.

Prompt kedua (pindah fokus ke mobile):

- Menambahkan aturan laporan dan pemisahan akun ke `CLAUDE.md`.
- Mengubah aturan acuan di `CLAUDE.md` menjadi hanya PRD.
- Menulis laporan ini.

Proyek Flutter tidak dibuat. Itu dikerjakan pemilik repo.

## File yang dibuat/diubah

| File | Keterangan |
|---|---|
| `CLAUDE.md` | Dibuat, lalu ditambah aturan |
| `docs/laporan/001-persiapan-dan-rencana.md` | Dibuat |

Belum ada commit atau push.

## Cara menjalankan

Belum ada yang bisa dijalankan. Folder `mobile/`, `backend/`, `ai-service/`, dan `database/` masih kosong.

## Hasil pengujian yang benar-benar dijalankan

Belum ada pengujian aplikasi. Yang dijalankan hanya pemeriksaan lingkungan:

| Pemeriksaan | Hasil |
|---|---|
| Docker dan Docker Compose | Terpasang (29.5.3 dan v5.1.4) |
| Port 80, 443, 13306 di WSL | Tidak ada yang memakai saat diperiksa |
| Domain `reviewinsight.test` di file hosts WSL | Belum terdaftar |
| `my.cnf` template pada image MariaDB 10.11 (kontainer sekali pakai) | Muncul peringatan opsi usang `innodb-file-format`. Keluaran disaring dan dipotong, jadi ini bukan uji penuh |
| Flutter SDK | Ditemukan versi 3.47.5 (Dart 3.13.4) di `/home/ilhamfirmansyah/perkuliahan/pemrograman_mobile/flutter`. Hanya file versinya yang dibaca; `flutter doctor` dan Android SDK belum diperiksa |

## Kendala dan temuan

### Template web (berlaku saat web dilanjutkan)

- Entrypoint menjalankan `project:init`, yang berisi `migrate:fresh`. Data akan terhapus setiap kontainer menyala.
- Semua akun bisa membuka `/admin`.
- Seeder membuat akun admin dengan kata sandi `password`.
- Kata sandi database bawaan tertulis di repo boilerplate.

### Di dalam PRD (memengaruhi mobile)

- **Alur unggah:** bagian 5.4.3 langkah 1, 2, dan 7 menyebut unggah dan pengambilan hasil lewat dashboard web. Bagian 6.3 dan paragraf penutup 5.4.3 menyebut aplikasi mobile. Usulan: ikuti 6.3, unggah dari aplikasi.
- **Pengambilan hasil:** 5.4.3 langkah 8 menyebut Flutter memakai REST. Bagian 5.5.3 membagi: REST untuk akun, unggah, status, dan ulasan; GraphQL untuk ringkasan, sentimen, dan topik. Usulan: ikuti 5.5.3.

### Keputusan yang berbeda dari PRD

- PRD bab 8 menaruh `peran` pada tabel `pengguna`. Sekarang admin memakai tabel `users` sendiri, sehingga kolom `peran` kemungkinan tidak diperlukan. PRD sebaiknya disesuaikan.

### Ketergantungan

- Backend FastAPI belum ada. Aplikasi mobile untuk sementara harus memakai data contoh.

## Rencana web yang ditunda

1. Salin `template/src` ke `web/`, serta `nginx/`, `php/`, `db/` ke root.
2. Docker Compose: `reviewinsight_php`, `reviewinsight_nginx`, `reviewinsight_db` (MariaDB 10.11), domain `reviewinsight.test`, HTTPS dengan `mkcert`. Data di `db/data/`, di luar Git.
3. Hapus `project:init`, perintahnya, dan pintasan `fresh`. Blokir perintah perusak database.
4. Buat `.env.example` dan `.gitignore`. Kata sandi dibuat acak, Laravel tidak memakai akun root.
5. Batasi `/admin` ke admin di tabel `users`. Akun contoh pengguna biasa dibuang dari seeder.
6. PHP dan Composer berjalan dengan UID 1000 agar file di `web/` tidak menjadi milik root.
7. Buktikan `/admin` terbuka dan data bertahan setelah kontainer dimatikan lalu dinyalakan.

Saat dilanjutkan, domain perlu didaftarkan. Di WSL:

```bash
echo "127.0.0.1 reviewinsight.test" | sudo tee -a /etc/hosts
```

Di PowerShell sebagai Administrator:

```powershell
Add-Content C:\Windows\System32\drivers\etc\hosts "`n127.0.0.1 reviewinsight.test"
```

## Langkah berikutnya

1. Pemilik repo membuat proyek Flutter di `mobile/`, misalnya dari root repo:

   ```bash
   flutter create --platforms=android --project-name reviewinsight mobile
   ```

2. Menyusun kerangka MVP (Model, View, Presenter) dan menu bawah: Beranda, Analisis, Topik, Profil (PRD 6.1).
3. Membuat halaman sesuai desain di `docs/design/` dengan data contoh.
