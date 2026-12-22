// Menguji logika Status Proses: bertanya berkala dan kapan berhenti.
//
// Memakai testWidgets walaupun tidak ada widget, karena di dalamnya waktu
// bisa dimajukan dengan tester.pump tanpa benar-benar menunggu 3 detik.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/unggah/presenter/presenter_status_proses.dart';
import 'package:reviewinsight/fitur/unggah/tampilan/kontrak_unggah.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan yang mencatat semua perintah.
class _TampilanPencatat implements TampilanStatusProses {
  /// Urutan perintah, misalnya `Diproses` atau `Menunggu (gangguan)`.
  final perintah = <String>[];

  /// Mencatat status yang ditampilkan.
  @override
  void tampilkanStatus(Analisis analisis, {required bool gangguan}) => perintah
      .add('${analisis.status.runtimeType}${gangguan ? ' (gangguan)' : ''}');

  /// Mencatat keadaan tidak ditemukan.
  @override
  void tampilkanTidakDitemukan() => perintah.add('tidak ditemukan');
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  late _TampilanPencatat tampilan;
  late LayananAnalisisPalsu layanan;
  late PresenterStatusProses presenter;

  /// Mengganti status analisis nomor 5 di layanan.
  void ubahStatus(StatusAnalisis status) =>
      layanan.data[0] = buatAnalisis(5, 'Ulasan DANA', status);

  /// Membuat presenter untuk analisis nomor 5 berstatus [status], lalu
  /// memulainya.
  void mulai([StatusAnalisis status = const Menunggu()]) {
    tampilan = _TampilanPencatat();
    layanan = LayananAnalisisPalsu([buatAnalisis(5, 'Ulasan DANA', status)]);
    presenter = PresenterStatusProses(
      tampilan: tampilan,
      layanan: layanan,
      analisis: layanan.data[0],
    )..mulai();
  }

  /// Mendaftarkan uji bernama [nama] yang menutup presenter di akhir, seperti
  /// halaman yang ditutup. Tanpa ini, pewaktu yang masih berjalan membuat
  /// pengujian gagal.
  void uji(String nama, Future<void> Function(WidgetTester tester) isi) =>
      testWidgets(nama, (tester) async {
        await isi(tester);
        presenter.tutup();
      });

  /// Memajukan waktu selama [detik] detik.
  Future<void> tunggu(WidgetTester tester, num detik) =>
      tester.pump(Duration(milliseconds: (detik * 1000).round()));

  uji('bertanya setiap 3 detik sampai Selesai', (tester) async {
    mulai();
    expect(tampilan.perintah, ['Menunggu']);

    await tunggu(tester, 2.999);
    expect(layanan.permintaanAnalisis, isEmpty);
    await tunggu(tester, 0.001);
    expect(layanan.permintaanAnalisis, [5]);

    ubahStatus(const Diproses());
    await tunggu(tester, 3);
    ubahStatus(const Selesai(HasilSentimen(positif: 1, netral: 0, negatif: 0)));
    await tunggu(tester, 3);
    await tunggu(tester, 30);

    expect(tampilan.perintah, ['Menunggu', 'Menunggu', 'Diproses', 'Selesai']);
    expect(layanan.permintaanAnalisis, hasLength(3));
    expect(presenter.analisis.status, isA<Selesai>());
  });

  uji('berhenti bertanya saat Gagal', (tester) async {
    mulai(const Diproses());

    ubahStatus(const Gagal('Proses terhenti.'));
    await tunggu(tester, 3);
    await tunggu(tester, 30);

    expect(tampilan.perintah, ['Diproses', 'Gagal']);
    expect(layanan.permintaanAnalisis, hasLength(1));
  });

  uji('analisis yang sudah Gagal tidak ditanyakan', (tester) async {
    mulai(const Gagal('Proses terhenti.'));

    await tunggu(tester, 30);

    expect(tampilan.perintah, ['Gagal']);
    expect(layanan.permintaanAnalisis, isEmpty);
  });

  uji('berhenti bertanya setelah halaman ditutup', (tester) async {
    mulai();

    presenter.tutup();
    await tunggu(tester, 30);

    expect(layanan.permintaanAnalisis, isEmpty);
  });

  uji('jawaban yang datang setelah ditutup diabaikan', (tester) async {
    mulai();
    layanan.penahanAnalisis = Completer();
    await tunggu(tester, 3);

    presenter.tutup();
    layanan.penahanAnalisis!.complete();
    await tunggu(tester, 30);

    expect(tampilan.perintah, ['Menunggu']);
    expect(layanan.permintaanAnalisis, hasLength(1));
  });

  uji('gangguan sementara: status lama tetap tampil, lalu dicoba lagi', (
    tester,
  ) async {
    mulai();
    layanan.kesalahanAnalisis = TimeoutException('putus');

    await tunggu(tester, 3);
    expect(tampilan.perintah.last, 'Menunggu (gangguan)');

    layanan.kesalahanAnalisis = null;
    ubahStatus(const Diproses());
    await tunggu(tester, 3);
    expect(tampilan.perintah.last, 'Diproses');
  });

  uji('analisis yang dihapus menampilkan tidak ditemukan', (tester) async {
    mulai();

    layanan.data.clear();
    await tunggu(tester, 3);
    await tunggu(tester, 30);

    expect(tampilan.perintah, ['Menunggu', 'tidak ditemukan']);
    expect(layanan.permintaanAnalisis, hasLength(1));
  });

  uji('berhenti di latar belakang dan langsung bertanya saat kembali', (
    tester,
  ) async {
    mulai();

    presenter.jeda();
    await tunggu(tester, 30);
    expect(layanan.permintaanAnalisis, isEmpty);

    presenter.lanjut();
    await tunggu(tester, 0);
    expect(layanan.permintaanAnalisis, hasLength(1));
    await tunggu(tester, 3);
    expect(layanan.permintaanAnalisis, hasLength(2));
  });

  uji('lanjut tanpa jeda tidak menambah pertanyaan', (tester) async {
    mulai();

    presenter.lanjut();
    await tunggu(tester, 3);

    expect(layanan.permintaanAnalisis, hasLength(1));
  });

  uji('lanjut setelah selesai tidak bertanya lagi', (tester) async {
    mulai(const Selesai(HasilSentimen(positif: 1, netral: 0, negatif: 0)));

    presenter
      ..jeda()
      ..lanjut();
    await tunggu(tester, 30);

    expect(layanan.permintaanAnalisis, isEmpty);
  });

  uji('jawaban lama dibuang jika sudah ada pertanyaan baru', (tester) async {
    mulai();
    layanan.penahanAnalisis = Completer();
    // Pertanyaan pertama dijawab Menunggu, tetapi jawabannya ditahan.
    await tunggu(tester, 3);
    ubahStatus(const Diproses());
    // Kembali dari latar belakang memicu pertanyaan kedua, dijawab Diproses.
    presenter
      ..jeda()
      ..lanjut();

    layanan.penahanAnalisis!.complete();
    await tunggu(tester, 0);

    expect(tampilan.perintah, ['Menunggu', 'Diproses']);
  });
}
