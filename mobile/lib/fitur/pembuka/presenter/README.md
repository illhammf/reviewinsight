# Presenter Pembuka

Semua keputusan fitur pembuka dibuat di sini. File di folder ini tidak mengimpor Flutter, sehingga dapat diuji tanpa layar.

| File | Keputusan yang dibuat |
|---|---|
| `presenter_splash.dart` | Berapa lama splash tampil, lalu membuka onboarding atau halaman masuk |
| `presenter_onboarding.dart` | Tombol Lanjut, Lewati, dan Mulai melakukan apa |

Ubah file ini jika alurnya berubah, bukan jika warnanya berubah.

## Hal yang dijaga

- Timer splash dibatalkan jika halaman ditutup, agar tidak memerintah halaman yang sudah tidak ada.
- Menekan tombol dua kali dengan cepat tidak membuka halaman masuk dua kali.
- Jika penyimpanan HP bermasalah, pengguna tetap bisa melanjutkan. Akibatnya hanya onboarding mungkin tampil lagi.

## Mengatur lama splash

Nilai biasanya ada di `durasiSplashBawaan`. Saat pengujian, durasinya dapat dipersingkat tanpa mengubah nilai itu:

```dart
AplikasiReviewInsight(
  penyimpanan: penyimpanan,
  penyimpananEmail: penyimpananEmail,
  layananAkun: layananAkun,
  layananAnalisis: layananAnalisis,
  durasiSplash: const Duration(milliseconds: 100),
)
```
