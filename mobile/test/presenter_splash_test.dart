// Menguji keputusan splash: kapan pindah dan ke halaman mana.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/pembuka/presenter/presenter_splash.dart';
import 'package:reviewinsight/fitur/pembuka/tampilan/kontrak_splash.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan yang mencatat perintah dari presenter.
class _TampilanPencatat implements TampilanSplash {
  /// Urutan perintah yang diterima.
  final perintah = <String>[];

  /// Mencatat perintah membuka onboarding.
  @override
  void bukaOnboarding() => perintah.add('onboarding');

  /// Mencatat perintah membuka halaman masuk.
  @override
  void bukaMasuk() => perintah.add('masuk');
}

/// Mendaftarkan semua pengujian di file ini.
///
/// Memakai testWidgets karena waktunya bisa dimajukan tanpa menunggu sungguhan.
void main() {
  const durasi = Duration(seconds: 2);
  late _TampilanPencatat tampilan;

  /// Membuat presenter dengan tampilan pencatat dan [penyimpanan] tertentu.
  PresenterSplash buat(PenyimpananPalsu penyimpanan) => PresenterSplash(
    tampilan: tampilan,
    penyimpanan: penyimpanan,
    durasi: durasi,
  );

  setUp(() => tampilan = _TampilanPencatat());

  testWidgets('menunggu durasi habis sebelum pindah halaman', (tester) async {
    buat(PenyimpananPalsu()).mulai();

    await tester.pump(const Duration(milliseconds: 1999));
    expect(tampilan.perintah, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    expect(tampilan.perintah, ['onboarding']);
  });

  testWidgets('pengguna lama langsung ke halaman masuk', (tester) async {
    buat(PenyimpananPalsu(selesai: true)).mulai();

    await tester.pump(durasi);

    expect(tampilan.perintah, ['masuk']);
  });

  testWidgets('penyimpanan rusak tetap membuka onboarding', (tester) async {
    buat(PenyimpananPalsu(gagal: true)).mulai();

    await tester.pump(durasi);

    expect(tampilan.perintah, ['onboarding']);
  });

  testWidgets('tidak pindah halaman setelah splash ditutup', (tester) async {
    final presenter = buat(PenyimpananPalsu())..mulai();

    presenter.tutup();
    await tester.pump(durasi * 2);

    expect(tampilan.perintah, isEmpty);
  });
}
