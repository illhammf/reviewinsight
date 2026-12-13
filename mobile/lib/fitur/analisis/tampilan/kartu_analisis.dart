// Kartu satu analisis di halaman Daftar Analisis.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/format.dart';
import '../../../inti/kartu_putih.dart';
import '../model/analisis.dart';
import 'label_status.dart';

/// Baris keterangan analisis, misalnya "Gojek • 1.250 ulasan • 20 Jun 2025".
///
/// Jumlah ulasan hanya disebut setelah selesai, karena sebelumnya belum pasti.
String keteranganAnalisis(Analisis analisis) => [
  analisis.namaAplikasi,
  if (analisis.status case Selesai(:final hasil))
    '${formatAngka(hasil.total)} ulasan',
  formatTanggal(analisis.dibuatPada),
].join(' • ');

/// Kartu berisi nama, status, dan keterangan analisis.
class KartuAnalisis extends StatelessWidget {
  /// Membuat kartu untuk [analisis].
  const KartuAnalisis({
    required this.analisis,
    required this.sedangDihapus,
    required this.saatDibuka,
    required this.saatDihapus,
    super.key,
  });

  /// Data yang ditampilkan.
  final Analisis analisis;

  /// Jika `true`, kartu tidak bisa ditekan dan menampilkan putaran.
  final bool sedangDihapus;

  /// Aksi ketika kartu ditekan.
  final VoidCallback saatDibuka;

  /// Aksi ketika "Hapus" dipilih.
  final VoidCallback saatDihapus;

  /// Menyusun isi kartu dan tombol pilihannya.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Opacity(
      opacity: sedangDihapus ? 0.5 : 1,
      child: KartuPutih(
        jarak: const EdgeInsets.fromLTRB(19, 22, 6, 22),
        saatDitekan: sedangDihapus ? null : saatDibuka,
        isi: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Label turun ke baris berikutnya jika namanya panjang.
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(analisis.nama, style: teks.titleMedium),
                      LabelStatus(analisis.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    keteranganAnalisis(analisis),
                    style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
                  ),
                  if (analisis.status case Gagal(:final alasan)) ...[
                    const SizedBox(height: 6),
                    Text(
                      alasan,
                      style: teks.bodySmall?.copyWith(color: Warna.kesalahan),
                    ),
                  ],
                ],
              ),
            ),
            sedangDihapus ? _putaran() : _tombolPilihan(),
          ],
        ),
      ),
    );
  }

  /// Putaran selama analisis dihapus, seukuran tombol pilihan.
  Widget _putaran() => const SizedBox.square(
    dimension: 48,
    child: Padding(
      padding: EdgeInsets.all(14),
      child: CircularProgressIndicator(
        strokeWidth: 2.5,
        semanticsLabel: 'Sedang dihapus',
      ),
    ),
  );

  /// Tombol titik tiga berisi pilihan Hapus.
  Widget _tombolPilihan() => PopupMenuButton<void>(
    tooltip: 'Pilihan untuk ${analisis.nama}',
    color: Colors.white,
    icon: const Icon(Icons.more_vert, color: Warna.teksJudul),
    itemBuilder: (_) => [
      PopupMenuItem(
        onTap: saatDihapus,
        child: const Row(
          children: [
            Icon(Icons.delete_outline, color: Warna.kesalahan),
            SizedBox(width: 12),
            Text('Hapus', style: TextStyle(color: Warna.kesalahan)),
          ],
        ),
      ),
    ],
  );
}
