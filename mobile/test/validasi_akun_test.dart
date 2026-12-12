// Menguji aturan isian formulir akun.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/validasi_akun.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  group('email', () {
    for (final benar in [
      'nama@contoh.com',
      'nama.lengkap+uji@mail.contoh.co.id',
      '  nama@contoh.com ',
    ]) {
      test('menerima "$benar"', () => expect(periksaEmail(benar), isNull));
    }

    for (final salah in [
      '',
      '   ',
      'nama',
      'nama@',
      '@contoh.com',
      'nama@contoh',
      'na ma@contoh.com',
      'nama@contoh..com',
      'a@b@contoh.com',
    ]) {
      test('menolak "$salah"', () => expect(periksaEmail(salah), isNotNull));
    }

    test('spasi dan huruf besar dirapikan', () {
      expect(rapikanEmail('  Nama@Contoh.COM '), 'nama@contoh.com');
    });
  });

  test('nama yang hanya berisi spasi ditolak', () {
    expect(periksaNama('   '), isNotNull);
    expect(periksaNama('Ilham'), isNull);
  });

  test('kata sandi baru diterima mulai dari 8 karakter', () {
    expect(periksaSandiBaru('1234567'), isNotNull);
    expect(periksaSandiBaru('12345678'), isNull);
  });

  test('kata sandi saat masuk hanya wajib terisi', () {
    expect(periksaSandiMasuk(''), isNotNull);
    expect(periksaSandiMasuk('123'), isNull);
  });

  test('konfirmasi harus sama persis', () {
    expect(periksaKonfirmasi('rahasia123', 'rahasia123'), isNull);
    expect(periksaKonfirmasi('rahasia123', 'Rahasia123'), isNotNull);
    expect(periksaKonfirmasi('', ''), isNotNull);
  });

  test('kode harus tepat 6 angka', () {
    expect(periksaKode('123456'), isNull);
    expect(periksaKode('12345'), isNotNull);
    expect(periksaKode('1234567'), isNotNull);
    expect(periksaKode('12a456'), isNotNull);
  });
}
