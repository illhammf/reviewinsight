// Halaman pertama yang tampil saat aplikasi dibuka (docs/design/01).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../aplikasi/konten_bawaan.dart';
import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/logo_aplikasi.dart';
import '../model/penyimpanan_onboarding.dart';
import '../presenter/presenter_splash.dart';
import 'kontrak_splash.dart';

/// Menampilkan logo sementara presenter menentukan halaman berikutnya.
class HalamanSplash extends StatefulWidget {
  /// Membuat halaman splash yang tampil selama [durasi].
  const HalamanSplash({
    required this.penyimpanan,
    this.durasi = durasiSplashBawaan,
    super.key,
  });

  /// Sumber status onboarding.
  final PenyimpananOnboarding penyimpanan;

  /// Lama halaman ini tampil.
  final Duration durasi;

  /// Membuat state yang menjalankan perintah presenter.
  @override
  State<HalamanSplash> createState() => _HalamanSplashState();
}

/// Menjalankan perintah [PresenterSplash] dan menggambar halaman.
class _HalamanSplashState extends State<HalamanSplash>
    implements TampilanSplash {
  late final PresenterSplash _presenter;

  /// Membuat presenter dan langsung memulai hitungan waktu.
  @override
  void initState() {
    super.initState();
    _presenter = PresenterSplash(
      tampilan: this,
      penyimpanan: widget.penyimpanan,
      durasi: widget.durasi,
    )..mulai();
  }

  /// Membatalkan timer saat halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    super.dispose();
  }

  /// Mengganti splash dengan onboarding, sehingga tombol kembali tidak ke sini.
  @override
  void bukaOnboarding() =>
      Navigator.of(context).pushReplacementNamed(Rute.onboarding);

  /// Mengganti splash dengan halaman masuk.
  @override
  void bukaMasuk() => Navigator.of(context).pushReplacementNamed(Rute.masuk);

  /// Menyusun latar gradasi, logo, nama, dan bilah progres.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ikon status bar dibuat putih agar terbaca di atas latar ungu.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: Warna.gradasiSplash),
          child: LayoutBuilder(
            builder: (context, batas) => SingleChildScrollView(
              // Isi memenuhi layar jika muat, dan dapat digulir jika tidak.
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: batas.maxHeight,
                  minWidth: batas.maxWidth,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Angka flex adalah jarak kosong pada desain.
                      const Spacer(flex: 280),
                      const LogoAplikasi(),
                      const SizedBox(height: 34),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        // Nama dikecilkan, bukan dipenggal, jika tidak muat.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            KontenBawaan.nama,
                            style: teks.displaySmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        KontenBawaan.tagline,
                        textAlign: TextAlign.center,
                        style: teks.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontSize: 19,
                          height: 29 / 19,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Spacer(flex: 107),
                      _BilahProgres(durasi: widget.durasi),
                      const Spacer(flex: 151),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bilah yang terisi penuh tepat saat splash berakhir.
class _BilahProgres extends StatelessWidget {
  /// Membuat bilah yang terisi selama [durasi].
  const _BilahProgres({required this.durasi});

  /// Lama pengisian dari kosong sampai penuh.
  final Duration durasi;

  /// Menggerakkan nilai bilah dari 0 ke 1.
  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: durasi,
      builder: (_, nilai, _) => SizedBox(
        width: 253,
        child: LinearProgressIndicator(
          value: nilai,
          minHeight: 12,
          borderRadius: BorderRadius.circular(6),
          color: Warna.progresSplash,
          backgroundColor: const Color(0x33FFFFFF),
        ),
      ),
    );
  }
}
