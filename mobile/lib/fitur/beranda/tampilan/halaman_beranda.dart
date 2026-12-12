// Beranda SEMENTARA. Isinya diganti saat halaman aplikasi utama dikerjakan.

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/tombol_utama.dart';
import '../../akun/model/layanan_akun.dart';
import '../../akun/model/pengguna.dart';
import '../presenter/presenter_beranda.dart';
import 'kontrak_beranda.dart';

/// Tujuan setelah berhasil masuk, dengan tombol untuk keluar.
class HalamanBeranda extends StatefulWidget {
  /// Membuat Beranda untuk [pengguna].
  const HalamanBeranda({
    required this.layanan,
    required this.pengguna,
    super.key,
  });

  /// Layanan yang mengakhiri sesi.
  final LayananAkun layanan;

  /// Pengguna yang sedang masuk.
  final Pengguna pengguna;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanBeranda> createState() => _HalamanBerandaState();
}

/// Menjalankan perintah [PresenterBeranda].
class _HalamanBerandaState extends State<HalamanBeranda>
    implements TampilanBeranda {
  late final _presenter = PresenterBeranda(
    tampilan: this,
    layanan: widget.layanan,
  );

  /// Melepas presenter ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    super.dispose();
  }

  /// Membuka halaman Masuk dan menutup Beranda.
  @override
  void bukaMasuk() =>
      Navigator.pushNamedAndRemoveUntil(context, Rute.masuk, (_) => false);

  /// Menyusun sapaan dan tombol Keluar.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                Text(
                  'Halo, ${widget.pengguna.nama}!',
                  textAlign: TextAlign.center,
                  style: teks.headlineLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  'Beranda dibuat pada tahap berikutnya.',
                  textAlign: TextAlign.center,
                  style: teks.bodyLarge?.copyWith(color: Warna.teksIsi),
                ),
                const SizedBox(height: 32),
                TombolUtama(teks: 'Keluar', saatDitekan: _presenter.keluar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
