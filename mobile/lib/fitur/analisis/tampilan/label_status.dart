// Label berwarna untuk status analisis.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/label_kecil.dart';
import '../model/analisis.dart';

/// Label "Menunggu", "Diproses", "Selesai", atau "Gagal".
///
/// Warnanya mengikuti docs/design/16. Statusnya selalu ditulis, tidak hanya
/// dibedakan dengan warna, agar dapat dibaca semua orang.
class LabelStatus extends StatelessWidget {
  /// Membuat label untuk [status].
  const LabelStatus(this.status, {super.key});

  /// Status yang ditampilkan.
  final StatusAnalisis status;

  /// Memilih tulisan dan warna sesuai status.
  @override
  Widget build(BuildContext context) {
    final (teks, warnaTeks, warnaLatar) = switch (status) {
      Menunggu() => ('Menunggu', Warna.utamaTua, Warna.utamaPucat),
      Diproses() => ('Diproses', Warna.teksDiproses, Warna.latarDiproses),
      Selesai() => ('Selesai', Warna.teksSelesai, Warna.latarSelesai),
      Gagal() => ('Gagal', Warna.kesalahan, Warna.latarGagal),
    };
    return LabelKecil(teks: teks, warnaTeks: warnaTeks, warnaLatar: warnaLatar);
  }
}
