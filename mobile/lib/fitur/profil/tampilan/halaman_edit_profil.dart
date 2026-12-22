// Halaman Edit Profil: mengubah nama. Email hanya ditampilkan.

import 'package:flutter/material.dart';

import '../../../aplikasi/tema/warna.dart';
import '../../../inti/kolom_isian.dart';
import '../../../inti/tombol_utama.dart';
import '../../akun/model/layanan_akun.dart';
import '../../akun/model/pengguna.dart';
import '../../akun/model/validasi_akun.dart';
import '../../akun/tampilan/keadaan_formulir.dart';
import '../../akun/tampilan/kerangka_akun.dart';
import '../presenter/presenter_edit_profil.dart';
import 'kontrak_profil.dart';

/// Formulir nama lengkap, dengan email yang tidak bisa diubah.
///
/// Saat ditutup setelah berhasil, halaman ini mengembalikan [Pengguna] yang
/// baru kepada Profil.
class HalamanEditProfil extends StatefulWidget {
  /// Membuat halaman untuk mengubah nama [pengguna].
  const HalamanEditProfil({
    required this.layanan,
    required this.pengguna,
    super.key,
  });

  /// Layanan yang menyimpan nama baru.
  final LayananAkun layanan;

  /// Data pengguna saat halaman dibuka.
  final Pengguna pengguna;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanEditProfil> createState() => _HalamanEditProfilState();
}

/// Menyimpan isian dan menjalankan perintah [PresenterEditProfil].
class _HalamanEditProfilState extends State<HalamanEditProfil>
    with KeadaanFormulir
    implements TampilanEditProfil {
  late final _nama = TextEditingController(text: widget.pengguna.nama);
  late final _email = TextEditingController(text: widget.pengguna.email);

  late final _presenter = PresenterEditProfil(
    tampilan: this,
    layanan: widget.layanan,
    pengguna: widget.pengguna,
  );

  /// Melepas presenter dan isian ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    _nama.dispose();
    _email.dispose();
    super.dispose();
  }

  /// Kembali ke Profil membawa [pengguna] yang baru, atau `null`.
  @override
  void selesai(Pengguna? pengguna) {
    if (!masihDibuka) return;
    Navigator.pop(context, pengguna);
  }

  /// Mengirim isian ke presenter.
  void _simpan() => _presenter.simpan(_nama.text);

  /// Menyusun kolom nama, kolom email, dan tombol Simpan.
  @override
  Widget build(BuildContext context) {
    return KerangkaAkun(
      isi: [
        const KepalaAkun(
          judul: 'Edit Profil',
          penjelasan: 'Nama tampil di Beranda dan Profil.',
        ),
        KolomIsian(
          key: kunci(KolomAkun.nama),
          label: 'Nama Lengkap',
          ikon: Icons.person_outline,
          pengendali: _nama,
          papanTombol: TextInputType.name,
          hurufBesar: TextCapitalization.words,
          petunjukIsiOtomatis: const [AutofillHints.name],
          kesalahan: kesalahan(KolomAkun.nama),
          saatBerubah: () => hapusKesalahan(KolomAkun.nama),
          saatSelesai: _simpan,
        ),
        const SizedBox(height: 19),
        KolomIsian(
          label: 'Email',
          ikon: Icons.mail_outline,
          pengendali: _email,
          petunjukIsiOtomatis: const [],
          hanyaDibaca: true,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(
            'Email dipakai untuk masuk dan menerima kode atur ulang kata '
            'sandi, sehingga tidak dapat diubah.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Warna.teksIsi),
          ),
        ),
        const SizedBox(height: 32),
        TombolUtama(
          teks: 'Simpan',
          sedangMemproses: memproses,
          saatDitekan: _simpan,
        ),
      ],
    );
  }
}
