// Tombol filter topik di samping kolom cari dan lembar pilihan topiknya
// (desain 12, PRD 7.5).

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/format.dart';
import '../../analisis/model/rincian_analisis.dart';

/// Nilai pilihan "Semua topik" di lembar pilihan.
///
/// Nomor topik dari backend selalu dimulai dari 1, jadi 0 aman dipakai
/// sebagai tanda "tidak memilih topik".
const semuaTopik = 0;

/// Tombol kotak berikon filter di samping kolom cari.
///
/// Warnanya ungu muda jika belum ada topik yang dipilih, dan ungu penuh jika
/// sudah. Keterangan tombolnya menyebut topik yang dipilih, sehingga pembaca
/// layar mendengar "Filter topik, Masalah Login dipilih".
class TombolFilterTopik extends StatelessWidget {
  /// Membuat tombol filter dengan [namaTerpilih] sebagai topik sekarang.
  const TombolFilterTopik({
    required this.namaTerpilih,
    required this.saatDitekan,
    super.key,
  });

  /// Nama topik yang sedang dipilih, atau `null` jika belum ada.
  final String? namaTerpilih;

  /// Dijalankan saat tombol ditekan, untuk membuka lembar pilihan topik.
  final VoidCallback saatDitekan;

  /// Menyusun tombol kotak sesuai keadaan pilihan.
  @override
  Widget build(BuildContext context) {
    final aktif = namaTerpilih != null;
    return IconButton(
      onPressed: saatDitekan,
      tooltip: aktif ? 'Filter topik, $namaTerpilih dipilih' : 'Filter topik',
      icon: const Icon(Icons.filter_list),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(52),
        backgroundColor: aktif ? Warna.utama : Warna.utamaPucat,
        foregroundColor: aktif ? Colors.white : Warna.utama,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}

/// Membuka lembar dari bawah layar berisi "Semua topik" dan setiap topik di
/// [daftar], dengan [terpilih] sebagai pilihan sekarang.
///
/// Mengembalikan nomor topik yang dipilih, [semuaTopik] jika pengguna memilih
/// "Semua topik", atau `null` jika lembar ditutup tanpa memilih.
Future<int?> bukaPilihanTopik(
  BuildContext context, {
  required List<Topik> daftar,
  required int? terpilih,
}) => showModalBottomSheet<int>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  builder: (context) => _LembarTopik(daftar: daftar, terpilih: terpilih),
);

/// Isi lembar pilihan topik.
///
/// Hanya satu topik yang bisa dipilih, jadi dipakai tombol radio. Lembar
/// langsung ditutup begitu salah satunya dipilih, agar pengguna tidak perlu
/// menekan tombol "Terapkan".
class _LembarTopik extends StatelessWidget {
  /// Membuat isi lembar untuk [daftar].
  const _LembarTopik({required this.daftar, required this.terpilih});

  /// Topik yang bisa dipilih, urut dari yang terbanyak.
  final List<Topik> daftar;

  /// Topik yang sedang dipilih, atau `null` untuk semua.
  final int? terpilih;

  /// Menyusun judul, pilihan, dan keterangan. Isinya dapat digulir jika
  /// topiknya banyak atau hurufnya diperbesar.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
      child: RadioGroup<int>(
        groupValue: terpilih ?? semuaTopik,
        onChanged: (nilai) => Navigator.pop(context, nilai),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Filter topik',
                style: teks.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 8),
            const RadioListTile<int>(
              value: semuaTopik,
              title: Text('Semua topik'),
            ),
            for (final topik in daftar)
              RadioListTile<int>(
                value: topik.id,
                title: Text(topik.nama),
                // Banyaknya ulasan negatif di topik ini.
                secondary: Text(
                  formatAngka(topik.jumlah),
                  style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
                ),
              ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Topik hanya berisi ulasan negatif.',
                style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
