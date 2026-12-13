// Menguji logika Beranda dan Daftar Analisis tanpa layar.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis_contoh.dart';
import 'package:reviewinsight/fitur/analisis/presenter/presenter_daftar_analisis.dart';
import 'package:reviewinsight/fitur/analisis/tampilan/kontrak_analisis.dart';
import 'package:reviewinsight/fitur/beranda/presenter/presenter_beranda.dart';
import 'package:reviewinsight/fitur/beranda/tampilan/kontrak_beranda.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan untuk kedua halaman. Semua perintah dicatat berurutan.
class _TampilanPencatat implements TampilanDaftarAnalisis, TampilanBeranda {
  /// Urutan perintah yang diterima.
  final perintah = <String>[];

  /// Jawaban pengguna pada pertanyaan hapus.
  bool setuju = true;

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

  /// Mencatat nama analisis. Tanda * berarti sedang dihapus.
  @override
  void tampilkanDaftar(
    List<Analisis> daftar, {
    required Set<int> sedangDihapus,
  }) => perintah.add(
    [
      for (final a in daftar)
        '${a.nama}${sedangDihapus.contains(a.id) ? '*' : ''}',
    ].join(', '),
  );

  /// Mencatat pencarian tanpa hasil.
  @override
  void tampilkanTidakCocok() => perintah.add('tidak cocok');

  /// Mencatat pertanyaan hapus, lalu menjawab sesuai [setuju].
  @override
  Future<bool> konfirmasiHapus(Analisis analisis) async {
    perintah.add('yakin hapus ${analisis.nama}?');
    return setuju;
  }

  /// Mencatat ringkasan di Beranda.
  @override
  void tampilkanRingkasan(
    Analisis terbaru,
    HasilSentimen hasil, {
    required int belumSelesai,
    required bool dataContoh,
  }) => perintah.add(
    'ringkasan ${terbaru.nama} ${hasil.total}, $belumSelesai belum selesai'
    '${dataContoh ? ', contoh' : ''}',
  );

  /// Mencatat Beranda tanpa hasil.
  @override
  void tampilkanBelumAdaHasil({required int belumSelesai}) =>
      perintah.add('belum ada hasil, $belumSelesai belum selesai');
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  const hasil = HasilSentimen(positif: 6, netral: 3, negatif: 1);
  late _TampilanPencatat tampilan;
  late LayananAnalisisPalsu layanan;

  setUp(() {
    tampilan = _TampilanPencatat();
    layanan = LayananAnalisisPalsu([
      buatAnalisis(3, 'Ulasan DANA', const Diproses()),
      buatAnalisis(2, 'Ulasan Gojek', const Selesai(hasil)),
      buatAnalisis(1, 'Transportasi', const Selesai(hasil), aplikasi: 'Grab'),
    ]);
  });

  group('daftar analisis', () {
    late PresenterDaftarAnalisis presenter;

    setUp(
      () => presenter = PresenterDaftarAnalisis(
        tampilan: tampilan,
        layanan: layanan,
      ),
    );

    /// Memuat daftar, lalu melupakan perintah yang sudah tercatat.
    Future<void> muatDulu() async {
      await presenter.muat();
      tampilan.perintah.clear();
    }

    test('memuat lalu menampilkan data', () async {
      await presenter.muat();

      expect(tampilan.perintah, [
        'memuat',
        'Ulasan DANA, Ulasan Gojek, Transportasi',
      ]);
    });

    test('daftar kosong menampilkan keadaan kosong', () async {
      layanan.data.clear();

      await presenter.muat();

      expect(tampilan.perintah, ['memuat', 'kosong']);
    });

    test('gagal memuat dapat dicoba lagi', () async {
      layanan.kesalahan = TimeoutException('server lambat');
      await presenter.muat();
      expect(tampilan.perintah, ['memuat', 'gagal']);

      layanan.kesalahan = null;
      await presenter.muat();

      expect(tampilan.perintah.skip(2), [
        'memuat',
        'Ulasan DANA, Ulasan Gojek, Transportasi',
      ]);
    });

    test('memuat ulang tidak mengosongkan layar', () async {
      await muatDulu();
      layanan.data.removeAt(0);

      await presenter.muat();

      expect(tampilan.perintah, ['Ulasan Gojek, Transportasi']);
    });

    test('memuat ulang yang gagal mempertahankan data lama', () async {
      await muatDulu();
      layanan.kesalahan = TimeoutException('server lambat');

      await presenter.muat();

      expect(tampilan.perintah, hasLength(1));
      expect(tampilan.perintah.single, startsWith('pesan: '));
    });

    test('pencarian mengabaikan huruf besar dan spasi di ujung', () async {
      await muatDulu();

      presenter.cari('  GOJEK ');

      expect(tampilan.perintah, ['Ulasan Gojek']);
    });

    test('pencarian juga memeriksa nama aplikasi', () async {
      await muatDulu();

      presenter.cari('grab');

      expect(tampilan.perintah, ['Transportasi']);
    });

    test('pencarian tanpa hasil dibedakan dari daftar kosong', () async {
      await muatDulu();

      presenter.cari('tidak ada');
      presenter.cari('');

      expect(tampilan.perintah, [
        'tidak cocok',
        'Ulasan DANA, Ulasan Gojek, Transportasi',
      ]);
    });

    test('membatalkan konfirmasi tidak menghapus apa pun', () async {
      await muatDulu();
      tampilan.setuju = false;

      await presenter.hapus(layanan.data.first);

      expect(layanan.dihapus, isEmpty);
      expect(tampilan.perintah, ['yakin hapus Ulasan DANA?']);
    });

    test('hapus menandai kartu, lalu menghilangkannya', () async {
      await muatDulu();

      await presenter.hapus(layanan.data.first);

      expect(layanan.dihapus, [3]);
      expect(tampilan.perintah, [
        'yakin hapus Ulasan DANA?',
        'Ulasan DANA*, Ulasan Gojek, Transportasi',
        'Ulasan Gojek, Transportasi',
        'pesan: Analisis dihapus.',
      ]);
    });

    test('hapus yang gagal mengembalikan kartu', () async {
      await muatDulu();
      final sasaran = layanan.data.first;
      layanan.kesalahan = TimeoutException('server lambat');

      await presenter.hapus(sasaran);

      expect(tampilan.perintah.skip(2), [
        'Ulasan DANA, Ulasan Gojek, Transportasi',
        'pesan: Analisis gagal dihapus. Coba lagi.',
      ]);
    });

    test('analisis yang sudah tidak ada dihilangkan dari daftar', () async {
      await muatDulu();
      final sasaran = layanan.data.first;
      layanan.kesalahan = const GagalAnalisis(
        JenisGagalAnalisis.tidakDitemukan,
      );

      await presenter.hapus(sasaran);

      expect(tampilan.perintah.skip(2), [
        'Ulasan Gojek, Transportasi',
        'pesan: Analisis ini sudah tidak ada.',
      ]);
    });

    test('ketukan ganda hanya menghapus satu kali', () async {
      await muatDulu();
      final sasaran = layanan.data.first;

      await Future.wait([presenter.hapus(sasaran), presenter.hapus(sasaran)]);

      expect(layanan.dihapus, [3]);
    });

    test('menghapus yang terakhir menampilkan keadaan kosong', () async {
      layanan.data.removeRange(1, 3);
      await muatDulu();

      await presenter.hapus(layanan.data.single);

      expect(tampilan.perintah, contains('kosong'));
    });

    test('jawaban lama tidak memunculkan kartu yang sudah dihapus', () async {
      await muatDulu();
      final sasaran = layanan.data.first;
      // Pemuatan ulang berangkat sebelum hapus, tetapi dijawab sesudahnya.
      layanan.penahan = Completer();
      final muatUlang = presenter.muat();
      final penahan = layanan.penahan!;
      layanan.penahan = null;
      await presenter.hapus(sasaran);
      tampilan.perintah.clear();

      penahan.complete();
      await muatUlang;

      expect(tampilan.perintah, isEmpty);
    });

    test('halaman yang sudah ditutup tidak diperintah lagi', () async {
      layanan.penahan = Completer();
      final proses = presenter.muat();
      tampilan.perintah.clear();
      presenter.tutup();

      layanan.penahan!.complete();
      await proses;

      expect(tampilan.perintah, isEmpty);
    });
  });

  group('beranda', () {
    late PresenterBeranda presenter;

    setUp(
      () => presenter = PresenterBeranda(tampilan: tampilan, layanan: layanan),
    );

    test('memakai analisis selesai yang terbaru', () async {
      await presenter.muat();

      expect(tampilan.perintah, [
        'memuat',
        'ringkasan Ulasan Gojek 10, 1 belum selesai',
      ]);
    });

    test('analisis yang gagal tidak dihitung belum selesai', () async {
      layanan.data[0] = buatAnalisis(3, 'Ulasan DANA', const Gagal('Terhenti'));

      await presenter.muat();

      expect(tampilan.perintah.last, endsWith(' 0 belum selesai'));
    });

    test('tanpa analisis selesai, angka tidak ditampilkan', () async {
      layanan.data
        ..removeRange(1, 3)
        ..add(buatAnalisis(1, 'Ulasan BRImo', const Menunggu()));

      await presenter.muat();

      expect(tampilan.perintah.last, 'belum ada hasil, 2 belum selesai');
    });

    test('akun tanpa analisis menampilkan keadaan kosong', () async {
      layanan.data.clear();

      await presenter.muat();

      expect(tampilan.perintah, ['memuat', 'kosong']);
    });

    test('gagal memuat menampilkan keadaan gagal', () async {
      layanan.kesalahan = TimeoutException('server lambat');

      await presenter.muat();

      expect(tampilan.perintah, ['memuat', 'gagal']);
    });

    test('layanan contoh ditandai sebagai data contoh', () async {
      await PresenterBeranda(
        tampilan: tampilan,
        layanan: LayananAnalisisContoh(
          penggunaAktif: () => penggunaDemo,
          jeda: Duration.zero,
        ),
      ).muat();

      expect(
        tampilan.perintah.last,
        'ringkasan Ulasan Gojek 1250, 2 belum selesai, contoh',
      );
    });
  });
}
