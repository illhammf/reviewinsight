// Menguji logika halaman Detail Analisis tanpa layar.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';
import 'package:reviewinsight/fitur/analisis/presenter/presenter_detail_analisis.dart';
import 'package:reviewinsight/fitur/analisis/tampilan/kontrak_detail_analisis.dart';

import 'bantuan_uji.dart';

/// Meringkas topik menjadi tulisan pendek untuk dicatat.
String ringkasTopik(TopikKeluhan topik) => switch (topik) {
  TopikDibentuk(:final daftar) =>
    'topik ${daftar.map((t) => t.nama).join(', ')}',
  TopikTidakDibentuk() => 'topik belum dibentuk',
};

/// Tampilan tiruan yang mencatat semua perintah berurutan.
class _TampilanPencatat implements TampilanDetailAnalisis {
  /// Urutan perintah yang diterima.
  final perintah = <String>[];

  /// Mencatat keadaan memuat.
  @override
  void tampilkanMemuat() => perintah.add('memuat');

  /// Mencatat keadaan gagal.
  @override
  void tampilkanGagal() => perintah.add('gagal');

  /// Mencatat analisis yang tidak ditemukan.
  @override
  void tampilkanTidakDitemukan() => perintah.add('tidak ditemukan');

  /// Mencatat intisari, topik, dan keadaan tren.
  @override
  void tampilkanRincian({
    required String intisari,
    required TopikKeluhan topik,
    required KeadaanTren tren,
  }) => perintah.add(
    'rincian | $intisari | ${ringkasTopik(topik)} | '
    '${tren is TrenTampil ? 'tren' : 'tanpa tren'}',
  );
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  const hasil = HasilSentimen(positif: 60, netral: 20, negatif: 20);
  final gojek = buatAnalisis(2, 'Ulasan Gojek', const Selesai(hasil));
  late _TampilanPencatat tampilan;
  late LayananAnalisisPalsu layanan;
  late PresenterDetailAnalisis presenter;

  setUp(() {
    tampilan = _TampilanPencatat();
    layanan = LayananAnalisisPalsu([gojek]);
    layanan.rincian[2] = RincianAnalisis(
      topik: TopikDibentuk(
        daftar: [buatTopik(21, 'Login', 12), buatTopik(22, 'Bayar', 8)],
        jumlahNegatif: 20,
      ),
      tren: Tren(
        titik: [
          TitikTren(
            mulai: DateTime(2025, 6, 1),
            positif: 30,
            netral: 10,
            negatif: 10,
          ),
          TitikTren(
            mulai: DateTime(2025, 6, 8),
            positif: 30,
            netral: 10,
            negatif: 10,
          ),
        ],
        jumlahBertanggal: 100,
      ),
    );
    presenter = PresenterDetailAnalisis(
      tampilan: tampilan,
      layanan: layanan,
      analisis: gojek,
      hasil: hasil,
    );
  });

  test('memuat lalu menampilkan rincian', () async {
    await presenter.muat();

    expect(tampilan.perintah, [
      'memuat',
      'rincian | Sebagian besar ulasan bernada positif (60%). Keluhan yang '
          'paling sering muncul adalah Login, yaitu 60% dari ulasan negatif. | '
          'topik Login, Bayar | tren',
    ]);
  });

  test('gagal memuat dapat dicoba lagi', () async {
    layanan.kesalahanRincian = TimeoutException('server lambat');
    await presenter.muat();
    expect(tampilan.perintah, ['memuat', 'gagal']);

    layanan.kesalahanRincian = null;
    await presenter.muat();

    expect(tampilan.perintah, hasLength(4));
    expect(tampilan.perintah[2], 'memuat');
    expect(tampilan.perintah[3], startsWith('rincian'));
  });

  test('analisis yang sudah dihapus tidak ditemukan', () async {
    layanan.rincian.clear();

    await presenter.muat();

    expect(tampilan.perintah, ['memuat', 'tidak ditemukan']);
  });

  test('jawaban lama diabaikan', () async {
    layanan.penahanRincian = Completer();
    final pertama = presenter.muat();
    final penahan = layanan.penahanRincian!;
    layanan.penahanRincian = null;
    layanan.rincian[2] = const RincianAnalisis(
      topik: TopikTidakDibentuk(jumlahNegatif: 20),
    );
    await presenter.muat();
    final sebelum = [...tampilan.perintah];

    penahan.complete();
    await pertama;

    expect(tampilan.perintah, sebelum);
    expect(tampilan.perintah.last, contains('topik belum dibentuk'));
  });

  test('halaman yang sudah ditutup tidak diperintah lagi', () async {
    layanan.penahanRincian = Completer();
    final proses = presenter.muat();
    tampilan.perintah.clear();
    presenter.tutup();

    layanan.penahanRincian!.complete();
    await proses;

    expect(tampilan.perintah, isEmpty);
  });

  test('label data contoh hanya untuk layanan contoh', () {
    expect(presenter.dataContoh, isFalse);
    expect(
      PresenterDetailAnalisis(
        tampilan: tampilan,
        layanan: LayananAnalisisContoh(penggunaAktif: () => penggunaDemo),
        analisis: gojek,
        hasil: hasil,
      ).dataContoh,
      isTrue,
    );
  });

  group('keadaan tren', () {
    /// Membuat tren dengan [jumlahTitik] periode berisi 10 ulasan.
    Tren tren(int jumlahTitik, {int? bertanggal}) => Tren(
      titik: [
        for (var i = 0; i < jumlahTitik; i++)
          TitikTren(
            mulai: DateTime(2025, 6, 1 + i * 7),
            positif: 5,
            netral: 3,
            negatif: 2,
          ),
      ],
      jumlahBertanggal: bertanggal ?? jumlahTitik * 10,
    );

    test('semua ulasan bertanggal menampilkan grafik tanpa catatan', () {
      final keadaan = pilihKeadaanTren(tren(3), totalUlasan: 30);

      expect(keadaan, isA<TrenTampil>());
      expect((keadaan as TrenTampil).catatan, isNull);
    });

    test('sebagian bertanggal diberi catatan', () {
      final keadaan = pilihKeadaanTren(
        tren(2, bertanggal: 520),
        totalUlasan: 650,
      );

      expect(
        (keadaan as TrenTampil).catatan,
        'Dihitung dari 520 ulasan yang memiliki tanggal, dari total 650.',
      );
    });

    test('tanpa tanggal, tren diganti penjelasan', () {
      const alasan =
          'Tren waktu tidak ditampilkan karena file tidak memiliki tanggal '
          'ulasan.';

      expect(
        (pilihKeadaanTren(null, totalUlasan: 30) as TrenTidakTampil).alasan,
        alasan,
      );
      expect(
        (pilihKeadaanTren(tren(0), totalUlasan: 30) as TrenTidakTampil).alasan,
        alasan,
      );
    });

    test('satu periode belum cukup untuk tren', () {
      expect(
        (pilihKeadaanTren(tren(1), totalUlasan: 10) as TrenTidakTampil).alasan,
        'Tren waktu membutuhkan tanggal dari minimal dua periode.',
      );
    });
  });

  test(
    'analisis milik layanan contoh memakai topik dari ulasan negatif',
    () async {
      final layananContoh = LayananAnalisisContoh(
        penggunaAktif: () => penggunaDemo,
        jeda: Duration.zero,
      );
      final daftar = await layananContoh.ambilDaftar();
      final flip = daftar.firstWhere((a) => a.nama == 'Ulasan Flip');

      await PresenterDetailAnalisis(
        tampilan: tampilan,
        layanan: layananContoh,
        analisis: flip,
        hasil: (flip.status as Selesai).hasil,
      ).muat();

      expect(
        tampilan.perintah.last,
        'rincian | Sebagian besar ulasan bernada positif (75%). Topik keluhan '
        'tidak dibentuk karena ulasan negatifnya kurang dari 20. | topik belum '
        'dibentuk | tanpa tren',
      );
    },
  );

  test('kegagalan lain tidak disebut tidak ditemukan', () async {
    layanan.kesalahanRincian = const GagalAnalisis(
      JenisGagalAnalisis.belumMasuk,
    );

    await presenter.muat();

    expect(tampilan.perintah, ['memuat', 'gagal']);
  });
}
