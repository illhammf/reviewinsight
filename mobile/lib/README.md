# lib

## Folder ini apa?

Tempat seluruh kode Dart aplikasi. Flutter mulai membaca dari sini.

## Untuk apa?

Semua yang dilihat dan ditekan pengguna dibuat di folder ini.

## Isi folder

| File | Kegunaan | Kapan diubah |
|---|---|---|
| `main.dart` | Titik awal aplikasi. Fungsi `main()` menjalankan widget `MainApp` | Saat mengganti halaman pertama atau pengaturan seluruh aplikasi |

Folder ini belum punya subfolder. Setiap subfolder baru harus punya README sendiri dan dicatat di tabel ini.

## Contoh singkat

Widget adalah potongan tampilan. Teks di layar berasal dari baris ini di `main.dart`:

```dart
home: Scaffold(body: Center(child: Text('Hello World!'))),
```

Ganti teksnya, simpan, lalu tekan `r` di terminal `flutter run`. Layar langsung berubah tanpa menjalankan ulang aplikasi. Ini disebut *hot reload*.
