// Titik awal aplikasi ReviewInsight.
// Flutter selalu menjalankan fungsi main() di file ini lebih dulu.

import 'package:flutter/material.dart';

import 'aplikasi/aplikasi.dart';
import 'aplikasi/lisensi_font.dart';
import 'fitur/akun/model/layanan_akun_contoh.dart';
import 'fitur/akun/model/penyimpanan_email.dart';
import 'fitur/analisis/model/layanan_analisis_contoh.dart';
import 'fitur/pembuka/model/penyimpanan_onboarding.dart';
import 'fitur/unggah/model/pemilih_berkas.dart';

/// Menjalankan aplikasi dengan penyimpanan dan layanan yang dipilih di sini.
///
/// Pilihannya tidak ditulis di dalam halaman, agar pengujian dapat menggantinya
/// dengan versi tiruan.
void main() {
  daftarkanLisensiFont();

  // Ganti kedua layanan contoh dengan layanan REST API setelah backend siap.
  final layananAkun = LayananAkunContoh();
  final layananAnalisis = LayananAnalisisContoh(
    penggunaAktif: () => layananAkun.penggunaAktif,
  );

  runApp(
    AplikasiReviewInsight(
      penyimpanan: PenyimpananOnboardingLokal(),
      penyimpananEmail: PenyimpananEmailLokal(),
      layananAkun: layananAkun,
      layananAnalisis: layananAnalisis,
      pemilihBerkas: const PemilihBerkasSistem(),
    ),
  );
}
