// Pengganti backend untuk sementara. Semua data hanya ada di memori.

import 'dart:math';

import 'layanan_akun.dart';
import 'pengguna.dart';

/// Satu akun di dalam layanan contoh.
class _Akun {
  /// Membuat akun contoh.
  _Akun({required this.pengguna, required this.sandi});

  /// Data yang boleh dilihat halaman lain.
  final Pengguna pengguna;

  /// Kata sandi. Tidak pernah ditulis ke penyimpanan HP.
  String sandi;
}

/// Kode atur ulang beserta batas waktunya.
typedef _Kode = ({String isi, DateTime kedaluwarsa});

/// Layanan akun tiruan yang mengikuti aturan PRD 7.1.
///
/// Akun baru hilang ketika aplikasi ditutup. Jangan dipakai untuk rilis.
class LayananAkunContoh implements LayananAkun, PunyaModeContoh {
  /// Membuat layanan dengan satu akun contoh.
  ///
  /// [jeda] meniru waktu tunggu internet. [sekarang] dapat diganti saat
  /// pengujian untuk memeriksa kode kedaluwarsa tanpa menunggu 15 menit.
  LayananAkunContoh({
    this.jeda = const Duration(milliseconds: 600),
    this.sekarang = DateTime.now,
  });

  /// Lama menunggu sebelum setiap permintaan dijawab.
  final Duration jeda;

  /// Sumber waktu.
  final DateTime Function() sekarang;

  static const _masaBerlakuKode = Duration(minutes: 15);

  final _acak = Random.secure();
  final _kode = <String, _Kode>{};
  final _akun = <String, _Akun>{
    'demo@contoh.com': _Akun(
      pengguna: const Pengguna(nama: 'Pengguna Demo', email: 'demo@contoh.com'),
      sandi: 'demo12345',
    ),
  };

  /// Mencocokkan email dan kata sandi dengan akun di memori.
  @override
  Future<Pengguna> masuk({required String email, required String sandi}) async {
    await Future<void>.delayed(jeda);
    final akun = _akun[email.toLowerCase()];
    if (akun == null || akun.sandi != sandi) {
      throw const GagalAkun(JenisGagalAkun.kredensialSalah);
    }
    return akun.pengguna;
  }

  /// Menambah akun ke memori jika emailnya belum dipakai.
  @override
  Future<void> daftar({
    required String nama,
    required String email,
    required String sandi,
  }) async {
    await Future<void>.delayed(jeda);
    final kunci = email.toLowerCase();
    if (_akun.containsKey(kunci)) {
      throw const GagalAkun(JenisGagalAkun.emailTerpakai);
    }
    _akun[kunci] = _Akun(
      pengguna: Pengguna(nama: nama, email: kunci),
      sandi: sandi,
    );
  }

  /// Membuat kode baru dan membatalkan kode lama untuk email yang sama.
  @override
  Future<void> mintaKode({required String email}) async {
    await Future<void>.delayed(jeda);
    final kunci = email.toLowerCase();
    if (!_akun.containsKey(kunci)) return;

    final lama = _kode[kunci]?.isi;
    String baru;
    do {
      // Angka nol di depan dipertahankan agar selalu 6 digit.
      baru = _acak.nextInt(1000000).toString().padLeft(6, '0');
    } while (baru == lama);
    _kode[kunci] = (isi: baru, kedaluwarsa: sekarang().add(_masaBerlakuKode));
  }

  /// Mengganti kata sandi jika kodenya cocok, lalu menghapus kode itu.
  @override
  Future<void> aturUlangSandi({
    required String email,
    required String kode,
    required String sandiBaru,
  }) async {
    await Future<void>.delayed(jeda);
    final kunci = email.toLowerCase();
    final tersimpan = _kode[kunci];
    if (tersimpan == null ||
        tersimpan.isi != kode ||
        !sekarang().isBefore(tersimpan.kedaluwarsa)) {
      throw const GagalAkun(JenisGagalAkun.kodeTidakBerlaku);
    }
    _akun[kunci]!.sandi = sandiBaru;
    _kode.remove(kunci);
  }

  /// Tidak melakukan apa-apa, karena layanan contoh tidak membuat sesi.
  @override
  Future<void> keluar() async {}

  /// Memperlihatkan kode karena tidak ada email yang benar-benar dikirim.
  @override
  String? kodeContoh(String email) => _kode[email.toLowerCase()]?.isi;
}
