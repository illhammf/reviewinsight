// Profil SEMENTARA: nama, email, dan tombol Keluar (docs/design/14).

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/kartu_putih.dart';
import '../../akun/model/layanan_akun.dart';
import '../../akun/model/pengguna.dart';
import '../presenter/presenter_profil.dart';
import 'kontrak_profil.dart';

/// Data akun dan tombol untuk keluar.
class HalamanProfil extends StatefulWidget {
  /// Membuat Profil untuk [pengguna].
  const HalamanProfil({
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
  State<HalamanProfil> createState() => _HalamanProfilState();
}

/// Menjalankan perintah [PresenterProfil].
class _HalamanProfilState extends State<HalamanProfil>
    implements TampilanProfil {
  late final _presenter = PresenterProfil(
    tampilan: this,
    layanan: widget.layanan,
  );

  /// Melepas presenter ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    super.dispose();
  }

  /// Membuka halaman Masuk dan menutup semua halaman lain.
  @override
  void bukaMasuk() =>
      Navigator.pushNamedAndRemoveUntil(context, Rute.masuk, (_) => false);

  /// Menyusun foto pengganti, data akun, dan tombol Keluar.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 19, 24, 24),
        children: [
          // Judul diberi semantik kepala agar berbeda dari menu "Profil".
          Semantics(
            header: true,
            child: Text(
              'Profil Saya',
              textAlign: TextAlign.center,
              style: teks.headlineSmall,
            ),
          ),
          const SizedBox(height: 32),
          const CircleAvatar(
            radius: 45,
            backgroundColor: Warna.utamaPucat,
            child: Icon(Icons.person, size: 54, color: Warna.utama),
          ),
          const SizedBox(height: 14),
          Text(
            widget.pengguna.nama,
            textAlign: TextAlign.center,
            style: teks.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(
            widget.pengguna.email,
            textAlign: TextAlign.center,
            style: teks.bodyMedium?.copyWith(color: Warna.teksIsi),
          ),
          const SizedBox(height: 32),
          KartuPutih(
            bergaris: false,
            saatDitekan: _presenter.keluar,
            isi: Row(
              children: [
                const Icon(Icons.logout, color: Warna.kesalahan),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    'Keluar',
                    style: teks.labelLarge?.copyWith(color: Warna.kesalahan),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Edit profil, ubah kata sandi, dan tentang aplikasi dibuat pada '
            'tahap berikutnya.',
            textAlign: TextAlign.center,
            style: teks.bodySmall?.copyWith(color: Warna.teksIsi),
          ),
        ],
      ),
    );
  }
}
