// Menjaga agar versi di halaman Tentang sama dengan versi di pubspec.yaml.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/aplikasi/versi_aplikasi.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  test('versi sama dengan baris version di pubspec.yaml', () {
    // Pengujian dijalankan dari folder mobile/, tempat pubspec.yaml berada.
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final versi = RegExp(
      r'^version:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);

    expect(
      versiAplikasi,
      versi,
      reason: 'Samakan versiAplikasi di lib/aplikasi/versi_aplikasi.dart',
    );
  });

  test('versi ditulis dengan nomor build di dalam kurung', () {
    expect(versiTerbaca(), '0.1.0 (1)');
  });
}
