# Fitur Pembuka

Fitur ini adalah hal pertama yang dilihat pengguna: splash berisi logo, lalu onboarding tiga halaman yang memperkenalkan aplikasi.

```text
Splash (2 detik)
├── pengguna baru ──> Onboarding 1 ──> 2 ──> 3 ──> Masuk
│                          └──── Lewati ─────────> Masuk
└── pengguna lama ───────────────────────────────> Masuk
```

Aplikasi mencatat di HP jika onboarding sudah selesai atau dilewati, sehingga tidak muncul lagi.

## Pembagian kode

- [`model/`](model/README.md) berisi bentuk data onboarding dan status selesai. Teksnya ada di [`konten_bawaan.dart`](../../aplikasi/README.md).
- [`presenter/`](presenter/README.md) menentukan kapan dan ke mana halaman berpindah.
- [`tampilan/`](tampilan/README.md) menggambar halaman.

## Contoh perjalanan satu sentuhan

Saat pengguna menekan **Lewati**:

1. `halaman_onboarding.dart` memanggil `presenter.lewati()`.
2. Presenter meminta model mencatat bahwa onboarding selesai.
3. Presenter memerintah tampilan dengan `bukaMasuk()`.
4. Tampilan membuka halaman masuk.
