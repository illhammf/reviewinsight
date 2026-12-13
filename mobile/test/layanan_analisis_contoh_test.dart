// Menguji data contoh analisis: kepemilikan, hapus, dan aturan angka PRD.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/rincian_analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/ulasan.dart';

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
      'Ulasan Flip': 120,
    });
    for (final hasil in selesai.values) {
      // PRD 7.2: batas awal 5.000 baris.
      expect(hasil.total, lessThanOrEqualTo(5000));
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
    expect(sisa, hasLength(6));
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
    expect(await layanan.ambilDaftar(), hasLength(7));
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

  group('rincian dan detail topik', () {
    /// Analisis demo yang bernama [nama].
    Future<Analisis> cari(String nama) async =>
        (await layanan.ambilDaftar()).firstWhere((a) => a.nama == nama);

    test('rincian Gojek berisi topik dari ulasan negatif dan tren', () async {
      await masuk();

      final rincian = await layanan.ambilRincian(
        (await cari('Ulasan Gojek')).id,
      );

      final topik = rincian.topik as TopikDibentuk;
      expect(topik.jumlahNegatif, 325);
      expect(
        [for (final t in topik.daftar) t.nama],
        [
          'Masalah Login',
          'Performa Aplikasi',
          'Fitur Pembayaran',
          'Tampilan & Desain',
        ],
      );
      expect(topik.persen, [36, 28, 20, 16]);
      expect(rincian.tren?.titik, hasLength(5));
      expect(rincian.tren?.jumlahBertanggal, 1250);
    });

    test('data contoh menyediakan setiap keadaan khusus', () async {
      await masuk();

      final shopee = await layanan.ambilRincian(
        (await cari('Ulasan Shopee')).id,
      );
      expect((shopee.topik as TopikDibentuk).tanpaTopik, 30);
      expect(shopee.tren, isNull);

      final traveloka = await layanan.ambilRincian(
        (await cari('Ulasan Traveloka')).id,
      );
      expect(traveloka.tren?.jumlahBertanggal, 520);

      final flip = await layanan.ambilRincian((await cari('Ulasan Flip')).id);
      expect(flip.topik, isA<TopikTidakDibentuk>());
      expect(flip.topik.jumlahNegatif, 12);
      expect(flip.tren, isNull);
    });

    test('rincian dan detail topik mematuhi aturan PRD', () async {
      for (final email in ['demo@contoh.com', 'gagal@contoh.com']) {
        await masuk(email);
        // Akun gagal@contoh.com sengaja gagal pada pemuatan pertama.
        await layanan.ambilDaftar().catchError((_) => <Analisis>[]);
        for (final analisis in await layanan.ambilDaftar()) {
          if (analisis.status case Selesai(:final hasil)) {
            final alasan = analisis.nama;
            final rincian = await layanan.ambilRincian(analisis.id);
            expect(rincian.topik.jumlahNegatif, hasil.negatif, reason: alasan);

            switch (rincian.topik) {
              case TopikTidakDibentuk():
                // PRD 7.4: topik tidak dibentuk di bawah 20 ulasan negatif.
                expect(hasil.negatif, lessThan(20), reason: alasan);
              case TopikDibentuk(:final daftar):
                expect(hasil.negatif, greaterThanOrEqualTo(20), reason: alasan);
                final jumlah = [for (final t in daftar) t.jumlah];
                // PRD 11 nomor 5: tidak melebihi ulasan negatif.
                expect(
                  jumlah.reduce((a, b) => a + b),
                  lessThanOrEqualTo(hasil.negatif),
                  reason: alasan,
                );
                expect(jumlah, [...jumlah]..sort((a, b) => b - a));
                for (final t in daftar) {
                  final detail = await layanan.ambilDetailTopik(t.id);
                  expect(detail.kataKunci, isNotEmpty, reason: t.nama);
                  expect(
                    detail.contohUlasan,
                    hasLength(inInclusiveRange(1, 5)),
                  );
                  for (final ulasan in detail.contohUlasan) {
                    expect(ulasan.sentimen, Sentimen.negatif);
                    expect(ulasan.rating ?? 1, inInclusiveRange(1, 5));
                    expect(
                      ulasan.tanggal?.isAfter(analisis.dibuatPada),
                      isNot(isTrue),
                      reason: ulasan.teks,
                    );
                  }
                }
            }

            if (rincian.tren case final tren?) {
              int jumlahkan(int Function(TitikTren) ambil) =>
                  tren.titik.map(ambil).reduce((a, b) => a + b);
              expect(
                jumlahkan((t) => t.positif),
                lessThanOrEqualTo(hasil.positif),
              );
              expect(
                jumlahkan((t) => t.netral),
                lessThanOrEqualTo(hasil.netral),
              );
              expect(
                jumlahkan((t) => t.negatif),
                lessThanOrEqualTo(hasil.negatif),
              );
              expect(jumlahkan((t) => t.total), tren.jumlahBertanggal);
              expect(tren.jumlahBertanggal, lessThanOrEqualTo(hasil.total));
              final mulai = [for (final t in tren.titik) t.mulai];
              expect(mulai, [...mulai]..sort());
            }
          }
        }
        await akun.keluar();
      }
    });

    test('analisis yang belum selesai tidak punya rincian', () async {
      await masuk();

      await expectLater(
        layanan.ambilRincian((await cari('Ulasan DANA')).id),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
    });

    test('rincian dan topik milik akun lain ditolak', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');
      final topik =
          (await layanan.ambilRincian(gojek.id)).topik as TopikDibentuk;
      await akun.keluar();
      await masuk('gagal@contoh.com');

      await expectLater(
        layanan.ambilRincian(gojek.id),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
      await expectLater(
        layanan.ambilDetailTopik(topik.daftar.first.id),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
      await expectLater(
        layanan.ambilDetailTopik(-1),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
    });

    test('rincian analisis yang dihapus ikut hilang', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');
      final topik =
          (await layanan.ambilRincian(gojek.id)).topik as TopikDibentuk;

      await layanan.hapus(gojek.id);

      await expectLater(
        layanan.ambilRincian(gojek.id),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
      await expectLater(
        layanan.ambilDetailTopik(topik.daftar.first.id),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
    });

    test('rincian tidak bisa diambil setelah keluar', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');
      await akun.keluar();

      await expectLater(
        layanan.ambilRincian(gojek.id),
        gagalKarena(JenisGagalAnalisis.belumMasuk),
      );
      await expectLater(
        layanan.ambilDetailTopik(1),
        gagalKarena(JenisGagalAnalisis.belumMasuk),
      );
    });
  });
}
