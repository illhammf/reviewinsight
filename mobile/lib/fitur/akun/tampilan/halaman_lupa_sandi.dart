// Halaman Lupa Kata Sandi: langkah pertama, meminta kode lewat email.

import 'package:flutter/material.dart';

import '../../../aplikasi/rute.dart';
import '../../../inti/kolom_isian.dart';
import '../../../inti/tombol_utama.dart';
import '../model/layanan_akun.dart';
import '../model/validasi_akun.dart';
import '../presenter/presenter_lupa_sandi.dart';
import 'keadaan_formulir.dart';
import 'kerangka_akun.dart';
import 'kontrak_akun.dart';

/// Halaman untuk meminta kode atur ulang.
class HalamanLupaSandi extends StatefulWidget {
  /// Membuat halaman Lupa Kata Sandi.
  const HalamanLupaSandi({required this.layanan, super.key});

  /// Layanan yang mengirim kode.
  final LayananAkun layanan;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanLupaSandi> createState() => _HalamanLupaSandiState();
}

/// Menyimpan isian dan menjalankan perintah [PresenterLupaSandi].
class _HalamanLupaSandiState extends State<HalamanLupaSandi>
    with KeadaanFormulir
    implements TampilanLupaSandi {
  final _email = TextEditingController();

  late final _presenter = PresenterLupaSandi(
    tampilan: this,
    layanan: widget.layanan,
  );

  /// Melepas presenter dan isian ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    _email.dispose();
    super.dispose();
  }

  /// Membuka halaman pengisian kode.
  ///
  /// Jika kata sandi berhasil diganti, halaman ini ikut ditutup sehingga
  /// pengguna langsung kembali ke halaman Masuk.
  @override
  Future<void> bukaAturUlang(String email) async {
    if (!masihDibuka) return;
    final hasil = await Navigator.pushNamed(
      context,
      Rute.aturUlangSandi,
      arguments: email,
    );
    if (hasil != null && mounted) Navigator.pop(context, hasil);
  }

  /// Mengirim email ke presenter.
  void _kirim() => _presenter.kirimKode(email: _email.text);

  /// Menyusun kolom email dan tombol kirim.
  @override
  Widget build(BuildContext context) {
    return KerangkaAkun(
      isi: [
        const KepalaAkun(
          judul: 'Lupa Kata Sandi',
          penjelasan:
              'Masukkan email akun Anda untuk menerima kode verifikasi.',
        ),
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
          saatSelesai: _kirim,
        ),
        const SizedBox(height: 32),
        TombolUtama(
          teks: 'Kirim kode verifikasi',
          sedangMemproses: memproses,
          saatDitekan: _kirim,
        ),
      ],
    );
  }
}
