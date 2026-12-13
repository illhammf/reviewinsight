// Pengganti backend untuk sementara. Semua data hanya ada di memori.

import 'dart:async';

import '../../akun/model/pengguna.dart';
import 'analisis.dart';
import 'data_contoh.dart';
import 'detail_topik.dart';
import 'layanan_analisis.dart';
import 'rincian_analisis.dart';

/// Layanan analisis tiruan yang mengikuti aturan PRD 6.3 dan 7.3 sampai 7.5.
///
/// Isinya ada di `data_contoh.dart`. Angkanya hanya contoh, bukan penilaian
/// terhadap aplikasi yang disebut. Analisis yang dihapus muncul lagi setelah
/// aplikasi dibuka ulang.
class LayananAnalisisContoh implements LayananAnalisis, PunyaDataContoh {
  /// Membuat layanan untuk pengguna yang ditunjuk [penggunaAktif].
  ///
  /// [penggunaAktif] berperan seperti token: ditanyakan pada setiap permintaan,
  /// sehingga data langsung tertutup setelah pengguna keluar. [jeda] meniru
  /// waktu tunggu internet.
  LayananAnalisisContoh({
    required this.penggunaAktif,
    this.jeda = const Duration(milliseconds: 600),
  });

  /// Mengembalikan pengguna yang sedang masuk, atau `null`.
  final Pengguna? Function() penggunaAktif;

  /// Lama menunggu sebelum setiap permintaan dijawab.
  final Duration jeda;

  /// Akun yang pemuatan pertamanya sengaja digagalkan.
  ///
  /// Dipakai untuk mencoba keadaan gagal dan tombol "Coba lagi" di HP.
  final _akanGagal = {'gagal@contoh.com'};

  /// Analisis setiap pengguna, dengan email sebagai kuncinya.
  final _data = buatAnalisisContoh();

  /// Mengembalikan analisis milik pengguna aktif, terbaru lebih dulu.
  @override
  Future<List<Analisis>> ambilDaftar() async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    if (_akanGagal.remove(email)) {
      throw TimeoutException('Kegagalan contoh');
    }
    return [...?_data[email]]
      ..sort((a, b) => b.dibuatPada.compareTo(a.dibuatPada));
  }

  /// Menghapus analisis, tetapi hanya dari daftar milik pengguna aktif.
  @override
  Future<void> hapus(int id) async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    final milikSendiri = _data[email] ?? [];
    final letak = milikSendiri.indexWhere((analisis) => analisis.id == id);
    if (letak < 0) {
      throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan);
    }
    milikSendiri.removeAt(letak);
  }

  /// Mengembalikan rincian, tetapi hanya untuk analisis milik pengguna aktif.
  @override
  Future<RincianAnalisis> ambilRincian(int id) async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    final rincian = _milikSendiri(email, id) ? rincianContoh[id] : null;
    return rincian ??
        (throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan));
  }

  /// Mengembalikan detail topik, tetapi hanya jika analisisnya milik pengguna
  /// aktif.
  @override
  Future<DetailTopik> ambilDetailTopik(int idTopik) async {
    final email = _emailAktif();
    await Future<void>.delayed(jeda);
    final topik = detailTopikContoh[idTopik];
    if (topik == null || !_milikSendiri(email, topik.idAnalisis)) {
      throw const GagalAnalisis(JenisGagalAnalisis.tidakDitemukan);
    }
    return topik.detail;
  }

  /// Apakah analisis bernomor [id] ada di daftar milik [email].
  ///
  /// Analisis yang sudah dihapus tidak ada lagi di daftar, sehingga rinciannya
  /// ikut tertutup.
  bool _milikSendiri(String email, int id) =>
      _data[email]?.any((analisis) => analisis.id == id) ?? false;

  /// Email pengguna aktif. Permintaan ditolak jika belum ada yang masuk.
  String _emailAktif() =>
      penggunaAktif()?.email ??
      (throw const GagalAnalisis(JenisGagalAnalisis.belumMasuk));
}
