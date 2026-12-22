// Logika halaman Status Proses: menanyakan status analisis secara berkala.

import 'dart:async';
import 'dart:developer';

import '../../analisis/model/analisis.dart';
import '../../analisis/model/layanan_analisis.dart';
import '../tampilan/kontrak_unggah.dart';

/// Menanyakan status analisis setiap [selang] sampai Selesai atau Gagal.
///
/// Cara ini disebut *polling*: aplikasi bertanya berulang-ulang, karena
/// backend tidak bisa mengabari aplikasi lebih dulu. Pertanyaan berhenti saat
/// status sudah akhir, saat halaman ditutup, dan selama aplikasi berada di
/// latar belakang, agar baterai dan kuota tidak terbuang.
class PresenterStatusProses {
  /// Membuat presenter untuk [analisis].
  PresenterStatusProses({
    required this.tampilan,
    required this.layanan,
    // Dipanggil dengan nama `analisis:`. Garis bawah hanya membuat field-nya
    // privat, sehingga statusnya tidak bisa diubah dari luar.
    required this._analisis,
    this.selang = const Duration(seconds: 3),
  });

  /// Halaman yang diperintah.
  final TampilanStatusProses tampilan;

  /// Sumber status analisis.
  final LayananAnalisis layanan;

  /// Jarak waktu antara dua pertanyaan.
  final Duration selang;

  Analisis _analisis;
  Timer? _pewaktu;
  bool _dijeda = false;
  bool _ditutup = false;
  bool _tidakAda = false;

  // Bertambah setiap kali bertanya, agar jawaban pertanyaan lama yang datang
  // terlambat bisa dikenali dan dibuang.
  int _putaran = 0;

  /// Analisis dengan status terakhir yang diketahui.
  ///
  /// Dipakai halaman untuk tombol Lihat Hasil dan Unggah Ulang.
  Analisis get analisis => _analisis;

  /// Apakah status sudah tidak akan berubah lagi.
  bool get _statusAkhir => switch (_analisis.status) {
    Selesai() || Gagal() => true,
    Menunggu() || Diproses() => false,
  };

  /// Menampilkan status awal, lalu mulai bertanya jika belum selesai.
  void mulai() {
    tampilan.tampilkanStatus(_analisis, gangguan: false);
    _jadwalkan();
  }

  /// Berhenti bertanya sementara, misalnya saat aplikasi ke latar belakang.
  void jeda() {
    _dijeda = true;
    _pewaktu?.cancel();
  }

  /// Bertanya lagi saat aplikasi kembali dibuka.
  ///
  /// Pertanyaan langsung dikirim tanpa menunggu [selang], karena status bisa
  /// saja sudah berubah selama aplikasi ditinggal.
  void lanjut() {
    if (!_dijeda) return;
    _dijeda = false;
    if (!_berhenti) unawaited(_tanya());
  }

  /// Menandai halaman sudah ditutup, lalu berhenti bertanya.
  void tutup() {
    _ditutup = true;
    _pewaktu?.cancel();
  }

  /// Apakah pertanyaan tidak perlu dikirim lagi sama sekali.
  bool get _berhenti => _ditutup || _tidakAda || _statusAkhir;

  /// Memasang pewaktu untuk pertanyaan berikutnya, jika masih perlu.
  void _jadwalkan() {
    _pewaktu?.cancel();
    if (_berhenti || _dijeda) return;
    _pewaktu = Timer(selang, _tanya);
  }

  /// Menanyakan status sekali, menampilkan jawabannya, lalu menjadwalkan
  /// pertanyaan berikutnya.
  Future<void> _tanya() async {
    final putaran = ++_putaran;
    try {
      final baru = await layanan.ambilAnalisis(_analisis.id);
      if (_basi(putaran)) return;
      _analisis = baru;
      tampilan.tampilkanStatus(baru, gangguan: false);
    } on GagalAnalisis catch (gagal) {
      if (_basi(putaran)) return;
      if (gagal.jenis == JenisGagalAnalisis.tidakDitemukan) {
        _tidakAda = true;
        tampilan.tampilkanTidakDitemukan();
      } else {
        tampilan.tampilkanStatus(_analisis, gangguan: true);
      }
    } on Exception catch (gangguan) {
      log('Status gagal diperbarui: ${gangguan.runtimeType}');
      if (_basi(putaran)) return;
      // Status terakhir tetap tampil dengan catatan, lalu dicoba lagi.
      tampilan.tampilkanStatus(_analisis, gangguan: true);
    }
    _jadwalkan();
  }

  /// Apakah jawaban untuk pertanyaan [putaran] tidak perlu dipakai lagi.
  bool _basi(int putaran) => _ditutup || putaran != _putaran;
}
