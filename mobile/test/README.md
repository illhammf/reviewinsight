# test

## Folder ini apa?

Tempat kode yang memeriksa aplikasi secara otomatis.

## Untuk apa?

Memastikan fitur lama tetap benar setelah kode diubah, tanpa mencoba semuanya satu per satu di HP.

## Isi folder

Belum ada file pengujian. Catat setiap file baru di sini.

## Kapan diubah?

Setiap fitur ditambah atau perilakunya berubah. Nama file harus berakhiran `_test.dart`, karena hanya file itu yang dibaca Flutter.

## Contoh singkat

Misalnya file `aplikasi_test.dart`:

```dart
// Memeriksa tampilan awal aplikasi.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/main.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  testWidgets('menampilkan teks awal', (tester) async {
    await tester.pumpWidget(const MainApp());
    expect(find.text('Hello World!'), findsOneWidget);
  });
}
```

Jalankan dari folder `mobile/`:

```bash
flutter test
```
