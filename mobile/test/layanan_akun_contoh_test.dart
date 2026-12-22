// Menguji layanan contoh, yaitu pengganti backend untuk sementara.

import 'package:flutter_test/flutter_test.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun.dart';
import 'package:reviewinsight/fitur/akun/model/layanan_akun_contoh.dart';
import 'package:reviewinsight/fitur/analisis/model/layanan_analisis_contoh.dart';

/// Mencocokkan kegagalan akun dengan [jenis] tertentu.
Matcher gagalKarena(JenisGagalAkun jenis) =>
    throwsA(isA<GagalAkun>().having((g) => g.jenis, 'jenis', jenis));

/// Mendaftarkan semua pengujian di file ini.
void main() {
  const email = 'ilham@contoh.com';
  const sandi = 'sandi-lama';
  late DateTime waktu;
  late LayananAkunContoh layanan;

  setUp(() async {
    waktu = DateTime(2026, 12, 12, 10);
    layanan = LayananAkunContoh(jeda: Duration.zero, sekarang: () => waktu);
    await layanan.daftar(nama: 'Ilham', email: email, sandi: sandi);
  });

  test('akun contoh yang tertulis di README bisa masuk', () async {
    final pengguna = await layanan.masuk(
      email: 'demo@contoh.com',
      sandi: 'demo12345',
    );

    expect(pengguna.nama, 'Pengguna Demo');
  });

  test('akun yang baru didaftarkan bisa masuk', () async {
    final pengguna = await layanan.masuk(email: email, sandi: sandi);

    expect(pengguna.nama, 'Ilham');
    expect(pengguna.email, email);
  });

  test('email salah dan sandi salah gagal dengan alasan yang sama', () async {
    await expectLater(
      layanan.masuk(email: 'lain@contoh.com', sandi: sandi),
      gagalKarena(JenisGagalAkun.kredensialSalah),
    );
    await expectLater(
      layanan.masuk(email: email, sandi: 'bukan-ini'),
      gagalKarena(JenisGagalAkun.kredensialSalah),
    );
  });

  test('email terdaftar ditolak walaupun huruf besarnya berbeda', () async {
    await expectLater(
      layanan.daftar(nama: 'Lain', email: 'ILHAM@contoh.com', sandi: sandi),
      gagalKarena(JenisGagalAkun.emailTerpakai),
    );
  });

  group('atur ulang kata sandi', () {
    /// Mengganti kata sandi dengan [kode].
    Future<void> atur(String kode) => layanan.aturUlangSandi(
      email: email,
      kode: kode,
      sandiBaru: 'sandi-baru',
    );

    test('sandi baru berlaku dan sandi lama ditolak', () async {
      await layanan.mintaKode(email: email);
      await atur(layanan.kodeContoh(email)!);

      await expectLater(
        layanan.masuk(email: email, sandi: sandi),
        gagalKarena(JenisGagalAkun.kredensialSalah),
      );
      expect(
        (await layanan.masuk(email: email, sandi: 'sandi-baru')).nama,
        'Ilham',
      );
    });

    test('kode masih berlaku sesaat sebelum 15 menit', () async {
      await layanan.mintaKode(email: email);
      waktu = waktu.add(const Duration(minutes: 14, seconds: 59));

      await expectLater(atur(layanan.kodeContoh(email)!), completes);
    });

    test('kode ditolak setelah 15 menit', () async {
      await layanan.mintaKode(email: email);
      waktu = waktu.add(const Duration(minutes: 15));

      await expectLater(
        atur(layanan.kodeContoh(email)!),
        gagalKarena(JenisGagalAkun.kodeTidakBerlaku),
      );
    });

    test('kode hanya bisa dipakai satu kali', () async {
      await layanan.mintaKode(email: email);
      final kode = layanan.kodeContoh(email)!;
      await atur(kode);

      await expectLater(
        atur(kode),
        gagalKarena(JenisGagalAkun.kodeTidakBerlaku),
      );
    });

    test('meminta kode baru membatalkan kode lama', () async {
      await layanan.mintaKode(email: email);
      final lama = layanan.kodeContoh(email)!;
      await layanan.mintaKode(email: email);

      expect(layanan.kodeContoh(email), isNot(lama));
      await expectLater(
        atur(lama),
        gagalKarena(JenisGagalAkun.kodeTidakBerlaku),
      );
    });

    test('email tidak terdaftar tidak menimbulkan kesalahan', () async {
      await expectLater(layanan.mintaKode(email: 'lain@contoh.com'), completes);

      expect(layanan.kodeContoh('lain@contoh.com'), isNull);
    });
  });

  group('ubah nama dan kata sandi', () {
    const sandiBaru = 'sandi-baru-1';

    setUp(() => layanan.masuk(email: email, sandi: sandi));

    test('nama baru dipakai sekarang dan saat masuk lagi', () async {
      final baru = await layanan.ubahNama('Ilham Baru');

      expect((baru.nama, baru.email), ('Ilham Baru', email));
      expect(layanan.penggunaAktif?.nama, 'Ilham Baru');
      await layanan.keluar();
      final masukLagi = await layanan.masuk(email: email, sandi: sandi);
      expect(masukLagi.nama, 'Ilham Baru');
    });

    test('akun lain tidak ikut berganti nama', () async {
      await layanan.ubahNama('Ilham Baru');
      await layanan.keluar();

      final demo = await layanan.masuk(
        email: 'demo@contoh.com',
        sandi: 'demo12345',
      );
      expect(demo.nama, 'Pengguna Demo');
    });

    test('analisis tetap milik akun yang sama setelah nama diubah', () async {
      final analisis = LayananAnalisisContoh(
        penggunaAktif: () => layanan.penggunaAktif,
        jeda: Duration.zero,
      );
      await layanan.keluar();
      await layanan.masuk(email: 'demo@contoh.com', sandi: 'demo12345');
      final sebelum = [for (final a in await analisis.ambilDaftar()) a.id];

      await layanan.ubahNama('Nama Lain');

      final sesudah = [for (final a in await analisis.ambilDaftar()) a.id];
      expect(sebelum, isNotEmpty);
      expect(sesudah, sebelum);
    });

    test('kata sandi lama salah ditolak dan tidak ada yang berubah', () async {
      await expectLater(
        layanan.ubahSandi(sandiLama: 'bukan-ini', sandiBaru: sandiBaru),
        gagalKarena(JenisGagalAkun.sandiLamaSalah),
      );

      await layanan.keluar();
      await expectLater(
        layanan.masuk(email: email, sandi: sandiBaru),
        gagalKarena(JenisGagalAkun.kredensialSalah),
      );
      await expectLater(layanan.masuk(email: email, sandi: sandi), completes);
    });

    test('kata sandi baru berlaku, yang lama ditolak', () async {
      await layanan.ubahSandi(sandiLama: sandi, sandiBaru: sandiBaru);

      await layanan.keluar();
      await expectLater(
        layanan.masuk(email: email, sandi: sandi),
        gagalKarena(JenisGagalAkun.kredensialSalah),
      );
      await expectLater(
        layanan.masuk(email: email, sandi: sandiBaru),
        completes,
      );
    });

    test('pengguna tetap masuk setelah kata sandi diubah', () async {
      await layanan.ubahSandi(sandiLama: sandi, sandiBaru: sandiBaru);

      expect(layanan.penggunaAktif?.email, email);
    });

    test('tanpa sesi, nama dan kata sandi tidak bisa diubah', () async {
      await layanan.keluar();

      await expectLater(
        layanan.ubahNama('Orang Lain'),
        gagalKarena(JenisGagalAkun.belumMasuk),
      );
      await expectLater(
        layanan.ubahSandi(sandiLama: sandi, sandiBaru: sandiBaru),
        gagalKarena(JenisGagalAkun.belumMasuk),
      );
    });
  });
}
