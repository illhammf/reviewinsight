// Titik awal aplikasi ReviewInsight.
// Flutter selalu menjalankan fungsi main() di file ini lebih dulu.

import 'package:flutter/material.dart';

import 'aplikasi/aplikasi.dart';
import 'aplikasi/lisensi_font.dart';
import 'fitur/pembuka/model/penyimpanan_onboarding.dart';

/// Menjalankan aplikasi dengan penyimpanan yang sesungguhnya.
///
/// Penyimpanan dipilih di sini, bukan di dalam halaman, agar pengujian dapat
/// menggantinya dengan versi tiruan.
void main() {
  daftarkanLisensiFont();
  runApp(AplikasiReviewInsight(penyimpanan: PenyimpananOnboardingLokal()));
}
