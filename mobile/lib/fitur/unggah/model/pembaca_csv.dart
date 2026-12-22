// Pembaca CSV kecil yang membaca teks huruf demi huruf.

/// Dilempar jika ada tanda kutip pembuka yang tidak pernah ditutup.
class TandaKutipTerbuka implements Exception {
  /// Membuat kesalahan untuk tanda kutip di [baris].
  const TandaKutipTerbuka(this.baris);

  /// Nomor baris di file, dimulai dari 1, tempat tanda kutip itu dibuka.
  ///
  /// Ini baris seperti yang terlihat di Notepad, bukan nomor baris data,
  /// agar pengguna mudah menemukannya.
  final int baris;
}

// Kode huruf yang punya arti khusus di CSV.
const _kutip = 0x22; // "
const _koma = 0x2C; // ,
const _titikKoma = 0x3B; // ;
const _barisBaru = 0x0A; // \n
const _kembaliKereta = 0x0D; // \r

/// Membaca [teks] CSV menjadi daftar baris, dan setiap baris berisi sel.
///
/// Aturannya, yang juga menjadi acuan backend (lihat `docs/contoh_csv/`):
///
/// - Tanda BOM di awal teks dibuang.
/// - Pemisahnya titik koma jika baris judul berisi titik koma dan tidak berisi
///   koma di luar tanda kutip. Selain itu, pemisahnya koma.
/// - `\r\n`, `\n`, dan `\r` di luar tanda kutip mengakhiri baris. Baris baru di
///   akhir teks tidak menambah baris, tetapi baris kosong di tengah menjadi
///   baris berisi satu sel kosong.
/// - Sel yang diawali tanda kutip boleh berisi pemisah dan baris baru. Dua
///   tanda kutip di dalamnya berarti satu tanda kutip.
/// - Tanda kutip di tengah sel biasa dibaca apa adanya.
///
/// Melempar [TandaKutipTerbuka] jika tanda kutip tidak ditutup sampai akhir.
List<List<String>> bacaCsv(String teks) {
  final awal = teks.startsWith('﻿') ? 1 : 0;
  final pemisah = _kenaliPemisah(teks, awal);
  final hasil = <List<String>>[];
  var baris = <String>[];
  final sel = StringBuffer();

  var dalamKutip = false;
  // Apakah sel ini diawali tanda kutip. Tanda kutip berikutnya di sel yang
  // sama tidak lagi membuka tanda kutip.
  var selBerkutip = false;
  // Apakah baris sekarang sudah berisi sesuatu, untuk baris terakhir yang
  // tidak diakhiri baris baru.
  var barisBerisi = false;
  var nomorBaris = 1;
  var barisKutip = 0;

  /// Memindahkan isi [sel] ke [baris], lalu memulai sel baru.
  void akhiriSel() {
    baris.add(sel.toString());
    sel.clear();
    selBerkutip = false;
  }

  /// Menutup sel terakhir, lalu memindahkan [baris] ke [hasil].
  void akhiriBaris() {
    akhiriSel();
    hasil.add(baris);
    baris = <String>[];
    barisBerisi = false;
  }

  for (var i = awal; i < teks.length; i++) {
    final huruf = teks.codeUnitAt(i);
    final berikutnya = i + 1 < teks.length ? teks.codeUnitAt(i + 1) : -1;

    if (dalamKutip) {
      if (huruf == _kutip && berikutnya == _kutip) {
        sel.writeCharCode(_kutip);
        i++;
      } else if (huruf == _kutip) {
        dalamKutip = false;
      } else {
        // \r\n dihitung sekali, yaitu saat \n.
        if (huruf == _barisBaru ||
            (huruf == _kembaliKereta && berikutnya != _barisBaru)) {
          nomorBaris++;
        }
        sel.writeCharCode(huruf);
      }
      continue;
    }

    if (huruf == _barisBaru || huruf == _kembaliKereta) {
      if (huruf == _kembaliKereta && berikutnya == _barisBaru) i++;
      akhiriBaris();
      nomorBaris++;
      continue;
    }

    barisBerisi = true;
    if (huruf == pemisah) {
      akhiriSel();
    } else if (huruf == _kutip && sel.isEmpty && !selBerkutip) {
      dalamKutip = true;
      selBerkutip = true;
      barisKutip = nomorBaris;
    } else {
      sel.writeCharCode(huruf);
    }
  }

  if (dalamKutip) throw TandaKutipTerbuka(barisKutip);
  if (barisBerisi) akhiriBaris();
  return hasil;
}

/// Menentukan pemisah dari baris judul [teks] yang dimulai di [awal].
///
/// Excel dengan pengaturan wilayah Indonesia menyimpan CSV dengan titik koma,
/// karena koma dipakai sebagai tanda desimal.
int _kenaliPemisah(String teks, int awal) {
  var dalamKutip = false;
  var adaKoma = false;
  var adaTitikKoma = false;
  for (var i = awal; i < teks.length; i++) {
    final huruf = teks.codeUnitAt(i);
    if (huruf == _kutip) {
      // Dua tanda kutip berturut-turut membalik keadaan dua kali, jadi
      // hasilnya tetap benar tanpa perlu diperiksa khusus.
      dalamKutip = !dalamKutip;
    } else if (!dalamKutip) {
      if (huruf == _barisBaru || huruf == _kembaliKereta) break;
      if (huruf == _koma) adaKoma = true;
      if (huruf == _titikKoma) adaTitikKoma = true;
    }
  }
  return adaTitikKoma && !adaKoma ? _titikKoma : _koma;
}
