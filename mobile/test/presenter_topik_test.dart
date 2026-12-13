// Menguji logika menu Topik dan halaman Detail Topik tanpa layar.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/detail_topik.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/ulasan.dart';
import 'package:reviewinsight/fitur/topik/presenter/presenter_detail_topik.dart';
import 'package:reviewinsight/fitur/topik/presenter/presenter_topik_terbaru.dart';
import 'package:reviewinsight/fitur/topik/tampilan/kontrak_topik.dart';

import 'bantuan_uji.dart';
import 'presenter_detail_analisis_test.dart' show ringkasTopik;

/// Tampilan tiruan untuk menu Topik. Semua perintah dicatat berurutan.
class _TampilanTopik implements TampilanTopikTerbaru {
  /// Urutan perintah yang diterima.
  final perintah = <String>[];

  /// Mencatat keadaan memuat.
  @override
  void tampilkanMemuat() => perintah.add('memuat');

  /// Mencatat keadaan kosong.
  @override
  void tampilkanKosong() => perintah.add('kosong');

  /// Mencatat keadaan gagal.
  @override
  void tampilkanGagal() => perintah.add('gagal');

  /// Mencatat pesan singkat.
  @override
  void tampilkanPesan(String pesan) => perintah.add('pesan: $pesan');

  /// Mencatat keadaan belum ada analisis yang selesai.
  @override
  void tampilkanBelumAdaHasil() => perintah.add('belum ada hasil');

  /// Mencatat nama analisis dan topiknya.
  @override
  void tampilkanTopik(
    Analisis analisis,
    TopikKeluhan topik, {
    required bool dataContoh,
  }) => perintah.add(
    '${analisis.nama}: ${ringkasTopik(topik)}${dataContoh ? ', contoh' : ''}',
  );
}

/// Tampilan tiruan untuk Detail Topik.
class _TampilanDetailTopik implements TampilanDetailTopik {
  /// Urutan perintah yang diterima.
  final perintah = <String>[];

  /// Mencatat keadaan memuat.
  @override
  void tampilkanMemuat() => perintah.add('memuat');

  /// Mencatat keadaan gagal.
  @override
  void tampilkanGagal() => perintah.add('gagal');

  /// Mencatat topik yang tidak ditemukan.
  @override
  void tampilkanTidakDitemukan() => perintah.add('tidak ditemukan');

  /// Mencatat kata kunci dan banyaknya contoh ulasan.
  @override
  void tampilkanDetail(DetailTopik detail) => perintah.add(
    '${detail.kataKunci.join(', ')} | ${detail.contohUlasan.length} contoh',
  );
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  const hasil = HasilSentimen(positif: 60, netral: 20, negatif: 20);
  final topikGojek = RincianAnalisis(
    topik: TopikDibentuk(
      daftar: [buatTopik(21, 'Login', 12), buatTopik(22, 'Bayar', 8)],
      jumlahNegatif: 20,
    ),
  );
  late LayananAnalisisPalsu layanan;

  setUp(() {
    layanan = LayananAnalisisPalsu([
      buatAnalisis(3, 'Ulasan DANA', const Diproses()),
      buatAnalisis(2, 'Ulasan Gojek', const Selesai(hasil)),
      buatAnalisis(1, 'Ulasan Grab', const Selesai(hasil)),
    ]);
    layanan.rincian[2] = topikGojek;
    layanan.rincian[1] = const RincianAnalisis(
      topik: TopikTidakDibentuk(jumlahNegatif: 20),
    );
  });

  group('menu topik', () {
    late _TampilanTopik tampilan;
    late PresenterTopikTerbaru presenter;

    setUp(() {
      tampilan = _TampilanTopik();
      presenter = PresenterTopikTerbaru(tampilan: tampilan, layanan: layanan);
    });

    test(
      'memakai analisis selesai yang terbaru, sama seperti Beranda',
      () async {
        await presenter.muat();

        expect(tampilan.perintah, [
          'memuat',
          'Ulasan Gojek: topik Login, Bayar',
        ]);
      },
    );

    test('topik yang tidak dibentuk tetap diteruskan', () async {
      layanan.data.removeAt(1);

      await presenter.muat();

      expect(tampilan.perintah.last, 'Ulasan Grab: topik belum dibentuk');
    });

    test('akun tanpa analisis menampilkan keadaan kosong', () async {
      layanan.data.clear();

      await presenter.muat();

      expect(tampilan.perintah, ['memuat', 'kosong']);
    });

    test('tanpa analisis selesai, topik tidak dimuat', () async {
      layanan.data.removeRange(1, 3);

      await presenter.muat();

      expect(tampilan.perintah, ['memuat', 'belum ada hasil']);
    });

    test('gagal memuat daftar menampilkan keadaan gagal', () async {
      layanan.kesalahan = TimeoutException('server lambat');

      await presenter.muat();

      expect(tampilan.perintah, ['memuat', 'gagal']);
    });

    test('gagal memuat topik dapat dicoba lagi', () async {
      layanan.kesalahanRincian = TimeoutException('server lambat');
      await presenter.muat();
      expect(tampilan.perintah, ['memuat', 'gagal']);

      layanan.kesalahanRincian = null;
      await presenter.muat();

      expect(tampilan.perintah.skip(2), [
        'memuat',
        'Ulasan Gojek: topik Login, Bayar',
      ]);
    });

    test('memuat ulang yang gagal mempertahankan topik', () async {
      await presenter.muat();
      tampilan.perintah.clear();
      layanan.kesalahanRincian = TimeoutException('server lambat');

      await presenter.muat();

      expect(tampilan.perintah, hasLength(1));
      expect(tampilan.perintah.single, startsWith('pesan: '));
    });

    test('setelah analisis terbaru dihapus, memakai yang berikutnya', () async {
      await presenter.muat();
      layanan.data.removeAt(1);

      await presenter.muat();

      expect(tampilan.perintah.last, 'Ulasan Grab: topik belum dibentuk');
    });

    test('jawaban topik lama diabaikan', () async {
      layanan.penahanRincian = Completer();
      final pertama = presenter.muat();
      // Menunggu sampai permintaan topik pertama berangkat.
      await pumpEventQueue();
      final penahan = layanan.penahanRincian!;
      layanan.penahanRincian = null;
      layanan.data.removeAt(1);
      await presenter.muat();
      final sebelum = [...tampilan.perintah];

      penahan.complete();
      await pertama;

      expect(tampilan.perintah, sebelum);
      expect(tampilan.perintah.last, 'Ulasan Grab: topik belum dibentuk');
    });

    test('halaman yang sudah ditutup tidak diperintah lagi', () async {
      layanan.penahanRincian = Completer();
      final proses = presenter.muat();
      await pumpEventQueue();
      tampilan.perintah.clear();
      presenter.tutup();

      layanan.penahanRincian!.complete();
      await proses;
      await pumpEventQueue();

      expect(tampilan.perintah, isEmpty);
    });

    test('layanan contoh ditandai sebagai data contoh', () async {
      await PresenterTopikTerbaru(
        tampilan: tampilan,
        layanan: LayananAnalisisContoh(
          penggunaAktif: () => penggunaDemo,
          jeda: Duration.zero,
        ),
      ).muat();

      expect(
        tampilan.perintah.last,
        'Ulasan Gojek: topik Masalah Login, Performa Aplikasi, Fitur '
        'Pembayaran, Tampilan & Desain, contoh',
      );
    });
  });

  group('detail topik', () {
    late _TampilanDetailTopik tampilan;
    late PresenterDetailTopik presenter;

    setUp(() {
      tampilan = _TampilanDetailTopik();
      layanan.detailTopik[21] = const DetailTopik(
        kataKunci: ['login', 'otp'],
        contohUlasan: [
          Ulasan(id: 1, teks: 'Tidak bisa login.', sentimen: Sentimen.negatif),
          Ulasan(
            id: 2,
            teks: 'OTP lama.',
            sentimen: Sentimen.negatif,
            rating: 1,
          ),
        ],
      );
      presenter = PresenterDetailTopik(
        tampilan: tampilan,
        layanan: layanan,
        idTopik: 21,
      );
    });

    test('memuat lalu menampilkan kata kunci dan contoh ulasan', () async {
      await presenter.muat();

      expect(tampilan.perintah, ['memuat', 'login, otp | 2 contoh']);
    });

    test('gagal memuat dapat dicoba lagi', () async {
      layanan.kesalahanRincian = TimeoutException('server lambat');
      await presenter.muat();
      layanan.kesalahanRincian = null;
      await presenter.muat();

      expect(tampilan.perintah, [
        'memuat',
        'gagal',
        'memuat',
        'login, otp | 2 contoh',
      ]);
    });

    test('topik yang sudah tidak ada', () async {
      layanan.detailTopik.clear();

      await presenter.muat();

      expect(tampilan.perintah, ['memuat', 'tidak ditemukan']);
    });

    test('topik milik akun lain ditolak oleh layanan', () async {
      layanan.kesalahanRincian = const GagalAnalisis(
        JenisGagalAnalisis.tidakDitemukan,
      );

      await presenter.muat();

      expect(tampilan.perintah.last, 'tidak ditemukan');
    });
  });
}
