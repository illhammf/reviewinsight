// Kolom pencarian berbentuk kapsul, dipakai Daftar Analisis dan Daftar Ulasan.

import 'package:flutter/material.dart';

import '../aplikasi/tema/warna.dart';

/// Kolom pencarian dengan ikon cari dan tombol hapus kata.
class KolomCari extends StatelessWidget {
  /// Membuat kolom yang isinya dipegang [pengendali].
  const KolomCari({
    required this.pengendali,
    required this.petunjuk,
    required this.saatBerubah,
    this.saatSelesai,
    super.key,
  });

  /// Pemegang kata yang dicari.
  final TextEditingController pengendali;

  /// Tulisan samar saat kolom masih kosong, misalnya "Cari ulasan...".
  final String petunjuk;

  /// Dijalankan setiap kata berubah.
  final ValueChanged<String> saatBerubah;

  /// Dijalankan saat tombol cari di keyboard ditekan, jika diisi.
  ///
  /// Juga dipakai tombol hapus kata, karena menghapus pencarian sebaiknya
  /// langsung terlihat hasilnya tanpa menunggu.
  final ValueChanged<String>? saatSelesai;

  /// Membuat garis tepi berwarna [warna].
  OutlineInputBorder _tepi(Color warna) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(26),
    borderSide: BorderSide(color: warna, width: 1.5),
  );

  /// Menyusun ikon cari, kolom, dan tombol hapus kata.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme.bodyMedium;
    return TextField(
      controller: pengendali,
      style: teks,
      onChanged: saatBerubah,
      onSubmitted: saatSelesai,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: petunjuk,
        hintStyle: teks?.copyWith(color: Warna.teksIsi),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        prefixIcon: const Icon(Icons.search, size: 26, color: Warna.teksIsi),
        prefixIconConstraints: const BoxConstraints(minWidth: 50),
        // Hanya tombol ini yang disusun ulang setiap kata berubah.
        suffixIcon: ValueListenableBuilder(
          valueListenable: pengendali,
          builder: (_, isi, _) => isi.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: () {
                    pengendali.clear();
                    (saatSelesai ?? saatBerubah)('');
                  },
                  tooltip: 'Hapus pencarian',
                  color: Warna.teksIsi,
                  icon: const Icon(Icons.close),
                ),
        ),
        enabledBorder: _tepi(Warna.garisTepi),
        focusedBorder: _tepi(Warna.utama),
      ),
    );
  }
}
