// Halaman Atur Ulang Kata Sandi: langkah kedua, memakai kode dari email.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../inti/kolom_isian.dart';
import '../../../inti/kotak_keterangan.dart';
import '../../../inti/tombol_utama.dart';
import '../model/layanan_akun.dart';
import '../model/validasi_akun.dart';
import '../presenter/presenter_atur_ulang_sandi.dart';
import 'keadaan_formulir.dart';
import 'kerangka_akun.dart';
import 'kontrak_akun.dart';

/// Halaman untuk mengisi kode dan membuat kata sandi baru.
class HalamanAturUlangSandi extends StatefulWidget {
  /// Membuat halaman untuk akun beralamat [email].
  const HalamanAturUlangSandi({
    required this.layanan,
    required this.email,
    super.key,
  });

  /// Layanan yang memeriksa kode.
  final LayananAkun layanan;

  /// Email yang diisi di halaman sebelumnya.
  final String email;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanAturUlangSandi> createState() => _HalamanAturUlangSandiState();
}

/// Menyimpan isian dan menjalankan perintah [PresenterAturUlangSandi].
class _HalamanAturUlangSandiState extends State<HalamanAturUlangSandi>
    with KeadaanFormulir
    implements TampilanAturUlangSandi {
  final _kode = TextEditingController();
  final _sandi = TextEditingController();
  final _konfirmasi = TextEditingController();

  /// Isi kotak mode contoh, atau `null` jika kotaknya tidak ditampilkan.
  String? _keteranganContoh;

  late final _presenter = PresenterAturUlangSandi(
    tampilan: this,
    layanan: widget.layanan,
    email: widget.email,
  );

  /// Meminta presenter menentukan perlu tidaknya kotak mode contoh.
  @override
  void initState() {
    super.initState();
    _presenter.siapkan();
  }

  /// Melepas presenter dan isian ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    for (final isian in [_kode, _sandi, _konfirmasi]) {
      isian.dispose();
    }
    super.dispose();
  }

  /// Menampilkan kode di layar karena tidak ada email yang dikirim.
  @override
  void tampilkanModeContoh(String? kode) => setState(() {
    _keteranganContoh = kode == null
        ? 'Mode contoh: email ini tidak terdaftar, jadi tidak ada kode.'
        : 'Mode contoh: email tidak benar-benar dikirim. Kode Anda $kode.';
  });

  /// Kembali dengan membawa email sebagai tanda berhasil.
  @override
  void selesai(String email) {
    if (!masihDibuka) return;
    TextInput.finishAutofillContext();
    Navigator.pop(context, email);
  }

  /// Mengirim isian ke presenter.
  void _simpan() => _presenter.simpan(
    kode: _kode.text,
    sandi: _sandi.text,
    konfirmasi: _konfirmasi.text,
  );

  /// Menyusun keterangan, formulir, dan tombol kirim ulang.
  @override
  Widget build(BuildContext context) {
    final keteranganContoh = _keteranganContoh;
    return KerangkaAkun(
      isi: [
        KepalaAkun(
          judul: 'Atur Ulang Kata Sandi',
          penjelasan:
              'Jika ${widget.email} terdaftar, kode 6 angka sudah dikirim '
              'ke email tersebut.',
        ),
        if (keteranganContoh != null) ...[
          KotakKeterangan(teks: keteranganContoh, ikon: Icons.science_outlined),
          const SizedBox(height: 12),
        ],
        const KotakKeterangan(
          teks: 'Kode berlaku 15 menit dan hanya dapat digunakan sekali.',
        ),
        const SizedBox(height: 19),
        KolomIsian(
          key: kunci(KolomAkun.kode),
          label: 'Kode Verifikasi',
          ikon: Icons.pin_outlined,
          pengendali: _kode,
          papanTombol: TextInputType.number,
          penyaring: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(panjangKode),
          ],
          petunjukIsiOtomatis: const [AutofillHints.oneTimeCode],
          kesalahan: kesalahan(KolomAkun.kode),
          saatBerubah: () => hapusKesalahan(KolomAkun.kode),
        ),
        const SizedBox(height: 19),
        KolomIsian(
          key: kunci(KolomAkun.sandi),
          label: 'Kata Sandi Baru',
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
          label: 'Konfirmasi Kata Sandi Baru',
          ikon: Icons.lock_outline,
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
        const SizedBox(height: 12),
        Center(
          child: TautanAkun(
            teks: 'Kirim ulang kode',
            saatDitekan: memproses ? null : _presenter.kirimUlangKode,
          ),
        ),
      ],
    );
  }
}
