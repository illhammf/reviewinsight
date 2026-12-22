// Menguji data contoh analisis: kepemilikan, hapus, dan aturan angka PRD.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/analisis.dart';
import 'package:reviewinsight/fitur/analisis/model/berkas_csv.dart';
import 'package:reviewinsight/fitur/analisis/model/hasil_ulasan.dart';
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
  late DateTime waktu;

  setUp(() {
    akun = LayananAkunContoh(jeda: Duration.zero);
    waktu = DateTime(2026, 12, 13, 10);
    layanan = LayananAnalisisContoh(
      penggunaAktif: () => akun.penggunaAktif,
      jeda: Duration.zero,
      sekarang: () => waktu,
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

  /// Analisis milik akun yang sedang masuk yang bernama [nama].
  Future<Analisis> cari(String nama) async =>
      (await layanan.ambilDaftar()).firstWhere((a) => a.nama == nama);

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

  group('daftar ulasan', () {
    /// Mengambil semua halaman ulasan sampai habis, lalu menggabungkannya.
    Future<List<Ulasan>> ambilSemua(
      int idAnalisis, {
      String kataKunci = '',
      Sentimen? sentimen,
      int? idTopik,
    }) async {
      final semua = <Ulasan>[];
      for (var halaman = 1; ; halaman++) {
        final hasil = await layanan.ambilUlasan(
          idAnalisis,
          kataKunci: kataKunci,
          sentimen: sentimen,
          idTopik: idTopik,
          halaman: halaman,
        );
        semua.addAll(hasil.daftar);
        expect(hasil.total, greaterThanOrEqualTo(semua.length));
        if (!hasil.adaLagi) {
          expect(semua, hasLength(hasil.total));
          return semua;
        }
      }
    }

    /// Semua analisis selesai milik akun demo dan akun gagal@contoh.com,
    /// beserta email pemilik, hasil sentimen, dan rinciannya.
    Future<List<(String, Analisis, HasilSentimen, RincianAnalisis)>>
    semuaSelesai() async {
      final hasil = <(String, Analisis, HasilSentimen, RincianAnalisis)>[];
      for (final email in ['demo@contoh.com', 'gagal@contoh.com']) {
        await masuk(email);
        // Akun gagal@contoh.com sengaja gagal pada pemuatan pertama.
        await layanan.ambilDaftar().catchError((_) => <Analisis>[]);
        for (final analisis in await layanan.ambilDaftar()) {
          if (analisis.status case Selesai(hasil: final angka)) {
            final rincian = await layanan.ambilRincian(analisis.id);
            hasil.add((email, analisis, angka, rincian));
          }
        }
        await akun.keluar();
      }
      return hasil;
    }

    /// Membandingkan dua ulasan sesuai urutan yang dijanjikan layanan:
    /// tanggal terbaru dulu, yang tanpa tanggal di akhir, lalu nomor terkecil.
    int bandingkan(Ulasan a, Ulasan b) {
      final ta = a.tanggal;
      final tb = b.tanggal;
      if (ta != null && tb != null && ta != tb) return tb.compareTo(ta);
      if (ta == null && tb != null) return 1;
      if (ta != null && tb == null) return -1;
      return a.id.compareTo(b.id);
    }

    /// Memeriksa bahwa [daftar] urut tanpa ada dua ulasan yang setara.
    void periksaUrutan(List<Ulasan> daftar, String alasan) {
      for (var i = 1; i < daftar.length; i++) {
        expect(
          bandingkan(daftar[i - 1], daftar[i]),
          lessThan(0),
          reason: '$alasan: ulasan ${daftar[i - 1].id} dan ${daftar[i].id}',
        );
      }
    }

    test('halaman pertama berisi 20 ulasan dan jumlah seluruhnya', () async {
      await masuk();

      final hasil = await layanan.ambilUlasan((await cari('Ulasan Gojek')).id);

      expect(hasil.daftar, hasLength(20));
      expect(hasil.total, 1250);
      expect(hasil.adaLagi, isTrue);
    });

    test('halaman terakhir berisi sisanya dan menandai habis', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');

      final terakhir = await layanan.ambilUlasan(gojek.id, halaman: 63);
      final sesudahnya = await layanan.ambilUlasan(gojek.id, halaman: 64);

      expect(terakhir.daftar, hasLength(10));
      expect(terakhir.adaLagi, isFalse);
      expect(sesudahnya.daftar, isEmpty);
      expect(sesudahnya.total, 1250);
      expect(sesudahnya.adaLagi, isFalse);
    });

    test('halaman terakhir yang penuh tetap menandai habis', () async {
      await masuk();
      final shopee = await cari('Ulasan Shopee');

      // Shopee punya 600 ulasan negatif, tepat 30 halaman berisi 20.
      final terakhir = await layanan.ambilUlasan(
        shopee.id,
        sentimen: Sentimen.negatif,
        halaman: 30,
      );

      expect(terakhir.total, 600);
      expect(terakhir.daftar, hasLength(20));
      expect(terakhir.adaLagi, isFalse);
    });

    test('halaman kurang dari 1 ditolak', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');

      // Diperiksa nama parameternya, karena kesalahan lain seperti RangeError
      // dari skip() juga termasuk ArgumentError.
      await expectLater(
        layanan.ambilUlasan(gojek.id, halaman: 0),
        throwsA(isA<ArgumentError>().having((e) => e.name, 'name', 'halaman')),
      );
    });

    test('jumlah ulasan setiap sentimen sama dengan hasil analisis', () async {
      for (final (email, analisis, hasil, _) in await semuaSelesai()) {
        await masuk(email);
        final semua = await ambilSemua(analisis.id);

        int hitung(Sentimen s) => semua.where((u) => u.sentimen == s).length;
        expect(
          [
            hitung(Sentimen.positif),
            hitung(Sentimen.netral),
            hitung(Sentimen.negatif),
          ],
          [hasil.positif, hasil.netral, hasil.negatif],
          reason: analisis.nama,
        );
        // Tidak ada ulasan yang muncul dua kali di halaman berbeda.
        expect({for (final u in semua) u.id}, hasLength(semua.length));
        // PRD 7.2: ulasan kembar dilewati saat impor, jadi teksnya unik.
        expect({for (final u in semua) u.teks}, hasLength(semua.length));
        for (final u in semua) {
          expect(u.rating ?? 1, inInclusiveRange(1, 5), reason: u.teks);
          expect(u.skor, isNotNull, reason: u.teks);
          expect(u.skor!, inExclusiveRange(0, 1.0001), reason: u.teks);
        }
      }
    });

    test('jumlah ulasan setiap topik sama dengan angka topiknya', () async {
      for (final (email, analisis, _, rincian) in await semuaSelesai()) {
        await masuk(email);
        final semua = await ambilSemua(analisis.id);
        final negatif = semua.where((u) => u.sentimen == Sentimen.negatif);

        // Hanya ulasan negatif yang dikelompokkan menjadi topik (PRD 7.4).
        for (final u in semua.where((u) => u.sentimen != Sentimen.negatif)) {
          expect(u.idTopik, isNull, reason: u.teks);
          expect(u.namaTopik, isNull, reason: u.teks);
        }
        switch (rincian.topik) {
          case TopikTidakDibentuk():
            expect(negatif.where((u) => u.idTopik != null), isEmpty);
          case final TopikDibentuk topik:
            for (final t in topik.daftar) {
              final anggota = negatif.where((u) => u.idTopik == t.id);
              expect(anggota, hasLength(t.jumlah), reason: t.nama);
              expect({for (final u in anggota) u.namaTopik}, {t.nama});
              expect(
                await ambilSemua(analisis.id, idTopik: t.id),
                hasLength(t.jumlah),
                reason: t.nama,
              );
            }
            expect(
              negatif.where((u) => u.idTopik == null),
              hasLength(topik.tanpaTopik),
              reason: analisis.nama,
            );
        }
      }
    });

    test('ulasan bertanggal sama dengan titik tren', () async {
      for (final (email, analisis, _, rincian) in await semuaSelesai()) {
        await masuk(email);
        final semua = await ambilSemua(analisis.id);
        final bertanggal = [
          for (final u in semua)
            if (u.tanggal case final tanggal?) (u, tanggal),
        ];

        final tren = rincian.tren;
        if (tren == null) {
          expect(bertanggal, isEmpty, reason: analisis.nama);
          continue;
        }
        expect(bertanggal, hasLength(tren.jumlahBertanggal));
        for (final (i, titik) in tren.titik.indexed) {
          final akhir = i + 1 < tren.titik.length
              ? tren.titik[i + 1].mulai
              : analisis.dibuatPada.add(const Duration(days: 1));
          final diPeriode = [
            for (final (u, tanggal) in bertanggal)
              if (!tanggal.isBefore(titik.mulai) && tanggal.isBefore(akhir)) u,
          ];
          int hitung(Sentimen s) =>
              diPeriode.where((u) => u.sentimen == s).length;
          expect(
            [
              hitung(Sentimen.positif),
              hitung(Sentimen.netral),
              hitung(Sentimen.negatif),
            ],
            [titik.positif, titik.netral, titik.negatif],
            reason: '${analisis.nama} ${titik.mulai}',
          );
        }
      }
    });

    test(
      'Flip tidak punya tanggal dan rating, Shopee sebagian tanpa rating',
      () async {
        await masuk();

        final flip = await ambilSemua((await cari('Ulasan Flip')).id);
        expect(
          flip.where((u) => u.tanggal != null || u.rating != null),
          isEmpty,
        );

        final shopee = await ambilSemua((await cari('Ulasan Shopee')).id);
        expect(shopee.where((u) => u.rating == null), isNotEmpty);
        expect(shopee.where((u) => u.rating != null), isNotEmpty);
      },
    );

    test('sebagian rating sengaja tidak sejalan dengan sentimennya', () async {
      await masuk();

      final gojek = await ambilSemua((await cari('Ulasan Gojek')).id);

      final positif = gojek.where((u) => u.sentimen == Sentimen.positif);
      // PRD 7.3: label ditentukan model dari teks, bukan dari rating.
      expect(positif.where((u) => u.rating! <= 2), isNotEmpty);
      expect(
        positif.where((u) => u.rating! >= 4).length,
        greaterThan(positif.length * 0.8),
      );
    });

    test('urutan dari tanggal terbaru, lalu nomor terkecil', () async {
      await masuk();

      for (final nama in [
        'Ulasan Gojek',
        'Ulasan Traveloka',
        'Ulasan Shopee',
      ]) {
        final analisis = await cari(nama);
        final semua = await ambilSemua(analisis.id);
        periksaUrutan(semua, nama);
        // Ulasan tanpa tanggal tetap berurutan, yaitu menurut nomornya.
        final tanpaTanggal = [
          for (final u in semua)
            if (u.tanggal == null) u.id,
        ];
        expect(tanpaTanggal, [...tanpaTanggal]..sort(), reason: nama);
      }
    });

    test('ulasan bertanggal sama diurutkan menurut nomor', () async {
      await masuk();
      final gojek = await ambilSemua((await cari('Ulasan Gojek')).id);

      final hariPertama = [
        for (final u in gojek)
          if (u.tanggal == gojek.first.tanggal) u.id,
      ];

      // Banyak ulasan berbagi tanggal, jadi nomorlah penentu urutannya.
      expect(hariPertama.length, greaterThan(20));
      expect(hariPertama, [...hariPertama]..sort());
    });

    test(
      'saringan tidak mengubah urutan dan tidak melewatkan ulasan',
      () async {
        await masuk();
        final traveloka = await cari('Ulasan Traveloka');
        final semua = await ambilSemua(traveloka.id);

        final negatif = await ambilSemua(
          traveloka.id,
          sentimen: Sentimen.negatif,
        );

        expect(
          [for (final u in negatif) u.id],
          [
            for (final u in semua)
              if (u.sentimen == Sentimen.negatif) u.id,
          ],
        );
      },
    );

    test('ulasan yang sama didapat pada setiap permintaan', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');
      final pertama = await layanan.ambilUlasan(gojek.id, halaman: 5);

      final kedua = await layanan.ambilUlasan(gojek.id, halaman: 5);
      final layananLain = LayananAnalisisContoh(
        penggunaAktif: () => akun.penggunaAktif,
        jeda: Duration.zero,
      );
      final ketiga = await layananLain.ambilUlasan(gojek.id, halaman: 5);

      String ringkas(HasilUlasan hasil) =>
          [for (final u in hasil.daftar) '${u.id} ${u.teks}'].join('\n');
      expect(ringkas(kedua), ringkas(pertama));
      expect(ringkas(ketiga), ringkas(pertama));
    });

    test(
      'kata kunci tidak membedakan huruf besar dan spasi di ujung',
      () async {
        await masuk();
        final gojek = await cari('Ulasan Gojek');
        final semua = await ambilSemua(gojek.id);

        final hasil = await ambilSemua(gojek.id, kataKunci: '  OTP ');

        expect(
          [for (final u in hasil) u.id],
          [
            for (final u in semua)
              if (u.teks.toLowerCase().contains('otp')) u.id,
          ],
        );
        expect(hasil, isNotEmpty);
      },
    );

    test('sentimen, topik, dan kata kunci dapat digabung', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');
      final semua = await ambilSemua(gojek.id);

      final hasil = await ambilSemua(
        gojek.id,
        kataKunci: 'login',
        sentimen: Sentimen.negatif,
        idTopik: 41,
      );

      expect(
        [for (final u in hasil) u.id],
        [
          for (final u in semua)
            if (u.teks.toLowerCase().contains('login') &&
                u.sentimen == Sentimen.negatif &&
                u.idTopik == 41)
              u.id,
        ],
      );
      expect(hasil, isNotEmpty);
    });

    test('kata kunci yang tidak ada menghasilkan daftar kosong', () async {
      await masuk();

      final hasil = await layanan.ambilUlasan(
        (await cari('Ulasan Gojek')).id,
        kataKunci: 'zzqx',
      );

      expect(hasil.daftar, isEmpty);
      expect(hasil.total, 0);
      expect(hasil.adaLagi, isFalse);
    });

    test('contoh di Detail Topik adalah ulasan terbaru topik itu', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');

      final detail = await layanan.ambilDetailTopik(41);
      final ulasanTopik = await layanan.ambilUlasan(gojek.id, idTopik: 41);

      expect(
        [for (final u in detail.contohUlasan) u.id],
        [for (final u in ulasanTopik.daftar.take(5)) u.id],
      );
      expect(
        detail.contohUlasan.first.teks,
        'Kode OTP sering tidak masuk, jadi tidak bisa login.',
      );
      expect(detail.kataKunci, ['login', 'otp', 'masuk', 'akun']);
    });

    test('topik dari analisis lain dijawab tidak ditemukan', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');

      await expectLater(
        layanan.ambilUlasan(gojek.id, idTopik: 31),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
      await expectLater(
        layanan.ambilUlasan(gojek.id, idTopik: -1),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
    });

    test('ulasan analisis yang tidak bisa dibuka ditolak', () async {
      await masuk();
      final gojek = await cari('Ulasan Gojek');
      final dana = await cari('Ulasan DANA');

      // Milik akun lain.
      await expectLater(
        layanan.ambilUlasan(7),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
      // Belum selesai, jadi belum punya ulasan berlabel.
      await expectLater(
        layanan.ambilUlasan(dana.id),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
      // Sudah dihapus.
      await layanan.hapus(gojek.id);
      await expectLater(
        layanan.ambilUlasan(gojek.id),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
      await expectLater(
        layanan.ambilDetailTopik(41),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
      // Sudah keluar.
      await akun.keluar();
      await expectLater(
        layanan.ambilUlasan(1),
        gagalKarena(JenisGagalAnalisis.belumMasuk),
      );
    });
  });

  group('unggah', () {
    /// Isi file contoh: 25 keluhan login, 5 ulasan positif bertanggal, satu
    /// baris kosong, dan satu duplikat.
    final isiContoh = StringBuffer('ulasan,rating,tanggal\n')
      ..writeAll([
        for (var i = 1; i <= 25; i++)
          'Gagal login hari ke-$i,1,2026-11-${'$i'.padLeft(2, '0')}\n',
        for (var i = 1; i <= 5; i++) 'Mantap $i,5,2026-12-0$i\n',
        ',,\n',
        'Mantap 1,5,2026-12-01\n',
      ]);

    /// Mengunggah [teks], atau isi contoh jika kosong.
    Future<Analisis> unggah([String? teks]) => layanan.unggah(
      nama: 'Ulasan Gojek Juli',
      namaAplikasi: 'Gojek',
      berkas: BerkasCsv(
        nama: 'ulasan.csv',
        isi: Uint8List.fromList(utf8.encode(teks ?? '$isiContoh')),
      ),
    );

    test('analisis baru muncul paling atas dan statusnya berubah', () async {
      await masuk();

      final baru = await unggah();

      expect(baru.status, isA<Menunggu>());
      expect(baru.berkas!.jumlahUlasan, 30);
      expect(baru.berkas!.barisKosong, 1);
      expect(baru.berkas!.duplikat, 1);
      final daftar = await layanan.ambilDaftar();
      expect(daftar.first.id, baru.id);
      expect(daftar, hasLength(8));

      waktu = waktu.add(const Duration(seconds: 2));
      expect((await layanan.ambilAnalisis(baru.id)).status, isA<Diproses>());
      waktu = waktu.add(const Duration(seconds: 4));
      final selesai = await layanan.ambilAnalisis(baru.id);
      expect(selesai.status, isA<Selesai>());
      expect(selesai.berkas!.jumlahUlasan, 30);
    });

    test('hasil analisis baru mematuhi aturan PRD 11 nomor 4 dan 5', () async {
      await masuk();
      final baru = await unggah();
      waktu = waktu.add(const Duration(seconds: 6));

      final hasil =
          ((await layanan.ambilAnalisis(baru.id)).status as Selesai).hasil;
      final rincian = await layanan.ambilRincian(baru.id);
      final topik = rincian.topik as TopikDibentuk;
      final semua = await layanan.ambilUlasan(baru.id);

      expect(hasil.total, 30);
      expect(semua.total, 30);
      expect((hasil.positif, hasil.negatif), (5, 25));
      expect(topik.daftar.single.nama, 'Masalah Login');
      expect(topik.daftar.single.jumlah, lessThanOrEqualTo(hasil.negatif));
      expect(rincian.tren!.jumlahBertanggal, 30);

      final idTopik = topik.daftar.single.id;
      final ulasanTopik = await layanan.ambilUlasan(baru.id, idTopik: idTopik);
      expect(ulasanTopik.total, 25);
      final detail = await layanan.ambilDetailTopik(idTopik);
      expect(detail.kataKunci, ['login']);
      expect(detail.contohUlasan, hasLength(5));
      expect(detail.contohUlasan.first.teks, 'Gagal login hari ke-25');
    });

    test(
      'analisis baru belum punya rincian dan ulasan sebelum selesai',
      () async {
        await masuk();
        final baru = await unggah();

        expect(
          () => layanan.ambilRincian(baru.id),
          gagalKarena(JenisGagalAnalisis.tidakDitemukan),
        );
        expect(
          () => layanan.ambilUlasan(baru.id),
          gagalKarena(JenisGagalAnalisis.tidakDitemukan),
        );
      },
    );

    test(
      'akun lain tidak bisa melihat analisis baru (PRD 11 nomor 6)',
      () async {
        await masuk();
        final baru = await unggah();
        waktu = waktu.add(const Duration(seconds: 6));
        final idTopik =
            ((await layanan.ambilRincian(baru.id)).topik as TopikDibentuk)
                .daftar
                .single
                .id;
        await akun.keluar();
        await masuk('gagal@contoh.com');

        for (final permintaan in <Future<Object?> Function()>[
          () => layanan.ambilAnalisis(baru.id),
          () => layanan.ambilRincian(baru.id),
          () => layanan.ambilUlasan(baru.id),
          () => layanan.ambilDetailTopik(idTopik),
          () => layanan.hapus(baru.id),
        ]) {
          await expectLater(
            permintaan,
            gagalKarena(JenisGagalAnalisis.tidakDitemukan),
          );
        }
      },
    );

    test(
      'topik analisis baru tidak bisa dipakai untuk analisis lain',
      () async {
        await masuk();
        final baru = await unggah();
        waktu = waktu.add(const Duration(seconds: 6));
        final idTopik =
            ((await layanan.ambilRincian(baru.id)).topik as TopikDibentuk)
                .daftar
                .single
                .id;

        expect(
          () => layanan.ambilUlasan(4, idTopik: idTopik),
          gagalKarena(JenisGagalAnalisis.tidakDitemukan),
        );
        expect(
          () => layanan.ambilUlasan(baru.id, idTopik: 41),
          gagalKarena(JenisGagalAnalisis.tidakDitemukan),
        );
        // Nomor topik yang tidak dibentuk, walaupun analisisnya ada.
        expect(
          () => layanan.ambilDetailTopik(baru.id * 100 + 4),
          gagalKarena(JenisGagalAnalisis.tidakDitemukan),
        );
      },
    );

    test('analisis baru dapat dihapus', () async {
      await masuk();
      final baru = await unggah();

      await layanan.hapus(baru.id);

      expect(
        (await layanan.ambilDaftar()).map((a) => a.id),
        isNot(contains(baru.id)),
      );
      expect(
        () => layanan.ambilAnalisis(baru.id),
        gagalKarena(JenisGagalAnalisis.tidakDitemukan),
      );
    });

    test('analisis contoh lama juga dapat diambil satu per satu', () async {
      await masuk();

      final dana = await layanan.ambilAnalisis(5);

      expect(dana.nama, 'Ulasan DANA');
      expect(dana.status, isA<Diproses>());
      expect(dana.berkas, isNull);
    });

    test('file yang ditolak tidak membuat analisis', () async {
      await masuk();

      await expectLater(unggah('ulasan\n\n\n'), throwsA(isA<DatasetDitolak>()));
      expect(await layanan.ambilDaftar(), hasLength(7));
    });

    test('unggah dan status tidak bisa dipakai setelah keluar', () async {
      await masuk();
      final baru = await unggah();
      await akun.keluar();

      expect(unggah, gagalKarena(JenisGagalAnalisis.belumMasuk));
      expect(
        () => layanan.ambilAnalisis(baru.id),
        gagalKarena(JenisGagalAnalisis.belumMasuk),
      );
    });
  });
}
