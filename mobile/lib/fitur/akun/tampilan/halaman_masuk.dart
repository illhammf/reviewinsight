// Halaman Masuk, mengikuti gambar 05 di docs/design/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../aplikasi/konten_bawaan.dart';
import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/kolom_isian.dart';
import '../../../inti/logo_aplikasi.dart';
import '../../../inti/tombol_utama.dart';
import '../model/layanan_akun.dart';
import '../model/pengguna.dart';
import '../model/penyimpanan_email.dart';
import '../model/validasi_akun.dart';
import '../presenter/presenter_masuk.dart';
import 'keadaan_formulir.dart';
import 'kerangka_akun.dart';
import 'kontrak_akun.dart';
import 'logo_google.dart';

/// Halaman untuk masuk ke akun yang sudah ada.
class HalamanMasuk extends StatefulWidget {
  /// Membuat halaman Masuk.
  const HalamanMasuk({
    required this.layanan,
    required this.penyimpananEmail,
    super.key,
  });

  /// Layanan yang memeriksa email dan kata sandi.
  final LayananAkun layanan;

  /// Tempat mencatat email untuk "Ingat saya".
  final PenyimpananEmail penyimpananEmail;

  /// Membuat penyimpan keadaan halaman.
  @override
  State<HalamanMasuk> createState() => _HalamanMasukState();
}

/// Menyimpan isian dan menjalankan perintah [PresenterMasuk].
class _HalamanMasukState extends State<HalamanMasuk>
    with KeadaanFormulir
    implements TampilanMasuk {
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  bool _ingatSaya = false;

  late final _presenter = PresenterMasuk(
    tampilan: this,
    layanan: widget.layanan,
    penyimpananEmail: widget.penyimpananEmail,
  );

  /// Memuat email tersimpan.
  @override
  void initState() {
    super.initState();
    _presenter.siapkan();
  }

  /// Melepas presenter dan isian ketika halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  /// Mengisi email dan mencentang "Ingat saya" seperti terakhir kali.
  @override
  void isiEmailTersimpan(String email) => setState(() {
    _email.text = email;
    _ingatSaya = true;
  });

  /// Membuka Beranda dan menutup semua halaman di belakangnya.
  @override
  void bukaBeranda(Pengguna pengguna) {
    // Memberi tahu HP bahwa proses masuk berhasil, agar pengelola kata sandi
    // dapat menawarkan penyimpanan. Aplikasi sendiri tidak menyimpannya.
    TextInput.finishAutofillContext();
    Navigator.pushNamedAndRemoveUntil(
      context,
      Rute.beranda,
      (_) => false,
      arguments: pengguna,
    );
  }

  /// Mengirim isian ke presenter.
  void _masuk() => _presenter.masuk(
    email: _email.text,
    sandi: _sandi.text,
    ingatSaya: _ingatSaya,
  );

  /// Membuka [rute], lalu mengisikan email jika prosesnya selesai.
  ///
  /// [pesan] ditampilkan hanya jika halaman itu ditutup dengan membawa email,
  /// bukan ketika pengguna menekan Kembali.
  Future<void> _bukaLaluIsiEmail(String rute, String pesan) async {
    final email = await Navigator.pushNamed(context, rute) as String?;
    if (email == null || !mounted) return;
    _email.text = email;
    _sandi.clear();
    tampilkanKesalahan(const {});
    tampilkanPesan(pesan);
  }

  /// Menyusun logo, formulir, dan pilihan masuk lainnya.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    final pendek = MediaQuery.sizeOf(context).height < 700;
    return KerangkaAkun(
      adaTombolKembali: false,
      isi: [
        SizedBox(height: pendek ? 24 : 78),
        const Center(child: LogoBerkotak()),
        const SizedBox(height: 15),
        Text(
          KontenBawaan.nama,
          textAlign: TextAlign.center,
          style: teks.headlineLarge,
        ),
        SizedBox(height: pendek ? 8 : 21),
        Text(
          'Masuk ke akun Anda',
          textAlign: TextAlign.center,
          style: teks.bodyLarge?.copyWith(color: Warna.teksIsi),
        ),
        SizedBox(height: pendek ? 24 : 39),
        KolomIsian(
          key: kunci(KolomAkun.email),
          label: 'Email',
          ikon: Icons.person_outline,
          pengendali: _email,
          papanTombol: TextInputType.emailAddress,
          petunjukIsiOtomatis: const [
            AutofillHints.username,
            AutofillHints.email,
          ],
          kesalahan: kesalahan(KolomAkun.email),
          saatBerubah: () => hapusKesalahan(KolomAkun.email),
        ),
        const SizedBox(height: 17),
        KolomIsian(
          key: kunci(KolomAkun.sandi),
          label: 'Kata Sandi',
          ikon: Icons.lock_outline,
          pengendali: _sandi,
          rahasia: true,
          petunjukIsiOtomatis: const [AutofillHints.password],
          kesalahan: kesalahan(KolomAkun.sandi),
          saatBerubah: () => hapusKesalahan(KolomAkun.sandi),
          saatSelesai: _masuk,
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _PilihanIngatSaya(
              dicentang: _ingatSaya,
              saatDitekan: () => setState(() => _ingatSaya = !_ingatSaya),
            ),
            TautanAkun(
              teks: 'Lupa kata sandi?',
              tebal: FontWeight.w600,
              saatDitekan: memproses
                  ? null
                  : () => _bukaLaluIsiEmail(
                      Rute.lupaSandi,
                      'Kata sandi berhasil diganti. Silakan masuk.',
                    ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        TombolUtama(
          teks: 'Masuk',
          sedangMemproses: memproses,
          saatDitekan: _masuk,
        ),
        const SizedBox(height: 22),
        const Text(
          'atau masuk dengan',
          textAlign: TextAlign.center,
          style: TextStyle(color: Warna.teksIsi),
        ),
        const SizedBox(height: 22),
        _TombolGoogle(
          saatDitekan: memproses ? null : _presenter.masukDenganGoogle,
        ),
        const SizedBox(height: 8),
        AjakanPindah(
          tanya: 'Belum punya akun?',
          tautan: 'Daftar',
          saatDitekan: memproses
              ? null
              : () => _bukaLaluIsiEmail(
                  Rute.daftar,
                  'Akun berhasil dibuat. Silakan masuk.',
                ),
        ),
      ],
    );
  }
}

/// Kotak centang "Ingat saya" yang tulisannya ikut bisa ditekan.
class _PilihanIngatSaya extends StatelessWidget {
  /// Membuat pilihan dengan status [dicentang].
  const _PilihanIngatSaya({required this.dicentang, required this.saatDitekan});

  /// Apakah pilihan sedang aktif.
  final bool dicentang;

  /// Aksi untuk membalik pilihan.
  final VoidCallback saatDitekan;

  /// Menyusun kotak centang dan tulisannya sebagai satu tombol.
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      checked: dicentang,
      child: InkWell(
        onTap: saatDitekan,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                dicentang
                    ? Icons.check_box
                    : Icons.check_box_outline_blank_rounded,
                color: dicentang ? Warna.utama : Warna.teksIsi,
              ),
              const SizedBox(width: 9),
              const Text('Ingat saya', style: TextStyle(color: Warna.teksIsi)),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Tombol putih "Masuk dengan Google".
class _TombolGoogle extends StatelessWidget {
  /// Membuat tombol. Tidak bisa ditekan jika [saatDitekan] null.
  const _TombolGoogle({required this.saatDitekan});

  /// Aksi ketika tombol ditekan.
  final VoidCallback? saatDitekan;

  /// Menyusun logo Google dan tulisannya.
  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: saatDitekan,
    style: OutlinedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: Warna.teksJudul,
      minimumSize: const Size.fromHeight(59),
      side: const BorderSide(color: Warna.garisTepi, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LogoGoogle(),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            'Masuk dengan Google',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontSize: 16),
          ),
        ),
      ],
    ),
  );
}
