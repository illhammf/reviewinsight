// Menguji penyimpanan email untuk pilihan "Ingat saya".

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/penyimpanan_email.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('email tersimpan terbaca lagi oleh penyimpanan yang baru', () async {
    await PenyimpananEmailLokal().simpan('ilham@contoh.com');

    expect(await PenyimpananEmailLokal().baca(), 'ilham@contoh.com');
  });

  test('email hilang setelah dihapus', () async {
    await PenyimpananEmailLokal().simpan('ilham@contoh.com');
    await PenyimpananEmailLokal().hapus();

    expect(await PenyimpananEmailLokal().baca(), isNull);
  });
}
