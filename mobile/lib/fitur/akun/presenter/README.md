# Presenter Akun

Keputusan setiap halaman akun dibuat di sini. File di folder ini tidak mengimpor Flutter, sehingga dapat diuji tanpa layar.

| File | Keputusan yang dibuat |
|---|---|
| `presenter_formulir.dart` | Langkah yang sama di semua formulir: periksa isian, kirim, lalu tangani hasilnya |
| `presenter_masuk.dart` | Masuk, "Ingat saya", dan tombol Google |
| `presenter_daftar.dart` | Membuat akun |
| `presenter_lupa_sandi.dart` | Meminta kode |
| `presenter_atur_ulang_sandi.dart` | Memakai kode, meminta kode baru, dan menampilkan mode contoh |

## Yang terjadi saat tombol ditekan

Semua formulir memakai fungsi `kirim()` milik `PresenterFormulir`:

1. Isian diperiksa. Jika ada yang salah, pesannya ditampilkan dan proses berhenti.
2. Tombol berubah menjadi putaran, sehingga ketukan kedua diabaikan.
3. Layanan dipanggil.
4. Tombol kembali normal, lalu halaman berpindah atau pesan kesalahan muncul.

Formulir baru cukup menyebutkan isian yang diperiksa, permintaannya, dan langkah jika berhasil:

```dart
kirim(
  pemeriksaan: {KolomAkun.email: periksaEmail(email)},
  permintaan: () => layanan.mintaKode(email: email),
  berhasil: (_) => tampilan.bukaAturUlang(email),
);
```

`PresenterFormulir` juga dipakai oleh Edit Profil dan Ubah Kata Sandi di [fitur profil](../../profil/presenter/README.md), karena keduanya juga formulir.

Jangan menulis isi kesalahan ke log. Isinya bisa memuat data yang dikirim, termasuk kata sandi. Cukup tulis jenisnya dengan `runtimeType`.
