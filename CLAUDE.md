# Aturan Kerja ReviewInsight

Berlaku untuk semua pekerjaan Claude di repo ini.

## Sumber kebutuhan

- Acuan hanya PRD di `docs/`. Baca sebelum mengerjakan fitur.
- Jika BRD bertentangan dengan PRD, abaikan BRD.

## Akun

- Akun admin (tabel `users`) terpisah dari akun pengguna (tabel `pengguna`).

## Laporan

- Setiap selesai satu prompt, buat laporan di `docs/laporan/NNN-judul-singkat.md` (001, 002, dst.).
- Isi laporan: yang dikerjakan, file yang dibuat/diubah, cara menjalankan, hasil pengujian yang benar-benar dijalankan, kendala, dan langkah berikutnya.

## Git

- Jangan commit atau push. Itu tugas pemilik repo.
- Rahasia (kata sandi, token, kunci) tidak boleh masuk Git. Sediakan contohnya di `.env.example`.

## Penulisan kode

- Nama file dan komentar berbahasa Indonesia, kecuali nama yang diwajibkan framework.
- Setiap fungsi diberi komentar.
- Setiap folder utama punya `README.md`.

## Keamanan data

- Dilarang menjalankan `migrate:fresh`, `project:init`, atau perintah apa pun yang menghapus data.
