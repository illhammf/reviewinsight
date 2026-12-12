// Titik awal aplikasi ReviewInsight.
// Flutter selalu menjalankan fungsi main() di file ini lebih dulu.

import 'package:flutter/material.dart';

/// Menjalankan aplikasi dengan [MainApp] sebagai widget paling luar.
void main() {
  runApp(const MainApp());
}

/// Widget paling luar yang membungkus seluruh aplikasi.
///
/// Dipisahkan dari [main] agar dapat dipanggil langsung saat pengujian.
/// Isinya masih contoh bawaan Flutter.
class MainApp extends StatelessWidget {
  /// Membuat widget aplikasi. Dibuat `const` agar tidak dibangun ulang sia-sia.
  const MainApp({super.key});

  /// Menyusun tampilan: [MaterialApp] menyediakan tema dan navigasi,
  /// [Scaffold] menyediakan kerangka satu halaman.
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
