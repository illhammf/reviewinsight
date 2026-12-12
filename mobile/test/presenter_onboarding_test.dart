// Menguji perpindahan halaman dan penyelesaian onboarding.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/pembuka/presenter/presenter_onboarding.dart';
import 'package:reviewinsight/fitur/pembuka/tampilan/kontrak_onboarding.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan yang mencatat perintah dari presenter.
class _TampilanPencatat implements TampilanOnboarding {
  /// Urutan perintah yang diterima.
  final perintah = <String>[];

  /// Mencatat perintah menggeser halaman.
  @override
  void geserKe(int indeks) => perintah.add('geser $indeks');

  /// Mencatat perintah memperbarui titik indikator dan teks tombol.
  @override
  void perbaruiPosisi({required int indeks, required bool halamanTerakhir}) =>
      perintah.add('posisi $indeks terakhir=$halamanTerakhir');

  /// Mencatat perintah membuka halaman masuk.
  @override
  void bukaMasuk() => perintah.add('masuk');
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  late _TampilanPencatat tampilan;
  late PenyimpananPalsu penyimpanan;
  late PresenterOnboarding presenter;

  setUp(() {
    tampilan = _TampilanPencatat();
    penyimpanan = PenyimpananPalsu();
    presenter = PresenterOnboarding(
      tampilan: tampilan,
      penyimpanan: penyimpanan,
      jumlahHalaman: 3,
    );
  });

  test('lanjut dari halaman pertama menggeser ke halaman kedua', () async {
    await presenter.lanjut();

    expect(tampilan.perintah, ['geser 1']);
    expect(penyimpanan.selesai, isFalse);
  });

  test('hanya halaman ketiga yang ditandai sebagai terakhir', () {
    presenter
      ..halamanBerubah(1)
      ..halamanBerubah(2);

    expect(tampilan.perintah, [
      'posisi 1 terakhir=false',
      'posisi 2 terakhir=true',
    ]);
  });

  test('lanjut dari halaman terakhir menyimpan status lalu masuk', () async {
    presenter.halamanBerubah(2);
    tampilan.perintah.clear();

    await presenter.lanjut();

    expect(penyimpanan.selesai, isTrue);
    expect(tampilan.perintah, ['masuk']);
  });

  test('lewati dari halaman pertama menyimpan status lalu masuk', () async {
    await presenter.lewati();

    expect(penyimpanan.selesai, isTrue);
    expect(tampilan.perintah, ['masuk']);
  });

  test('ketukan ganda hanya membuka halaman masuk satu kali', () async {
    await Future.wait([presenter.lewati(), presenter.lewati()]);

    expect(tampilan.perintah, ['masuk']);
  });

  test('gagal menyimpan tidak menahan pengguna di onboarding', () async {
    presenter = PresenterOnboarding(
      tampilan: tampilan,
      penyimpanan: PenyimpananPalsu(gagal: true),
      jumlahHalaman: 3,
    );

    await presenter.lewati();

    expect(tampilan.perintah, ['masuk']);
  });

  test('tidak memerintah tampilan yang sudah ditutup', () async {
    final proses = presenter.lewati();
    presenter.tutup();
    await proses;

    expect(tampilan.perintah, isEmpty);
  });
}
