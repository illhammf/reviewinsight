# Presenter Profil

Keputusan halaman Profil, Edit Profil, dan Ubah Kata Sandi dibuat di sini. File di folder ini tidak mengimpor Flutter, sehingga dapat diuji tanpa layar.

| File | Keputusan yang dibuat | Diubah jika |
|---|---|---|
| `presenter_profil.dart` | Bertanya dulu, lalu keluar dan membuka halaman Masuk | Cara keluar berubah |
| `presenter_edit_profil.dart` | Memeriksa nama, tidak mengirim nama yang tidak berubah, lalu kembali membawa data baru | Aturan nama berubah atau ada data profil lain yang boleh diubah |
| `presenter_ubah_sandi.dart` | Memeriksa ketiga kolom kata sandi, lalu meminta layanan menggantinya | Aturan kata sandi berubah |

Tentang Aplikasi tidak punya presenter, karena isinya tetap dan tidak ada yang perlu diputuskan.

## Memakai ulang dasar formulir akun

Edit Profil dan Ubah Kata Sandi adalah formulir, sama seperti Daftar. Karena itu keduanya memakai `PresenterFormulir` dari [presenter akun](../../akun/presenter/README.md), yang sudah menangani ketukan ganda, gangguan internet, dan pesan penolakan:

```dart
class PresenterUbahSandi extends PresenterFormulir<TampilanUbahSandi> {
  Future<void> simpan({...}) => kirim(
    pemeriksaan: {
      KolomAkun.sandiLama: periksaSandiLama(sandiLama),
      KolomAkun.sandi: periksaSandiPengganti(sandiLama, sandiBaru),
      KolomAkun.konfirmasi: periksaKonfirmasi(sandiBaru, konfirmasi),
    },
    permintaan: () => layanan.ubahSandi(...),
    berhasil: (_) => tampilan.selesai(),
  );
}
```

Jika server menjawab kata sandi lama salah, `PresenterFormulir` menampilkan "Kata sandi lama salah." di bawah kolom kata sandi lama.

## Nama yang tidak berubah

Jika nama sama dengan sebelumnya, presenter tidak memanggil layanan. Halaman langsung kembali dengan hasil `null`, sehingga Profil tidak menampilkan pesan "Nama berhasil diubah.":

```dart
permintaan: () async =>
    bersih == pengguna.nama ? null : await layanan.ubahNama(bersih),
```

Langkah ini tetap lewat `kirim()`, agar pemeriksaan isian dan pencegahan ketukan ganda tetap berlaku.

## Keluar yang aman

- **Pertanyaan dulu.** `keluar()` menunggu jawaban `konfirmasiKeluar()`. Jika Batal, penanda `_sedangKeluar` dikembalikan sehingga Keluar bisa ditekan lagi.
- **Layanan bermasalah.** Pengguna tetap keluar walaupun tidak ada internet. Menahan seseorang di dalam akunnya lebih berisiko daripada sesi yang terlambat berakhir.
- **Halaman tertutup.** Jika halaman ditutup saat pertanyaan masih terbuka, presenter tidak melanjutkan.
