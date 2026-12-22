// Menguji pemeriksaan nama analisis dan nama aplikasi (PRD 7.2).

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/unggah/model/validasi_unggah.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  test('nama analisis wajib diisi dan paling banyak 100 karakter', () {
    expect(periksaNamaAnalisis(''), 'Isi nama analisis.');
    expect(periksaNamaAnalisis('   '), 'Isi nama analisis.');
    expect(periksaNamaAnalisis('Ulasan Gojek Juli'), isNull);
    expect(periksaNamaAnalisis('a' * 100), isNull);
    // Spasi di ujung tidak ikut dihitung karena akan dibuang.
    expect(periksaNamaAnalisis(' ${'a' * 100} '), isNull);
    expect(
      periksaNamaAnalisis('a' * 101),
      'Nama analisis paling banyak 100 karakter.',
    );
  });

  test('nama aplikasi wajib diisi dan paling banyak 50 karakter', () {
    expect(periksaNamaAplikasi(''), 'Isi nama aplikasi.');
    expect(periksaNamaAplikasi('Gojek'), isNull);
    expect(periksaNamaAplikasi('a' * 50), isNull);
    expect(
      periksaNamaAplikasi('a' * 51),
      'Nama aplikasi paling banyak 50 karakter.',
    );
  });

  test('huruf di luar ASCII dihitung satu karakter', () {
    // "é" adalah satu karakter walaupun disimpan dua byte di UTF-8.
    expect(periksaNamaAplikasi('é' * 50), isNull);
    expect(periksaNamaAplikasi('😀' * 50), isNull);
    expect(periksaNamaAplikasi('😀' * 51), isNotNull);
  });
}
