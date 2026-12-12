# Tampilan Pembuka

Folder ini berisi semua yang terlihat di layar saat splash dan onboarding.

| File | Penjelasan |
|---|---|
| `halaman_splash.dart` | Logo, nama aplikasi, dan bilah progres |
| `halaman_onboarding.dart` | Tiga halaman yang bisa digeser, titik indikator, dan tombol |
| `ilustrasi_onboarding.dart` | Gambar HP, grafik, dan kaca pembesar yang digambar dengan kode |
| `kontrak_splash.dart` | Daftar perintah presenter untuk halaman splash |
| `kontrak_onboarding.dart` | Daftar perintah presenter untuk halaman onboarding |

Ubah file `halaman_` jika tata letak berubah. Ubah file `kontrak_` jika presenter memerlukan perintah baru.

## Cara kontrak bekerja

Kontrak menyebutkan perintahnya:

```dart
abstract interface class TampilanSplash {
  void bukaMasuk();
}
```

Halaman menjalankannya:

```dart
@override
void bukaMasuk() => Navigator.of(context).pushReplacementNamed(Rute.masuk);
```

## Layar kecil dan huruf besar

Pada onboarding, teks didahulukan dan ilustrasi mengecil mengikuti sisa ruang. Jika teks tetap tidak muat, isinya dapat digulir.
