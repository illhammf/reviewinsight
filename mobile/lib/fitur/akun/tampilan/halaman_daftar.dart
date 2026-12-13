// Halaman Daftar, mengikuti gambar 06 di docs/design/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../aplikasi/konten_bawaan.dart';
import '../../../inti/kolom_isian.dart';
import '../../../inti/tombol_utama.dart';
import '../model/layanan_akun.dart';
import '../model/validasi_akun.dart';
import '../presenter/presenter_daftar.dart';
import 'keadaan_formulir.dart';
import 'kerangka_akun.dart';
import 'kontrak_akun.dart';

/// Halaman untuk membuat akun baru.
class HalamanDaftar extends StatefulWidget {
  /// Membuat halaman Daftar.
  const HalamanDaftar({required this.layanan, super.key});

  /// Layanan yang membuat akun.
  final LayananAkun layanan;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanDaftar> createState() => _HalamanDaftarState();
}

/// Menyimpan isian dan menjalankan perintah [PresenterDaftar].
class _HalamanDaftarState extends State<HalamanDaftar>
    with KeadaanFormulir
    implements TampilanDaftar {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  final _konfirmasi = TextEditingController();

  late final _presenter = PresenterDaftar(
    tampilan: this,
    layanan: widget.layanan,
  );

  /// Melepas presenter dan isian ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    for (final isian in [_nama, _email, _sandi, _konfirmasi]) {
      isian.dispose();
    }
    super.dispose();
  }

  /// Kembali ke halaman Masuk dengan membawa email akun baru.
  @override
  void selesai(String email) {
    if (!masihDibuka) return;
    TextInput.finishAutofillContext();
    Navigator.pop(context, email);
  }

  /// Mengirim isian ke presenter.
  void _daftar() => _presenter.daftar(
    nama: _nama.text,
    email: _email.text,
    sandi: _sandi.text,
    konfirmasi: _konfirmasi.text,
  );

  /// Menyusun formulir pendaftaran.
  @override
  Widget build(BuildContext context) {
    return KerangkaAkun(
      isi: [
        const KepalaAkun(
          judul: 'Buat Akun',
          penjelasan: 'Daftar untuk mulai menggunakan ${KontenBawaan.nama}',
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
        ),
        const SizedBox(height: 19),
        KolomIsian(
          key: kunci(KolomAkun.email),
          label: 'Email',
          ikon: Icons.mail_outline,
          pengendali: _email,
          papanTombol: TextInputType.emailAddress,
          petunjukIsiOtomatis: const [
            AutofillHints.username,
            AutofillHints.email,
          ],
          kesalahan: kesalahan(KolomAkun.email),
          saatBerubah: () => hapusKesalahan(KolomAkun.email),
        ),
        const SizedBox(height: 19),
        KolomIsian(
          key: kunci(KolomAkun.sandi),
          label: 'Kata Sandi',
          ikon: Icons.lock_outline,
          pengendali: _sandi,
          rahasia: true,
          petunjukIsiOtomatis: const [AutofillHints.newPassword],
          kesalahan: kesalahan(KolomAkun.sandi),
          saatBerubah: () => hapusKesalahan(KolomAkun.sandi),
        ),
        const SizedBox(height: 19),
        KolomIsian(
          key: kunci(KolomAkun.konfirmasi),
          label: 'Konfirmasi Kata Sandi',
          ikon: Icons.lock_outline,
          pengendali: _konfirmasi,
          rahasia: true,
          petunjukIsiOtomatis: const [AutofillHints.newPassword],
          kesalahan: kesalahan(KolomAkun.konfirmasi),
          saatBerubah: () => hapusKesalahan(KolomAkun.konfirmasi),
          saatSelesai: _daftar,
        ),
        const SizedBox(height: 50),
        TombolUtama(
          teks: 'Daftar',
          sedangMemproses: memproses,
          saatDitekan: _daftar,
        ),
        const SizedBox(height: 20),
        AjakanPindah(
          tanya: 'Sudah punya akun?',
          tautan: 'Masuk',
          saatDitekan: memproses ? null : () => Navigator.maybePop(context),
        ),
      ],
    );
  }
}
