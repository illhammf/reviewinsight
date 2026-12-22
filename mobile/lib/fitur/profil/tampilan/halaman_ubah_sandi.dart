// Halaman Ubah Kata Sandi: kata sandi lama, kata sandi baru, dan konfirmasi.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../inti/kolom_isian.dart';
import '../../../inti/tombol_utama.dart';
import '../../akun/model/layanan_akun.dart';
import '../../akun/model/validasi_akun.dart';
import '../../akun/tampilan/keadaan_formulir.dart';
import '../../akun/tampilan/kerangka_akun.dart';
import '../presenter/presenter_ubah_sandi.dart';
import 'kontrak_profil.dart';

/// Formulir penggantian kata sandi bagi pengguna yang sedang masuk.
///
/// Saat ditutup setelah berhasil, halaman ini mengembalikan `true` kepada
/// Profil. Pengguna tetap masuk di HP ini.
class HalamanUbahSandi extends StatefulWidget {
  /// Membuat halaman Ubah Kata Sandi.
  const HalamanUbahSandi({required this.layanan, super.key});

  /// Layanan yang memeriksa kata sandi lama dan menyimpan yang baru.
  final LayananAkun layanan;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanUbahSandi> createState() => _HalamanUbahSandiState();
}

/// Menyimpan isian dan menjalankan perintah [PresenterUbahSandi].
///
/// Isian kata sandi hanya ada di memori selama halaman terbuka, lalu dibuang
/// bersama halamannya.
class _HalamanUbahSandiState extends State<HalamanUbahSandi>
    with KeadaanFormulir
    implements TampilanUbahSandi {
  final _sandiLama = TextEditingController();
  final _sandiBaru = TextEditingController();
  final _konfirmasi = TextEditingController();

  late final _presenter = PresenterUbahSandi(
    tampilan: this,
    layanan: widget.layanan,
  );

  /// Melepas presenter dan isian ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    for (final isian in [_sandiLama, _sandiBaru, _konfirmasi]) {
      isian.dispose();
    }
    super.dispose();
  }

  /// Kembali ke Profil dengan tanda berhasil.
  ///
  /// `finishAutofillContext` memberi kesempatan pengelola kata sandi di HP
  /// menawarkan penyimpanan kata sandi baru. Pilihannya ada pada pengguna.
  @override
  void selesai() {
    if (!masihDibuka) return;
    TextInput.finishAutofillContext();
    Navigator.pop(context, true);
  }

  /// Mengirim isian ke presenter.
  void _simpan() => _presenter.simpan(
    sandiLama: _sandiLama.text,
    sandiBaru: _sandiBaru.text,
    konfirmasi: _konfirmasi.text,
  );

  /// Menyusun ketiga kolom kata sandi dan tombol Simpan.
  @override
  Widget build(BuildContext context) {
    return KerangkaAkun(
      isi: [
        const KepalaAkun(
          judul: 'Ubah Kata Sandi',
          penjelasan:
              'Masukkan kata sandi lama, lalu buat kata sandi baru minimal '
              '$panjangSandiMinimal karakter.',
        ),
        KolomIsian(
          key: kunci(KolomAkun.sandiLama),
          label: 'Kata Sandi Lama',
          ikon: Icons.lock_outline,
          pengendali: _sandiLama,
          rahasia: true,
          petunjukIsiOtomatis: const [AutofillHints.password],
          kesalahan: kesalahan(KolomAkun.sandiLama),
          saatBerubah: () => hapusKesalahan(KolomAkun.sandiLama),
        ),
        const SizedBox(height: 19),
        KolomIsian(
          key: kunci(KolomAkun.sandi),
          label: 'Kata Sandi Baru',
          ikon: Icons.lock_reset,
          pengendali: _sandiBaru,
          rahasia: true,
          petunjukIsiOtomatis: const [AutofillHints.newPassword],
          kesalahan: kesalahan(KolomAkun.sandi),
          saatBerubah: () => hapusKesalahan(KolomAkun.sandi),
        ),
        const SizedBox(height: 19),
        KolomIsian(
          key: kunci(KolomAkun.konfirmasi),
          label: 'Konfirmasi Kata Sandi Baru',
          ikon: Icons.lock_reset,
          pengendali: _konfirmasi,
          rahasia: true,
          petunjukIsiOtomatis: const [AutofillHints.newPassword],
          kesalahan: kesalahan(KolomAkun.konfirmasi),
          saatBerubah: () => hapusKesalahan(KolomAkun.konfirmasi),
          saatSelesai: _simpan,
        ),
        const SizedBox(height: 32),
        TombolUtama(
          teks: 'Simpan kata sandi',
          sedangMemproses: memproses,
          saatDitekan: _simpan,
        ),
      ],
    );
  }
}
