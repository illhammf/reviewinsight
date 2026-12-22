// Kolom isian putih berbayang yang dipakai semua formulir.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../aplikasi/tema/warna.dart';

/// Kolom isian dengan ikon, pesan kesalahan, dan tombol mata untuk sandi.
class KolomIsian extends StatefulWidget {
  /// Membuat kolom berlabel [label] yang isinya dipegang [pengendali].
  const KolomIsian({
    required this.label,
    required this.ikon,
    required this.pengendali,
    required this.petunjukIsiOtomatis,
    this.kesalahan,
    this.saatBerubah,
    this.saatSelesai,
    this.rahasia = false,
    this.hanyaDibaca = false,
    this.papanTombol = TextInputType.text,
    this.hurufBesar = TextCapitalization.none,
    this.penyaring,
    super.key,
  });

  /// Nama kolom.
  final String label;

  /// Ikon di sebelah kiri.
  final IconData ikon;

  /// Pemegang isi kolom.
  final TextEditingController pengendali;

  /// Jenis data kolom ini, agar pengelola kata sandi di HP dapat mengisinya.
  final List<String> petunjukIsiOtomatis;

  /// Pesan di bawah kolom, atau `null` jika tidak ada kesalahan.
  final String? kesalahan;

  /// Dijalankan setiap isi berubah.
  final VoidCallback? saatBerubah;

  /// Dijalankan dari tombol selesai di keyboard.
  ///
  /// Jika `null`, tombol itu berpindah ke kolom berikutnya.
  final VoidCallback? saatSelesai;

  /// Jika `true`, isinya disamarkan dan tombol mata ditampilkan.
  final bool rahasia;

  /// Jika `true`, isinya hanya ditampilkan dan tidak bisa diubah, misalnya
  /// email di Edit Profil. Latarnya abu-abu agar terlihat berbeda.
  final bool hanyaDibaca;

  /// Jenis keyboard.
  final TextInputType papanTombol;

  /// Aturan huruf besar otomatis.
  final TextCapitalization hurufBesar;

  /// Pembatas karakter yang boleh diketik.
  final List<TextInputFormatter>? penyaring;

  /// Membuat penyimpan status tombol mata.
  @override
  State<KolomIsian> createState() => _KolomIsianState();
}

/// Menyimpan apakah isi kolom rahasia sedang diperlihatkan.
class _KolomIsianState extends State<KolomIsian> {
  bool _terlihat = false;

  /// Membuat garis tepi berwarna [warna].
  OutlineInputBorder _tepi(Color warna, {double tebal = 1.5}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: warna, width: tebal),
      );

  /// Menyusun kolom dan pesan kesalahan di bawahnya.
  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme.bodyMedium;
    final kesalahan = widget.kesalahan;
    final adaKesalahan = kesalahan != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F4B16A8),
                blurRadius: 6,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: TextField(
            controller: widget.pengendali,
            readOnly: widget.hanyaDibaca,
            style: widget.hanyaDibaca
                ? teks?.copyWith(color: Warna.teksIsi)
                : teks,
            obscureText: widget.rahasia && !_terlihat,
            // Jenis keyboard ini membuat keyboard tidak mempelajari kata
            // sandi, termasuk ketika isinya sedang diperlihatkan.
            keyboardType: widget.rahasia
                ? TextInputType.visiblePassword
                : widget.papanTombol,
            autocorrect: false,
            enableSuggestions: !widget.rahasia,
            textCapitalization: widget.hurufBesar,
            inputFormatters: widget.penyaring,
            autofillHints: widget.petunjukIsiOtomatis,
            textInputAction: widget.saatSelesai == null
                ? TextInputAction.next
                : TextInputAction.done,
            onChanged: (_) => widget.saatBerubah?.call(),
            onSubmitted: (_) => widget.saatSelesai?.call(),
            decoration: InputDecoration(
              labelText: widget.label,
              labelStyle: teks?.copyWith(color: Warna.teksIsi),
              filled: true,
              fillColor: widget.hanyaDibaca ? Warna.latarNetral : Colors.white,
              // Jarak kiri menjauhkan label yang mengecil dari sudut kolom.
              contentPadding: const EdgeInsets.fromLTRB(16, 19.5, 0, 19.5),
              prefixIcon: Icon(widget.ikon, size: 24, color: Warna.teksIsi),
              prefixIconConstraints: const BoxConstraints(minWidth: 54),
              suffixIcon: widget.rahasia
                  ? _tombolMata()
                  : const SizedBox(width: 16),
              suffixIconConstraints: const BoxConstraints(),
              enabledBorder: _tepi(
                adaKesalahan ? Warna.kesalahan : Warna.garisTepi,
              ),
              // Kolom yang tidak bisa diubah tidak diberi garis ungu, agar
              // tidak tampak seperti sedang menunggu ketikan.
              focusedBorder: widget.hanyaDibaca
                  ? _tepi(Warna.garisTepi)
                  : _tepi(
                      adaKesalahan ? Warna.kesalahan : Warna.utama,
                      tebal: 2,
                    ),
            ),
          ),
        ),
        if (adaKesalahan)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            // Pembaca layar langsung membacakan pesan yang baru muncul.
            child: Semantics(
              liveRegion: true,
              child: Text(
                kesalahan,
                style: teks?.copyWith(fontSize: 13, color: Warna.kesalahan),
              ),
            ),
          ),
      ],
    );
  }

  /// Tombol untuk memperlihatkan atau menyamarkan kata sandi.
  Widget _tombolMata() => Padding(
    padding: const EdgeInsets.only(right: 5),
    child: IconButton(
      onPressed: () => setState(() => _terlihat = !_terlihat),
      tooltip: _terlihat ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
      color: Warna.teksIsi,
      icon: Icon(
        _terlihat ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
    ),
  );
}
