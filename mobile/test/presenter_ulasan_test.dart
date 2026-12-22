// Menguji logika daftar ulasan tanpa layar: cari, filter, dan pemuatan
// bertahap.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/ulasan.dart';
import 'package:reviewinsight/fitur/ulasan/presenter/presenter_daftar_ulasan.dart';
import 'package:reviewinsight/fitur/ulasan/tampilan/kontrak_ulasan.dart';

import 'bantuan_uji.dart';

/// Tampilan tiruan untuk daftar ulasan. Semua perintah dicatat berurutan.
class _TampilanUlasan implements TampilanDaftarUlasan {
  /// Urutan perintah yang diterima.
  final perintah = <String>[];

  /// Daftar ulasan terakhir yang diterima.
  List<Ulasan> daftar = const [];

  /// Mencatat keadaan memuat.
  @override
  void tampilkanMemuat() => perintah.add('memuat');

  /// Mencatat keadaan gagal.
  @override
  void tampilkanGagal() => perintah.add('gagal');

  /// Mencatat analisis yang tidak ditemukan.
  @override
  void tampilkanTidakDitemukan() => perintah.add('tidak ditemukan');

  /// Mencatat keadaan belum ada ulasan.
  @override
  void tampilkanBelumAdaUlasan() => perintah.add('belum ada');

  /// Mencatat pencarian yang tidak menemukan apa pun.
  @override
  void tampilkanTidakCocok() => perintah.add('tidak cocok');

  /// Mencatat ringkasan daftar, misalnya `ulasan 1-20/45 siap`.
  @override
  void tampilkanUlasan(
    List<Ulasan> daftar, {
    required int total,
    required bool disaring,
    required KeadaanBerikutnya berikutnya,
  }) {
    this.daftar = daftar;
    perintah.add(
      'ulasan ${daftar.first.id}-${daftar.last.id}/$total ${berikutnya.name}'
      '${disaring ? ' disaring' : ''}',
    );
  }
}

/// Mendaftarkan semua pengujian di file ini.
void main() {
  late LayananAnalisisPalsu layanan;
  late _TampilanUlasan tampilan;

  setUp(() {
    layanan = LayananAnalisisPalsu()..ulasan[4] = buatUlasan(45);
    tampilan = _TampilanUlasan();
  });

  /// Membuat presenter untuk analisis 4 dengan jeda cari [jeda].
  PresenterDaftarUlasan buat({int? idTopik, Duration jeda = Duration.zero}) {
    final presenter = PresenterDaftarUlasan(
      tampilan: tampilan,
      layanan: layanan,
      idAnalisis: 4,
      idTopik: idTopik,
      jedaCari: jeda,
    );
    addTearDown(presenter.tutup);
    return presenter;
  }

  /// Ringkasan setiap permintaan ulasan yang diterima layanan.
  List<String> permintaan() => [for (final p in layanan.permintaanUlasan) '$p'];

  group('keadaan', () {
    test('memuat halaman pertama lalu menampilkan ulasan', () async {
      await buat().muat();

      expect(tampilan.perintah, ['memuat', 'ulasan 1-20/45 siap']);
      expect(permintaan(), ['4 "" - - h1']);
    });

    test('analisis tanpa ulasan menampilkan belum ada ulasan', () async {
      layanan.ulasan[4] = [];

      await buat().muat();

      expect(tampilan.perintah, ['memuat', 'belum ada']);
    });

    test('kata kunci tanpa hasil menampilkan tidak cocok', () async {
      final presenter = buat();
      await presenter.muat();

      await presenter.cariSekarang('zzz');

      expect(tampilan.perintah.skip(2), ['memuat', 'tidak cocok']);
    });

    test('sentimen tanpa hasil juga menampilkan tidak cocok', () async {
      layanan.ulasan[4] = buatUlasan(1);
      final presenter = buat();
      await presenter.muat();

      await presenter.pilihSentimen(Sentimen.negatif);

      expect(tampilan.perintah.last, 'tidak cocok');
    });

    test('gagal memuat, lalu Coba lagi berhasil', () async {
      layanan.kesalahanUlasan = TimeoutException('lambat');
      final presenter = buat();
      await presenter.muat();
      expect(tampilan.perintah, ['memuat', 'gagal']);

      layanan.kesalahanUlasan = null;
      await presenter.muat();

      expect(tampilan.perintah.skip(2), ['memuat', 'ulasan 1-20/45 siap']);
    });

    test('analisis yang sudah dihapus menampilkan tidak ditemukan', () async {
      layanan.ulasan.clear();

      await buat().muat();

      expect(tampilan.perintah, ['memuat', 'tidak ditemukan']);
    });

    test('ulasan topik dikirim bersama nomor topiknya', () async {
      layanan.ulasan[4] = [
        for (final u in buatUlasan(6))
          Ulasan(
            id: u.id,
            teks: u.teks,
            sentimen: Sentimen.negatif,
            idTopik: u.id.isEven ? 41 : 42,
          ),
      ];

      await buat(idTopik: 41).muat();

      expect(permintaan(), ['4 "" - 41 h1']);
      // Topik adalah cakupan halaman, bukan saringan dari pengguna.
      expect(tampilan.perintah.last, 'ulasan 2-6/3 habis');
    });

    test('label data contoh hanya untuk layanan contoh', () {
      expect(buat().dataContoh, isFalse);

      final akun = LayananAkunContoh(jeda: Duration.zero);
      final contoh = PresenterDaftarUlasan(
        tampilan: tampilan,
        layanan: LayananAnalisisContoh(
          penggunaAktif: () => akun.penggunaAktif,
          jeda: Duration.zero,
        ),
        idAnalisis: 4,
      );
      expect(contoh.dataContoh, isTrue);
      contoh.tutup();
    });
  });

  group('pemuatan bertahap', () {
    test('halaman berikutnya ditambahkan di bawah sampai habis', () async {
      final presenter = buat();
      await presenter.muat();

      await presenter.muatBerikutnya();
      await presenter.muatBerikutnya();

      expect(tampilan.perintah.skip(2), [
        'ulasan 1-20/45 memuat',
        'ulasan 1-40/45 siap',
        'ulasan 1-40/45 memuat',
        'ulasan 1-45/45 habis',
      ]);
      expect(
        [for (final u in tampilan.daftar) u.id],
        [for (var i = 1; i <= 45; i++) i],
      );
      expect(permintaan(), ['4 "" - - h1', '4 "" - - h2', '4 "" - - h3']);
    });

    test('tidak meminta lagi setelah habis', () async {
      final presenter = buat();
      await presenter.muat();
      await presenter.muatBerikutnya();
      await presenter.muatBerikutnya();
      final jumlahPerintah = tampilan.perintah.length;

      await presenter.muatBerikutnya();

      expect(permintaan(), hasLength(3));
      expect(tampilan.perintah, hasLength(jumlahPerintah));
    });

    test('halaman berikutnya tidak diminta dua kali', () async {
      layanan.tahanUlasan = true;
      final presenter = buat();
      final pertama = presenter.muat();
      layanan.permintaanUlasan[0].lepas();
      await pertama;

      final kedua = presenter.muatBerikutnya();
      unawaited(presenter.muatBerikutnya());
      unawaited(presenter.muatBerikutnya());
      layanan.permintaanUlasan[1].lepas();
      await kedua;

      expect(permintaan(), ['4 "" - - h1', '4 "" - - h2']);
      expect(tampilan.perintah.last, 'ulasan 1-40/45 siap');
    });

    test('halaman berikutnya menunggu halaman pertama datang', () async {
      layanan.tahanUlasan = true;
      final presenter = buat();
      final pertama = presenter.muat();

      await presenter.muatBerikutnya();
      layanan.permintaanUlasan[0].lepas();
      await pertama;

      expect(permintaan(), ['4 "" - - h1']);
    });

    test(
      'gagal di halaman berikutnya tidak menghapus ulasan yang tampil',
      () async {
        final presenter = buat();
        await presenter.muat();
        layanan.kesalahanUlasan = TimeoutException('lambat');

        await presenter.muatBerikutnya();

        expect(tampilan.perintah.last, 'ulasan 1-20/45 gagal');
        expect(tampilan.daftar, hasLength(20));
      },
    );

    test('setelah gagal, hanya Coba lagi yang meminta ulang', () async {
      final presenter = buat();
      await presenter.muat();
      layanan.kesalahanUlasan = TimeoutException('lambat');
      await presenter.muatBerikutnya();
      layanan.kesalahanUlasan = null;

      // Menggulir tidak meminta ulang, agar gangguan internet tidak
      // menimbulkan permintaan beruntun.
      await presenter.muatBerikutnya();
      expect(permintaan(), hasLength(2));

      await presenter.cobaLagiBerikutnya();

      expect(permintaan(), hasLength(3));
      expect(tampilan.perintah.skip(3), [
        'ulasan 1-20/45 gagal',
        'ulasan 1-20/45 memuat',
        'ulasan 1-40/45 siap',
      ]);
    });

    test(
      'analisis yang dihapus di tengah jalan menampilkan tidak ditemukan',
      () async {
        final presenter = buat();
        await presenter.muat();
        layanan.ulasan.clear();

        await presenter.muatBerikutnya();

        expect(tampilan.perintah.last, 'tidak ditemukan');
      },
    );
  });

  group('cari dan filter', () {
    test('kata kunci yang diketik beruntun hanya dikirim sekali', () async {
      final presenter = buat();
      await presenter.muat();

      presenter
        ..cari('U')
        ..cari('Ul')
        ..cari(' Ulasan 1 ');
      await pumpEventQueue();

      expect(permintaan(), ['4 "" - - h1', '4 "Ulasan 1" - - h1']);
      expect(tampilan.perintah.last, 'ulasan 1-19/11 habis disaring');
    });

    testWidgets('kata kunci dikirim 0,4 detik setelah berhenti mengetik', (
      tester,
    ) async {
      final presenter = PresenterDaftarUlasan(
        tampilan: tampilan,
        layanan: layanan,
        idAnalisis: 4,
      );
      addTearDown(presenter.tutup);
      await presenter.muat();

      presenter.cari('otp');
      await tester.pump(const Duration(milliseconds: 399));
      expect(permintaan(), hasLength(1));

      await tester.pump(const Duration(milliseconds: 1));
      expect(permintaan(), ['4 "" - - h1', '4 "otp" - - h1']);
    });

    testWidgets('tombol cari di keyboard langsung mengirim kata kunci', (
      tester,
    ) async {
      final presenter = buat(jeda: const Duration(milliseconds: 400));
      await presenter.muat();

      presenter.cari('otp');
      await presenter.cariSekarang('otp');
      await tester.pump(const Duration(seconds: 1));

      expect(permintaan(), ['4 "" - - h1', '4 "otp" - - h1']);
    });

    test('kata kunci yang tidak berubah tidak dimuat ulang', () async {
      final presenter = buat();
      await presenter.muat();

      await presenter.cariSekarang('otp');
      await presenter.cariSekarang(' otp ');
      presenter.cari('otp');
      await pumpEventQueue();

      expect(permintaan(), ['4 "" - - h1', '4 "otp" - - h1']);
    });

    test('mengetik lalu menghapus kembali tidak mengirim apa pun', () async {
      final presenter = buat();
      await presenter.muat();

      presenter
        ..cari('o')
        ..cari('');
      await pumpEventQueue();

      expect(permintaan(), ['4 "" - - h1']);
    });

    test('jawaban untuk kata kunci lama dibuang', () async {
      layanan.tahanUlasan = true;
      final presenter = buat();
      final pertama = presenter.muat();
      layanan.permintaanUlasan[0].lepas();
      await pertama;

      final lama = presenter.cariSekarang('Ulasan 1');
      final baru = presenter.cariSekarang('Ulasan 2');
      layanan.permintaanUlasan[2].lepas();
      await baru;
      layanan.permintaanUlasan[1].lepas();
      await lama;

      expect(tampilan.perintah.last, 'ulasan 2-29/11 habis disaring');
      expect(
        tampilan.perintah.where((p) => p.startsWith('ulasan 1-19')),
        isEmpty,
      );
    });

    test('mengganti sentimen mengulang dari halaman pertama', () async {
      final presenter = buat();
      await presenter.muat();
      await presenter.muatBerikutnya();

      await presenter.pilihSentimen(Sentimen.negatif);

      expect(permintaan().last, '4 "" negatif - h1');
      expect(tampilan.perintah.skip(4), [
        'memuat',
        'ulasan 3-45/15 habis disaring',
      ]);

      await presenter.pilihSentimen(null);
      expect(tampilan.perintah.last, 'ulasan 1-20/45 siap');
    });

    test('memilih sentimen yang sedang dipakai tidak memuat ulang', () async {
      final presenter = buat();
      await presenter.muat();

      await presenter.pilihSentimen(null);

      expect(permintaan(), hasLength(1));
    });

    test('jawaban halaman berikutnya untuk saringan lama dibuang', () async {
      layanan.tahanUlasan = true;
      final presenter = buat();
      final pertama = presenter.muat();
      layanan.permintaanUlasan[0].lepas();
      await pertama;

      final halamanLama = presenter.muatBerikutnya();
      final saringanBaru = presenter.pilihSentimen(Sentimen.negatif);
      layanan.permintaanUlasan[1].lepas();
      await halamanLama;
      layanan.permintaanUlasan[2].lepas();
      await saringanBaru;

      expect(
        tampilan.perintah.where((p) => p.startsWith('ulasan 1-40')),
        isEmpty,
      );
      expect(tampilan.perintah.last, 'ulasan 3-45/15 habis disaring');
    });

    test(
      'memilih sentimen saat kata kunci menunggu mengirim keduanya',
      () async {
        final presenter = buat(jeda: const Duration(hours: 1));
        await presenter.muat();

        presenter.cari('Ulasan 1');
        await presenter.pilihSentimen(Sentimen.positif);
        await pumpEventQueue();

        expect(permintaan(), ['4 "" - - h1', '4 "Ulasan 1" positif - h1']);
      },
    );
  });

  group('filter topik', () {
    // Ulasan 1 sampai 45. Ulasan negatif bernomor genap masuk topik 41, yaitu
    // 6, 12, 18, 24, 30, 36, dan 42.
    setUp(() {
      layanan.ulasan[4] = [
        for (final u in buatUlasan(45))
          Ulasan(
            id: u.id,
            teks: u.teks,
            sentimen: u.sentimen,
            idTopik: u.sentimen == Sentimen.negatif && u.id.isEven ? 41 : null,
          ),
      ];
    });

    test(
      'memilih topik mengulang dari halaman pertama, chip Negatif',
      () async {
        final presenter = buat();
        await presenter.muat();

        await presenter.pilihTopik(41);

        expect(permintaan(), ['4 "" - - h1', '4 "" negatif 41 h1']);
        expect(presenter.topik, 41);
        expect(presenter.sentimen, Sentimen.negatif);
        expect(tampilan.perintah.last, 'ulasan 6-42/7 habis disaring');
      },
    );

    test('memilih Positif atau Netral menghapus topik', () async {
      final presenter = buat();
      await presenter.muat();
      await presenter.pilihTopik(41);

      await presenter.pilihSentimen(Sentimen.netral);

      expect(presenter.topik, isNull);
      expect(permintaan().last, '4 "" netral - h1');
    });

    test('memilih Semua tetap memakai topik', () async {
      final presenter = buat();
      await presenter.muat();
      await presenter.pilihTopik(41);

      await presenter.pilihSentimen(null);

      expect(presenter.topik, 41);
      expect(permintaan().last, '4 "" - 41 h1');
    });

    test('menghapus topik memuat ulang dan chip tetap Negatif', () async {
      final presenter = buat();
      await presenter.muat();
      await presenter.pilihTopik(41);

      await presenter.pilihTopik(null);

      expect(presenter.topik, isNull);
      expect(permintaan().last, '4 "" negatif - h1');
    });

    test('memilih topik yang sedang dipakai tidak memuat ulang', () async {
      final presenter = buat();
      await presenter.muat();
      await presenter.pilihTopik(41);

      await presenter.pilihTopik(41);

      expect(permintaan(), hasLength(2));
    });

    test('topik tanpa ulasan menampilkan tidak cocok', () async {
      final presenter = buat();
      await presenter.muat();

      await presenter.pilihTopik(99);

      expect(tampilan.perintah.last, 'tidak cocok');
    });

    test('topik tanpa ulasan dengan chip Semua tetap tidak cocok', () async {
      // Topik saja, tanpa sentimen dan kata kunci, juga termasuk menyaring.
      final presenter = buat();
      await presenter.muat();
      await presenter.pilihTopik(99);

      await presenter.pilihSentimen(null);

      expect(permintaan().last, '4 "" - 99 h1');
      expect(tampilan.perintah.last, 'tidak cocok');
    });

    test('memilih topik saat kata kunci menunggu mengirim keduanya', () async {
      final presenter = buat(jeda: const Duration(hours: 1));
      await presenter.muat();

      presenter.cari('Ulasan 1');
      await presenter.pilihTopik(41);
      await pumpEventQueue();

      expect(permintaan(), ['4 "" - - h1', '4 "Ulasan 1" negatif 41 h1']);
    });
  });

  group('halaman ditutup', () {
    test('jawaban yang datang setelah ditutup diabaikan', () async {
      layanan.tahanUlasan = true;
      final presenter = buat();
      final pertama = presenter.muat();

      presenter.tutup();
      layanan.permintaanUlasan[0].lepas();
      await pertama;

      expect(tampilan.perintah, ['memuat']);
    });

    test('kata kunci yang menunggu tidak dikirim setelah ditutup', () async {
      final presenter = buat();
      await presenter.muat();

      presenter
        ..cari('otp')
        ..tutup();
      await pumpEventQueue();

      expect(permintaan(), hasLength(1));
    });
  });
}
