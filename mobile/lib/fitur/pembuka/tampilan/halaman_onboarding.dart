// Perkenalan tiga halaman untuk pengguna baru (docs/design/02 sampai 04).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../aplikasi/konten_bawaan.dart';
import '../../../aplikasi/rute.dart';
import '../../../aplikasi/tema/warna.dart';
import '../../../inti/tombol_utama.dart';
import '../model/isi_onboarding.dart';
import '../model/penyimpanan_onboarding.dart';
import '../presenter/presenter_onboarding.dart';
import 'ilustrasi_onboarding.dart';
import 'kontrak_onboarding.dart';

/// Halaman onboarding yang dapat digeser atau dilanjutkan dengan tombol.
class HalamanOnboarding extends StatefulWidget {
  /// Membuat halaman onboarding.
  const HalamanOnboarding({required this.penyimpanan, super.key});

  /// Tempat mencatat bahwa onboarding sudah selesai.
  final PenyimpananOnboarding penyimpanan;

  /// Membuat state yang menjalankan perintah presenter.
  @override
  State<HalamanOnboarding> createState() => _HalamanOnboardingState();
}

/// Menjalankan perintah [PresenterOnboarding] dan menggambar halaman.
class _HalamanOnboardingState extends State<HalamanOnboarding>
    implements TampilanOnboarding {
  final _pengendali = PageController();
  late final PresenterOnboarding _presenter;
  int _indeks = 0;
  bool _halamanTerakhir = false;

  /// Membuat presenter saat halaman dibuka.
  @override
  void initState() {
    super.initState();
    _presenter = PresenterOnboarding(
      tampilan: this,
      penyimpanan: widget.penyimpanan,
      jumlahHalaman: KontenBawaan.onboarding.length,
    );
  }

  /// Melepas presenter dan pengendali geser saat halaman ditutup.
  @override
  void dispose() {
    _presenter.tutup();
    _pengendali.dispose();
    super.dispose();
  }

  /// Menggeser ke halaman [indeks] dengan animasi.
  @override
  void geserKe(int indeks) => _pengendali.animateToPage(
    indeks,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeOut,
  );

  /// Menggambar ulang titik indikator dan tulisan tombol.
  @override
  void perbaruiPosisi({required int indeks, required bool halamanTerakhir}) =>
      setState(() {
        _indeks = indeks;
        _halamanTerakhir = halamanTerakhir;
      });

  /// Mengganti onboarding dengan halaman masuk.
  @override
  void bukaMasuk() => Navigator.of(context).pushReplacementNamed(Rute.masuk);

  /// Menyusun tombol Lewati, isi halaman, indikator, dan tombol utama.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    // Jarak dirapatkan di HP pendek agar teks tetap kebagian tempat.
    final jarakBawah = MediaQuery.sizeOf(context).height < 700 ? 20.0 : 44.0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          minimum: EdgeInsets.only(bottom: jarakBawah),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, right: 17),
                  child: TextButton(
                    onPressed: _presenter.lewati,
                    style: TextButton.styleFrom(
                      foregroundColor: Warna.teksIsi,
                      textStyle: teks.labelMedium,
                    ),
                    child: const Text('Lewati'),
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pengendali,
                  onPageChanged: _presenter.halamanBerubah,
                  children: [
                    for (final isi in KontenBawaan.onboarding) _IsiHalaman(isi),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Indikator(
                indeks: _indeks,
                jumlah: KontenBawaan.onboarding.length,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(25, jarakBawah, 25, 0),
                child: TombolUtama(
                  teks: _halamanTerakhir ? 'Mulai' : 'Lanjut',
                  saatDitekan: _presenter.lanjut,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ilustrasi, judul, dan keterangan satu halaman.
class _IsiHalaman extends StatelessWidget {
  /// Membuat isi halaman dari data [isi].
  const _IsiHalaman(this.isi);

  /// Data yang ditampilkan.
  final IsiOnboarding isi;

  /// Menyusun isi. Teks didahulukan, ilustrasi memakai ruang yang tersisa.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, batas) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        // Isi setinggi ruang jika muat, dan dapat digulir jika tidak.
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: batas.maxHeight),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: ConstrainedBox(
                    // Pada desain, ilustrasi dan jarak atasnya memakai 58%.
                    constraints: BoxConstraints(
                      maxHeight: batas.maxHeight * 0.58,
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Hanya kotak ini yang dihitung IntrinsicHeight,
                        // sehingga menjadi tinggi terkecil ilustrasi.
                        const SizedBox(height: 70),
                        Positioned.fill(
                          child: FractionallySizedBox(
                            alignment: Alignment.bottomCenter,
                            heightFactor: 0.86,
                            child: IlustrasiOnboarding(isi.ilustrasi),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 29),
                Text(
                  isi.judul,
                  textAlign: TextAlign.center,
                  style: teks.headlineMedium,
                ),
                const SizedBox(height: 22),
                Text(
                  isi.keterangan,
                  textAlign: TextAlign.center,
                  style: teks.bodyLarge?.copyWith(color: Warna.teksIsi),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Titik penanda halaman yang sedang tampil.
class _Indikator extends StatelessWidget {
  /// Membuat [jumlah] titik dengan titik ke-[indeks] aktif.
  const _Indikator({required this.indeks, required this.jumlah});

  /// Halaman aktif, dihitung mulai dari 0.
  final int indeks;

  /// Banyaknya titik.
  final int jumlah;

  /// Menggambar titik dan menyediakan keterangan untuk pembaca layar.
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Halaman ${indeks + 1} dari $jumlah',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < jumlah; i++)
            Container(
              width: 12,
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 7.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == indeks ? Warna.utama : Warna.indikatorPasif,
              ),
            ),
        ],
      ),
    );
  }
}
