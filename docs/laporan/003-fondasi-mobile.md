# Laporan 003: Fondasi Mobile

Tanggal: 12 Desember 2026

Status: **Selesai, menunggu uji di HP.** Analisis kode, pengujian otomatis, dan build APK berhasil.

## Yang dikerjakan

### Aplikasi

- Struktur MVP tanpa domain layer: `lib/aplikasi/`, `lib/inti/`, dan `lib/fitur/<nama>/{model,tampilan,presenter}`.
- Tema warna dan ukuran teks yang diukur dari desain.
- Splash dua detik dengan bilah progres. Timernya dibatalkan jika halaman ditutup, dan durasinya dapat diatur lewat `durasiSplash`.
- Onboarding tiga halaman dengan tombol Lanjut, Lewati, dan Mulai, serta dapat digeser.
- Halaman masuk sementara sebagai tujuan setelah onboarding.

### Android

- Layar awal ungu untuk Android 11 ke bawah (`launch_background.xml`) dan Android 12 ke atas (`values-v31`, `values-night-v31`).
- Logo ReviewInsight pada layar awal Android 12 ke atas. Tanpa ini, Android menampilkan ikon bawaan Flutter.
- Nama aplikasi menjadi "ReviewInsight".

### Font dan package

- Inter 4.1 diunduh dari rilis resmi `rsms/inter`: Regular, SemiBold, dan Bold. Lisensi OFL disimpan di sampingnya dan ikut masuk ke APK.
- `shared_preferences` ditambahkan untuk mengingat bahwa onboarding sudah dilihat.

### Dokumentasi

- README utama project.
- README baru di `docs/`, `mobile/assets/`, dan setiap subfolder `lib/`.
- README lama ditulis ulang tanpa judul berbentuk pertanyaan. Aturan gaya ini dicatat di `CLAUDE.md`.

## File yang dibuat/diubah

| Lokasi | Perubahan |
|---|---|
| `README.md`, `docs/README.md` | Dibuat |
| `CLAUDE.md` | Aturan gaya README |
| `mobile/lib/main.dart` | Menjalankan aplikasi yang sesungguhnya |
| `mobile/lib/aplikasi/`, `mobile/lib/inti/`, `mobile/lib/fitur/` | Dibuat |
| `mobile/assets/` | Dibuat, berisi font dan lisensi |
| `mobile/test/` | Empat file uji dan satu file alat bantu |
| `mobile/pubspec.yaml`, `mobile/pubspec.lock` | Font, lisensi, dan `shared_preferences` |
| `mobile/android/app/src/main/AndroidManifest.xml` | Nama aplikasi |
| `mobile/android/app/src/main/res/` | Warna, logo, dan tema layar awal |
| `mobile/README.md`, `mobile/lib/README.md`, `mobile/test/README.md`, `mobile/android/README.md` | Ditulis ulang |

## Cara menjalankan

Dari folder `mobile/`:

```bash
flutter pub get
flutter run
```

Hentikan aplikasi lama lebih dulu. Perubahan font, nama, dan layar awal tidak ikut *hot reload*.

### Mengulang onboarding

Onboarding hanya muncul sekali. Pilih salah satu cara untuk mengulangnya:

1. Lewat terminal, dengan HP tersambung:

   ```bash
   adb shell pm clear com.illhammf.reviewinsight
   ```

2. Lewat HP: **Pengaturan > Aplikasi > ReviewInsight > Penyimpanan > Hapus data**. Nama menunya dapat sedikit berbeda.

Lalu buka lagi aplikasinya. Menutup aplikasi atau menekan `R` di `flutter run` tidak mengulang onboarding. Memasang ulang aplikasi juga belum tentu, karena Android dapat memulihkan data dari cadangan akun Google.

## Hasil pengujian yang benar-benar dijalankan

| Pemeriksaan | Hasil |
|---|---|
| `flutter analyze` | `No issues found!` |
| `flutter test` | 23 uji lulus |
| `flutter build apk --debug` | Berhasil |
| Isi APK diperiksa dengan `aapt2` | Nama "ReviewInsight". Tema `v31` dan `night-v31` memakai warna `#5019AB` dan logo. Font dan lisensi ada di dalamnya |
| Tampilan dirender pada ukuran desain (393 x 852) | Dibandingkan dengan mata, susunan dan warnanya sangat mendekati desain |
| Tampilan pada 360 x 800 dan 320 x 568, huruf 1,3x | Semua teks onboarding terlihat tanpa menggulir |

Untuk memastikan pengujian berguna, empat bagian kode dirusak dengan sengaja lalu dikembalikan: pembatalan timer (dua tempat), pencegah ketukan ganda, dan penjaga halaman tertutup. Keempatnya terdeteksi oleh pengujian.

**Belum diuji:** aplikasi di HP atau emulator. Warna layar awal Android 12 baru dibuktikan dari isi APK, belum dilihat langsung.

## Kendala dan temuan

- Versi pertama onboarding menyembunyikan keterangan di HP kecil dengan huruf besar. Sudah diperbaiki: ilustrasi sekarang mengecil agar teks terlihat.
- Layar awal Android hanya mendukung satu warna, sedangkan splash memakai gradasi. Warna tengah gradasi dipakai untuk keduanya, jadi masih ada sedikit perubahan warna saat berpindah.
- Ikon aplikasi di menu HP masih ikon bawaan Flutter.
- Perbedaan desain dengan PRD yang perlu diputuskan sebelum tahap berikutnya:
  - Desain login menulis "Email atau Username", sedangkan PRD 7.1 hanya email.
  - Desain topik menghitung persentase dari seluruh ulasan (325 dari 1.250 = 26%), sedangkan PRD 7.4 dari ulasan negatif saja.

## Langkah berikutnya

1. Mencoba di HP Android 12 pada mode terang dan gelap: layar awal, splash, onboarding, lalu membuka ulang aplikasi.
2. Mengganti ikon aplikasi.
3. Membuat halaman akun: Masuk, Daftar, dan Lupa Kata Sandi dengan data contoh, karena backend belum ada.
