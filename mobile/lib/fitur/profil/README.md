# Fitur Profil

Profil adalah tab keempat di menu bawah. Isinya mengikuti `docs/design/14-Profil.png`: gambar orang, nama, email, lalu kartu berisi empat menu.

```text
Profil (tab)
├── Edit Profil ──(nama baru)──> Profil, Beranda ikut berubah
├── Ubah Kata Sandi ──(berhasil)──> Profil, tetap masuk
├── Tentang Aplikasi ──> Lisensi open source
└── Keluar ──(setuju)──> Masuk
```

Tidak seperti desain, Profil tidak punya panah kembali. Profil adalah tab, jadi tidak ada halaman sebelumnya. Tombol kembali di HP tetap membawa ke Beranda.

- [`presenter/`](presenter/README.md) memeriksa isian dan mengatur Keluar.
- [`tampilan/`](tampilan/README.md) menggambar keempat halaman.

Folder `model/` tidak dibuat. Data pengguna dan layanannya milik [fitur akun](../akun/README.md), karena Masuk, Daftar, dan Profil memakai data yang sama.

## Hanya nama yang bisa diubah

Edit Profil hanya mengubah nama. Email ditampilkan dengan latar abu-abu dan tidak bisa diisi. Alasannya:

- Email adalah identitas untuk masuk, dan kode atur ulang kata sandi dikirim ke email itu.
- Jika email baru salah ketik, pemiliknya tidak bisa masuk dan tidak bisa memulihkan akun. Mengganti email dengan aman perlu kode ke alamat baru, dan alur itu belum ada di PRD.
- Untuk akun Google, email berasal dari Google.
- PRD tidak punya kolom foto, jadi foto profil juga tidak dibuat.

Nama wajib diisi dan paling banyak 100 karakter. Aturan yang sama berlaku di halaman Daftar.

## Mengirim hasil balik dengan `Navigator.pop`

Halaman yang dibuka dengan `Navigator.pushNamed` dapat mengirim hasil saat ditutup. Profil memakai cara ini, sama seperti halaman Daftar mengembalikan email ke halaman Masuk:

```dart
// Di Profil: buka, lalu tunggu sampai Edit Profil ditutup.
final baru = await Navigator.pushNamed(context, Rute.editProfil,
    arguments: pengguna) as Pengguna?;

// Di Edit Profil: tutup sambil membawa data baru.
Navigator.pop(context, penggunaBaru);
```

Jika pengguna menekan Kembali, hasilnya `null` dan Profil tidak melakukan apa pun.

## Nama baru langsung tampil di Beranda

Beranda dan Profil sama-sama menampilkan nama. Keduanya berada di dalam `KerangkaUtama` (`lib/aplikasi/kerangka_utama.dart`), jadi data pengguna disimpan di sana:

1. Edit Profil berhasil dan mengembalikan `Pengguna` baru.
2. Profil memanggil `saatPenggunaBerubah(baru)`.
3. `KerangkaUtama` menjalankan `setState(() => _pengguna = baru)`.
4. Flutter membangun ulang Beranda dan Profil dengan nama baru.

Cara ini disebut *lifting state up*: data yang dipakai dua halaman disimpan di induk keduanya. Tidak perlu package pengelola keadaan.

## Ubah Kata Sandi

- Kata sandi lama wajib benar. Jika salah, pesannya muncul di bawah kolom kata sandi lama. Di halaman Masuk pesan sengaja disamarkan, tetapi di sini pengguna sudah masuk sehingga tidak ada yang bisa ditebak.
- Kata sandi baru minimal 8 karakter dan harus berbeda dari kata sandi lama.
- Setelah berhasil, pengguna tetap masuk di HP ini.
- Spasi tidak dibuang, karena spasi termasuk isi kata sandi.

## Tentang Aplikasi

Teks Tentang ada di satu tempat, `lib/aplikasi/konten_bawaan.dart`, agar mudah ditinjau. Isinya hanya hal yang dapat dibuktikan, dan bukti setiap kalimat ada di `docs/laporan/016-profil.md`.

Kotak "Mode contoh" hanya muncul selama layanan contoh dipakai. Halaman mengetahuinya dari penanda yang sudah ada:

```dart
HalamanTentang(
  akunContoh: layananAkun is PunyaModeContoh,
  analisisContoh: layananAnalisis is PunyaDataContoh,
)
```

Layanan REST API nanti tidak memakai kedua penanda itu, sehingga kotaknya hilang sendiri.

Versi diambil dari `lib/aplikasi/versi_aplikasi.dart`. Daftar lisensi memakai `showLicensePage` bawaan Flutter.

## Keluar

1. Halaman bertanya "Keluar dari akun?". Batal tidak mengubah apa pun.
2. Jika disetujui, layanan akun melupakan pengguna yang sedang masuk. Sejak saat itu data analisisnya tidak bisa diambil lagi.
3. Halaman Masuk dibuka, dan semua halaman sebelumnya ditutup.

Langkah 3 penting untuk HP yang dipakai bergantian. Beranda dan Daftar Analisis milik pengguna lama ikut tertutup, sehingga pengguna berikutnya tidak melihat datanya. Email "Ingat saya" tidak dihapus, karena gunanya untuk mengisi email saat masuk berikutnya.
