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

## README

- Setiap folder utama punya `README.md`.
- Di proyek mobile, buat `README.md` di `mobile/`, `lib/` dan tiap subfoldernya, `android/`, `test/`, dan `assets/` (jika ada).
- `mobile/README.md` juga menjelaskan `build/`, `.dart_tool/`, dan file utama seperti `pubspec.yaml`.
- Jangan taruh README di `build/`, `.dart_tool/`, `.gradle/`, atau `android/app/src/main/res/`.
- Tulis dalam bahasa Indonesia untuk pemula. Jelaskan secara mengalir kegunaan folder, isi tiap file, kapan diubah, dan beri contoh singkat.
- Jangan memakai judul berbentuk pertanyaan seperti "Folder ini apa?" atau "Untuk apa?". Pakai judul yang menyebut isinya.
- `README.md` di root berisi gambaran seluruh project. Tandai dengan jujur bagian yang belum dikerjakan.
- Perbarui README setiap isi folder berubah.

## Komentar

- Setiap file diberi komentar pembuka tentang kegunaannya.
- Setiap class dan fungsi diberi komentar `///`: apa dan mengapa.
- Beri komentar pada bagian logika yang tidak langsung jelas. Jangan mengomentari baris yang sudah jelas.

## Keamanan data

- Dilarang menjalankan `migrate:fresh`, `project:init`, atau perintah apa pun yang menghapus data.
