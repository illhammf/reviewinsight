// Pengganti backend untuk sementara. Semua data hanya ada di memori.

import 'dart:math';

import 'layanan_akun.dart';
import 'pengguna.dart';

/// Satu akun di dalam layanan contoh.
class _Akun {
  /// Membuat akun contoh.
  _Akun({required this.pengguna, required this.sandi});

  /// Data yang boleh dilihat halaman lain. Diganti saat nama diubah.
  Pengguna pengguna;

  /// Kata sandi. Tidak pernah ditulis ke penyimpanan HP.
  String sandi;
}

/// Kode atur ulang beserta batas waktunya.
typedef _Kode = ({String isi, DateTime kedaluwarsa});

/// Layanan akun tiruan yang mengikuti aturan PRD 7.1.
///
/// Akun baru hilang ketika aplikasi ditutup. Jangan dipakai untuk rilis.
class LayananAkunContoh implements LayananAkun, PunyaModeContoh {
  /// Membuat layanan dengan akun contoh.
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
    // Pemuatan analisis pertamanya gagal, untuk mencoba tombol "Coba lagi".
    'gagal@contoh.com': _Akun(
      pengguna: const Pengguna(nama: 'Pengguna Uji', email: 'gagal@contoh.com'),
      sandi: 'demo12345',
    ),
  };

  Pengguna? _penggunaAktif;

  /// Pengguna yang sedang masuk, atau `null`.
  ///
  /// Dipakai layanan analisis contoh untuk memilih data miliknya, seperti token
  /// pada backend sungguhan.
  Pengguna? get penggunaAktif => _penggunaAktif;

  /// Mencocokkan email dan kata sandi dengan akun di memori.
  @override
  Future<Pengguna> masuk({required String email, required String sandi}) async {
    await Future<void>.delayed(jeda);
    final akun = _akun[email.toLowerCase()];
    if (akun == null || akun.sandi != sandi) {
      throw const GagalAkun(JenisGagalAkun.kredensialSalah);
    }
    return _penggunaAktif = akun.pengguna;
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

  /// Mengganti nama akun yang sedang masuk. Email tetap sama.
  @override
  Future<Pengguna> ubahNama(String nama) async {
    await Future<void>.delayed(jeda);
    final akun = _akunAktif();
    final baru = Pengguna(nama: nama, email: akun.pengguna.email);
    akun.pengguna = baru;
    return _penggunaAktif = baru;
  }

  /// Mengganti kata sandi jika kata sandi lamanya cocok.
  ///
  /// Pengguna aktif tidak diubah, jadi sesi di HP ini tetap berjalan.
  @override
  Future<void> ubahSandi({
    required String sandiLama,
    required String sandiBaru,
  }) async {
    await Future<void>.delayed(jeda);
    final akun = _akunAktif();
    if (akun.sandi != sandiLama) {
      throw const GagalAkun(JenisGagalAkun.sandiLamaSalah);
    }
    akun.sandi = sandiBaru;
  }

  /// Akun milik pengguna yang sedang masuk. Ditolak jika belum ada.
  ///
  /// Seperti backend yang mengenali pemilik token, bukan email kiriman HP.
  _Akun _akunAktif() {
    final email = _penggunaAktif?.email;
    if (email == null) throw const GagalAkun(JenisGagalAkun.belumMasuk);
    return _akun[email]!;
  }

  /// Melupakan pengguna aktif, sehingga datanya tidak bisa diambil lagi.
  @override
  Future<void> keluar() async => _penggunaAktif = null;

  /// Memperlihatkan kode karena tidak ada email yang benar-benar dikirim.
  @override
  String? kodeContoh(String email) => _kode[email.toLowerCase()]?.isi;
}
