// Halaman Profil sesuai docs/design/14-Profil.png: data akun dan empat menu.

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../akun/model/layanan_akun.dart';
import '../../akun/model/pengguna.dart';
import '../presenter/presenter_profil.dart';
import 'kontrak_profil.dart';
import 'menu_profil.dart';

/// Data akun, menu Edit Profil, Ubah Kata Sandi, Tentang Aplikasi, dan Keluar.
///
/// Halaman ini adalah tab di menu bawah, jadi tidak memakai panah kembali
/// seperti di desain. Tidak ada halaman sebelumnya untuk dituju.
class HalamanProfil extends StatefulWidget {
  /// Membuat Profil untuk [pengguna].
  const HalamanProfil({
    required this.layanan,
    required this.pengguna,
    required this.saatPenggunaBerubah,
    super.key,
  });

  /// Layanan yang mengakhiri sesi.
  final LayananAkun layanan;

  /// Pengguna yang sedang masuk.
  final Pengguna pengguna;

  /// Dipanggil setelah nama berhasil diubah, agar halaman utama menyimpan
  /// data baru dan Beranda ikut memperbarui sapaannya.
  final ValueChanged<Pengguna> saatPenggunaBerubah;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanProfil> createState() => _HalamanProfilState();
}

/// Membuka halaman lain dan menjalankan perintah [PresenterProfil].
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

  /// Menanyakan dengan dialog apakah pengguna ingin keluar.
  ///
  /// Menutup dialog tanpa memilih, misalnya dengan tombol kembali HP, dianggap
  /// Batal.
  @override
  Future<bool> konfirmasiKeluar() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Keluar dari akun?'),
          content: const Text(
            'Untuk membuka analisis lagi, Anda perlu masuk dengan email dan '
            'kata sandi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              style: TextButton.styleFrom(foregroundColor: Warna.kesalahan),
              child: const Text('Keluar'),
            ),
          ],
        ),
      ) ??
      false;

  /// Membuka halaman Masuk dan menutup semua halaman lain.
  @override
  void bukaMasuk() =>
      Navigator.pushNamedAndRemoveUntil(context, Rute.masuk, (_) => false);

  /// Membuka Edit Profil, lalu menerima nama baru jika ada.
  ///
  /// Edit Profil mengembalikan data baru lewat `Navigator.pop`, sama seperti
  /// halaman Daftar mengembalikan email ke halaman Masuk.
  Future<void> _bukaEditProfil() async {
    final baru = await Navigator.pushNamed(
      context,
      Rute.editProfil,
      arguments: widget.pengguna,
    ) as Pengguna?;
    if (baru == null || !mounted) return;
    widget.saatPenggunaBerubah(baru);
    _tampilkanPesan('Nama berhasil diubah.');
  }

  /// Membuka Ubah Kata Sandi, lalu memberi tahu jika berhasil.
  Future<void> _bukaUbahSandi() async {
    final berhasil = await Navigator.pushNamed(context, Rute.ubahSandi);
    if (berhasil != true || !mounted) return;
    _tampilkanPesan('Kata sandi berhasil diubah.');
  }

  /// Menampilkan pesan singkat di bawah layar.
  void _tampilkanPesan(String pesan) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan)));

  /// Menyusun judul, foto pengganti, data akun, dan menu.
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
              'Profil',
              textAlign: TextAlign.center,
              style: teks.headlineSmall,
            ),
          ),
          const SizedBox(height: 40),
          // Gambar orang umum, karena PRD belum menyediakan foto profil.
          Center(
            child: ExcludeSemantics(
              child: ClipOval(
                child: Container(
                  width: 120,
                  height: 120,
                  color: Warna.latarFoto,
                  alignment: Alignment.bottomCenter,
                  child: const Icon(
                    Icons.person,
                    size: 124,
                    color: Warna.gambarFoto,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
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
          KartuMenu(
            baris: [
              BarisMenu(
                ikon: Icons.person_outline,
                teks: 'Edit Profil',
                saatDitekan: _bukaEditProfil,
              ),
              BarisMenu(
                ikon: Icons.lock_outline,
                teks: 'Ubah Kata Sandi',
                saatDitekan: _bukaUbahSandi,
              ),
              BarisMenu(
                ikon: Icons.info_outline,
                teks: 'Tentang Aplikasi',
                saatDitekan: () => Navigator.pushNamed(context, Rute.tentang),
              ),
              BarisMenu(
                ikon: Icons.logout,
                teks: 'Keluar',
                saatDitekan: _presenter.keluar,
                merah: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
