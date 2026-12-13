# Tampilan Profil

| File | Penjelasan | Diubah jika |
|---|---|---|
| `halaman_profil.dart` | Gambar orang, nama, email, dan tombol Keluar | Isi Profil dilengkapi sesuai desain 14 |
| `kontrak_profil.dart` | Perintah yang boleh diberikan presenter, saat ini hanya `bukaMasuk()` | Presenter memerlukan perintah baru |

Halaman dibuka lewat tab, bukan lewat rute. Karena itu data pengguna dikirim langsung sebagai parameter oleh `KerangkaUtama`:

```dart
HalamanProfil(pengguna: widget.pengguna, layanan: widget.layananAkun)
```

## Menutup semua halaman sebelumnya

```dart
Navigator.pushNamedAndRemoveUntil(context, Rute.masuk, (_) => false);
```

Bagian terakhir menjawab "halaman mana yang dipertahankan". Jawabannya selalu `false`, jadi tidak ada yang tersisa. Setelah keluar, tombol kembali di HP tidak membuka Profil lagi.
