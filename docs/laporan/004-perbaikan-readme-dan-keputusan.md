# Laporan 004: Perbaikan README dan Keputusan

Tanggal: 12 Desember 2026

Status: **Selesai.** Hanya dokumentasi yang berubah, tidak ada kode aplikasi.

## Keputusan

| Hal | Keputusan |
|---|---|
| Login | Hanya dengan email, sesuai PRD 7.1. Tulisan "Email atau Username" pada desain tidak diikuti |
| Persentase topik | Dihitung dari ulasan negatif, sesuai PRD 7.4. Tampilan diberi keterangan "dari ulasan negatif" |
| Database | MariaDB. PRD masih menulis MySQL |

Angka contoh pada desain tidak bisa dipakai apa adanya. Di sana ada 1.250 ulasan dengan 26% negatif, yaitu 325 ulasan. Namun jumlah seluruh topiknya 1.250 (325 + 250 + 180 + 120 + 375), padahal menurut PRD tidak boleh melebihi ulasan negatif.

Halaman masuk dan halaman topik belum ada, jadi kedua keputusan pertama baru diterapkan saat halamannya dikerjakan.

## Yang dikerjakan

- Mengganti MySQL menjadi MariaDB pada badge, diagram, dan tabel teknologi di README utama.
- Menghapus baris `CLAUDE.md` dari tabel Struktur Folder.
- Menambahkan `CLAUDE.md` ke `.gitignore` di root.
- Mencatat ketiga keputusan di `CLAUDE.md`.

## File yang dibuat/diubah

| File | Perubahan |
|---|---|
| `README.md` | MariaDB, tabel Struktur Folder, dan cara menghitung persentase topik |
| `.gitignore` | Dibuat |
| `CLAUDE.md` | Bagian Keputusan |
| `mobile/lib/fitur/akun/tampilan/README.md` | Catatan bahwa login hanya memakai email |

## Cara menjalankan

Tidak ada perubahan. Lihat `mobile/README.md`.

## Hasil pengujian yang benar-benar dijalankan

| Pemeriksaan | Hasil |
|---|---|
| Mencari "MySQL" dan "CLAUDE.md" di `README.md` | Tidak ditemukan |
| `git check-ignore CLAUDE.md` | Diabaikan oleh `.gitignore` |

`flutter analyze` dan `flutter test` tidak dijalankan ulang karena kode tidak berubah.

## Kendala dan temuan

- `CLAUDE.md` masih ada di riwayat commit lama. Isinya hanya aturan kerja, tanpa rahasia, jadi riwayat tidak perlu diubah.
- PRD masih menulis MySQL. Sebaiknya disesuaikan agar sama dengan project.

## Langkah berikutnya

1. Mencoba splash dan onboarding di HP Android 12.
2. Menyusun rencana Mobile Tahap 2, yaitu halaman akun: Masuk, Daftar, dan Lupa Kata Sandi.
