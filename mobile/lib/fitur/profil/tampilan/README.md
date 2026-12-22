# Tampilan Profil

| File | Penjelasan | Diubah jika |
|---|---|---|
| `halaman_profil.dart` | Judul, gambar orang, nama, email, kartu menu, dan dialog "Keluar dari akun?" | Isi Profil berubah |
| `menu_profil.dart` | `KartuMenu` dan `BarisMenu`: kartu putih berisi baris setinggi 72 piksel yang dipisah garis tipis. Dipakai juga untuk tombol lisensi di Tentang | Bentuk menu berubah |
| `halaman_edit_profil.dart` | Kolom nama dan kolom email yang hanya dibaca | Data profil yang boleh diubah bertambah |
| `halaman_ubah_sandi.dart` | Kolom kata sandi lama, baru, dan konfirmasi | Kolom kata sandi berubah |
| `halaman_tentang.dart` | Logo, nama, versi, kotak Mode contoh, isi Tentang, catatan AI, dan tombol lisensi | Bagian halaman Tentang berubah. Untuk mengubah teksnya, buka `lib/aplikasi/konten_bawaan.dart` |
| `kontrak_profil.dart` | Perintah yang boleh diberikan presenter kepada ketiga halaman | Presenter memerlukan perintah baru |

Profil dibuka lewat tab, bukan lewat rute. Karena itu datanya dikirim langsung sebagai parameter oleh `KerangkaUtama`:

```dart
HalamanProfil(
  pengguna: _pengguna,
  layanan: widget.layananAkun,
  saatPenggunaBerubah: (baru) => setState(() => _pengguna = baru),
)
```

Edit Profil, Ubah Kata Sandi, dan Tentang dibuka lewat rute di atas Profil, sehingga memakai panah kembali.

## Formulir yang sama dengan halaman akun

Edit Profil dan Ubah Kata Sandi memakai `KerangkaAkun`, `KepalaAkun`, `KolomIsian`, dan `KeadaanFormulir` dari fitur akun. Akibatnya bentuk, cara menampilkan kesalahan, dan cara menggulir ke kolom yang salah sama dengan halaman Daftar.

Email di Edit Profil memakai `KolomIsian(hanyaDibaca: true)`. Isinya terlihat dan bisa disalin, tetapi tidak bisa diubah.

## Petunjuk untuk pengelola kata sandi

Setiap kolom kata sandi memberi tahu HP jenis isinya:

| Kolom | Petunjuk | Akibatnya |
|---|---|---|
| Kata Sandi Lama | `AutofillHints.password` | Pengelola kata sandi dapat mengisi kata sandi yang tersimpan |
| Kata Sandi Baru dan Konfirmasi | `AutofillHints.newPassword` | Pengelola kata sandi dapat menawarkan kata sandi baru |

Setelah berhasil, `TextInput.finishAutofillContext()` dipanggil, sehingga HP dapat menawarkan penyimpanan kata sandi baru. Aplikasi sendiri tidak menyimpannya.

## Menutup semua halaman sebelumnya

```dart
Navigator.pushNamedAndRemoveUntil(context, Rute.masuk, (_) => false);
```

Bagian terakhir menjawab "halaman mana yang dipertahankan". Jawabannya selalu `false`, jadi tidak ada yang tersisa. Setelah keluar, tombol kembali di HP tidak membuka Profil lagi.
