// Menguji penyimpanan status onboarding dengan shared_preferences.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/pembuka/model/penyimpanan_onboarding.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mendaftarkan semua pengujian di file ini.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('pemasangan baru dianggap belum melihat onboarding', () async {
    expect(await PenyimpananOnboardingLokal().sudahSelesai(), isFalse);
  });

  test('status selesai terbaca lagi oleh penyimpanan yang baru', () async {
    await PenyimpananOnboardingLokal().tandaiSelesai();

    expect(await PenyimpananOnboardingLokal().sudahSelesai(), isTrue);
  });
}
