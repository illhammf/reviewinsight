// Menguji data contoh analisis: kepemilikan, hapus, dan aturan angka PRD.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis_contoh.dart';

/// Mencocokkan kegagalan analisis dengan [jenis] tertentu.
Matcher gagalKarena(JenisGagalAnalisis jenis) =>
    throwsA(isA<GagalAnalisis>().having((g) => g.jenis, 'jenis', jenis));

/// Mendaftarkan semua pengujian di file ini.
void main() {
  late LayananAkunContoh akun;
  late LayananAnalisisContoh layanan;

  setUp(() {
    akun = LayananAkunContoh(jeda: Duration.zero);
    layanan = LayananAnalisisContoh(
      penggunaAktif: () => akun.penggunaAktif,
      jeda: Duration.zero,
    );
  });

  /// Masuk sebagai akun contoh dengan [email].
  Future<void> masuk([String email = 'demo@contoh.com']) =>
      akun.masuk(email: email, sandi: 'demo12345');

  /// Mendaftarkan akun baru, lalu masuk dengannya.
  Future<void> masukAkunBaru() async {
    await akun.daftar(
      nama: 'Ilham',
      email: 'ilham@contoh.com',
      sandi: 'demo12345',
    );
    await masuk('ilham@contoh.com');
  }

  test('akun demo punya analisis dengan semua status', () async {
    await masuk();

    final jenis = {
      for (final analisis in await layanan.ambilDaftar())
        analisis.status.runtimeType,
    };

    expect(jenis, {Menunggu, Diproses, Selesai, Gagal});
  });

  test('daftar diurutkan dari yang terbaru', () async {
    await masuk();

    final tanggal = [
      for (final analisis in await layanan.ambilDaftar()) analisis.dibuatPada,
    ];

    expect(tanggal, [...tanggal]..sort((a, b) => b.compareTo(a)));
  });

  test('angka contoh sama dengan desain dan mematuhi aturan PRD', () async {
    await masuk();
    final selesai = {
      for (final analisis in await layanan.ambilDaftar())
        if (analisis.status case Selesai(:final hasil)) analisis.nama: hasil,
    };

    expect(selesai.map((nama, hasil) => MapEntry(nama, hasil.total)), {
      'Ulasan Gojek': 1250,
      'Ulasan Shopee': 2000,
      'Ulasan Traveloka': 650,
    });
    for (final hasil in selesai.values) {
      // PRD 7.2: batas awal 5.000 baris. PRD 7.4: topik butuh 20 ulasan negatif.
      expect(hasil.total, lessThanOrEqualTo(5000));
      expect(hasil.negatif, greaterThanOrEqualTo(20));
    }
  });

  test('akun baru mendapat daftar kosong', () async {
    await masukAkunBaru();

    expect(await layanan.ambilDaftar(), isEmpty);
  });

  test('analisis yang dihapus tidak muncul lagi', () async {
    await masuk();
    final sasaran = (await layanan.ambilDaftar()).first;

    await layanan.hapus(sasaran.id);

    final sisa = [for (final a in await layanan.ambilDaftar()) a.id];
    expect(sisa, hasLength(5));
    expect(sisa, isNot(contains(sasaran.id)));
  });

  test('analisis milik akun lain tidak bisa dihapus', () async {
    await masuk();
    final milikDemo = (await layanan.ambilDaftar()).first;
    await akun.keluar();
    await masukAkunBaru();

    await expectLater(
      layanan.hapus(milikDemo.id),
      gagalKarena(JenisGagalAnalisis.tidakDitemukan),
    );
    // Jawabannya sama dengan analisis yang memang tidak ada.
    await expectLater(
      layanan.hapus(-1),
      gagalKarena(JenisGagalAnalisis.tidakDitemukan),
    );

    await akun.keluar();
    await masuk();
    expect(await layanan.ambilDaftar(), hasLength(6));
  });

  test('data tidak bisa diambil atau dihapus setelah keluar', () async {
    await masuk();
    final sasaran = (await layanan.ambilDaftar()).first;
    await akun.keluar();

    await expectLater(
      layanan.ambilDaftar(),
      gagalKarena(JenisGagalAnalisis.belumMasuk),
    );
    await expectLater(
      layanan.hapus(sasaran.id),
      gagalKarena(JenisGagalAnalisis.belumMasuk),
    );
  });

  test('akun gagal@contoh.com berhasil pada percobaan kedua', () async {
    await masuk('gagal@contoh.com');

    await expectLater(layanan.ambilDaftar(), throwsException);

    expect(await layanan.ambilDaftar(), hasLength(1));
  });
}
