// Mendaftarkan lisensi font Inter ke halaman lisensi bawaan Flutter.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Menyertakan teks lisensi Inter di dalam aplikasi.
///
/// Lisensi OFL mewajibkan salinannya ikut setiap kali font dibagikan, dan APK
/// yang kita bagikan berisi font tersebut.
void daftarkanLisensiFont() {
  LicenseRegistry.addLicense(() async* {
    final isi = await rootBundle.loadString('assets/font/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Inter'], isi);
  });
}
