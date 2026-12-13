// Pengganti backend untuk sementara. Semua data hanya ada di memori.

import 'dart:async';

import '../../akun/model/pengguna.dart';
import 'analisis.dart';
import 'layanan_analisis.dart';

/// Layanan analisis tiruan yang mengikuti aturan PRD 6.3 dan 7.3 sampai 7.5.
///
/// Angkanya hanya contoh, bukan penilaian terhadap aplikasi yang disebut.
/// Analisis yang dihapus muncul lagi setelah aplikasi dibuka ulang.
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
  final _data = <String, List<Analisis>>{
    'demo@contoh.com': [
      Analisis(
        id: 1,
        nama: 'Ulasan Traveloka',
        namaAplikasi: 'Traveloka',
        dibuatPada: DateTime(2025, 6, 15),
        status: const Selesai(
          HasilSentimen(positif: 403, netral: 117, negatif: 130),
        ),
      ),
      Analisis(
        id: 2,
        nama: 'Ulasan Tokopedia',
        namaAplikasi: 'Tokopedia',
        dibuatPada: DateTime(2025, 6, 17),
        status: const Gagal(
          'Proses analisis terhenti. Unggah ulang file untuk mencoba lagi.',
        ),
      ),
      Analisis(
        id: 3,
        nama: 'Ulasan Shopee',
        namaAplikasi: 'Shopee',
        dibuatPada: DateTime(2025, 6, 18),
        status: const Selesai(
          HasilSentimen(positif: 1100, netral: 300, negatif: 600),
        ),
      ),
      Analisis(
        id: 4,
        nama: 'Ulasan Gojek',
        namaAplikasi: 'Gojek',
        dibuatPada: DateTime(2025, 6, 20),
        status: const Selesai(
          HasilSentimen(positif: 775, netral: 150, negatif: 325),
        ),
      ),
      Analisis(
        id: 5,
        nama: 'Ulasan DANA',
        namaAplikasi: 'DANA',
        dibuatPada: DateTime(2025, 6, 21),
        status: const Diproses(),
      ),
      Analisis(
        id: 6,
        nama: 'Ulasan BRImo',
        namaAplikasi: 'BRImo',
        dibuatPada: DateTime(2025, 6, 22),
        status: const Menunggu(),
      ),
    ],
    'gagal@contoh.com': [
      Analisis(
        id: 7,
        nama: 'Ulasan Blibli',
        namaAplikasi: 'Blibli',
        dibuatPada: DateTime(2025, 6, 10),
        status: const Selesai(
          HasilSentimen(positif: 300, netral: 75, negatif: 125),
        ),
      ),
    ],
  };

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

  /// Email pengguna aktif. Permintaan ditolak jika belum ada yang masuk.
  String _emailAktif() =>
      penggunaAktif()?.email ??
      (throw const GagalAnalisis(JenisGagalAnalisis.belumMasuk));
}
