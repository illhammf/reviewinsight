// Keadaan yang sama pada semua halaman formulir akun.

import 'package:flutter/material.dart';

import '../model/validasi_akun.dart';
import 'kontrak_akun.dart';

/// Menjalankan perintah [TampilanFormulir] untuk sebuah halaman.
///
/// Ditulis sekali di sini agar setiap halaman cukup mengurus isinya sendiri.
mixin KeadaanFormulir<T extends StatefulWidget> on State<T>
    implements TampilanFormulir {
  Map<KolomAkun, String> _kesalahan = const {};
  bool _memproses = false;
  final _kunci = {for (final kolom in KolomAkun.values) kolom: GlobalKey()};

  /// Apakah permintaan sedang berjalan.
  bool get memproses => _memproses;

  /// Apakah halaman ini yang sedang dibuka.
  ///
  /// Bernilai `false` sejak pengguna menekan Kembali, walaupun animasinya belum
  /// selesai. Tanpa pemeriksaan ini, jawaban yang datang terlambat dapat
  /// menutup halaman lain.
  bool get masihDibuka => ModalRoute.of(context)?.isCurrent ?? false;

  /// Penanda letak [kolom], dipasang sebagai `key` pada kolom isiannya.
  Key kunci(KolomAkun kolom) => _kunci[kolom]!;

  /// Pesan kesalahan untuk [kolom], atau `null` jika tidak ada.
  String? kesalahan(KolomAkun kolom) => _kesalahan[kolom];

  /// Menghapus pesan pada [kolom] karena isinya sedang diperbaiki.
  void hapusKesalahan(KolomAkun kolom) {
    if (!_kesalahan.containsKey(kolom)) return;
    setState(() => _kesalahan = {..._kesalahan}..remove(kolom));
  }

  /// Menampilkan pesan di bawah kolom yang salah.
  ///
  /// Halaman digulir ke kolom salah yang paling atas. Di layar kecil kolom itu
  /// bisa berada di luar layar, sehingga tombol tampak tidak bereaksi.
  @override
  void tampilkanKesalahan(Map<KolomAkun, String> kesalahan) {
    setState(() => _kesalahan = kesalahan);
    for (final kolom in KolomAkun.values) {
      final letak = _kunci[kolom]!.currentContext;
      if (!kesalahan.containsKey(kolom) || letak == null) continue;
      Scrollable.ensureVisible(
        letak,
        duration: const Duration(milliseconds: 250),
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
      return;
    }
  }

  /// Mengganti tulisan tombol dengan putaran, atau sebaliknya.
  @override
  void tampilkanMemproses(bool memproses) =>
      setState(() => _memproses = memproses);

  /// Menampilkan pesan, menggantikan pesan sebelumnya jika masih ada.
  @override
  void tampilkanPesan(String pesan) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan)));
}
