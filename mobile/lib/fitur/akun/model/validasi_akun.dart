// Aturan isian formulir akun, sesuai PRD 7.1.
//
// Setiap fungsi periksa... mengembalikan pesan kesalahan, atau null jika benar.

/// Kolom yang ada pada formulir akun, berurutan dari atas ke bawah.
enum KolomAkun {
  /// Nama lengkap.
  nama,

  /// Alamat email.
  email,

  /// Kode 6 digit.
  kode,

  /// Kata sandi lama di halaman Ubah Kata Sandi.
  sandiLama,

  /// Kata sandi atau kata sandi baru.
  sandi,

  /// Pengulangan kata sandi.
  konfirmasi,
}

/// Panjang minimal kata sandi menurut PRD.
const panjangSandiMinimal = 8;

/// Panjang nama lengkap paling banyak, dalam karakter (usulan laporan 015).
const panjangNamaMaksimal = 100;

/// Banyaknya angka pada kode atur ulang.
const panjangKode = 6;

// Hanya memeriksa bentuk umum: nama@domain.akhiran. Benar tidaknya alamat
// dibuktikan oleh backend dengan mengirim email.
final _polaEmail = RegExp(
  r'^[^\s@.]+(\.[^\s@.]+)*@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$',
);
final _polaKode = RegExp('^[0-9]{$panjangKode}\$');

/// Menyamakan penulisan email agar "Nama@Contoh.com " dianggap sama.
String rapikanEmail(String email) => email.trim().toLowerCase();

/// Memeriksa nama lengkap di halaman Daftar dan Edit Profil.
///
/// Spasi di ujung dibuang dulu, karena tidak ikut disimpan. Panjangnya dihitung
/// per karakter Unicode (`runes`), sama seperti nama analisis, sehingga "😀"
/// dihitung satu walaupun `length` menghitungnya dua.
String? periksaNama(String nama) {
  final bersih = nama.trim();
  if (bersih.isEmpty) return 'Nama lengkap wajib diisi.';
  if (bersih.runes.length > panjangNamaMaksimal) {
    return 'Nama lengkap paling banyak $panjangNamaMaksimal karakter.';
  }
  return null;
}

/// Memeriksa format email.
String? periksaEmail(String email) => _polaEmail.hasMatch(email.trim())
    ? null
    : 'Masukkan email yang benar, misalnya nama@contoh.com.';

/// Memeriksa kata sandi di halaman Masuk.
///
/// Panjangnya tidak diperiksa, karena yang menentukan benar atau salah adalah
/// backend.
String? periksaSandiMasuk(String sandi) =>
    sandi.isEmpty ? 'Kata sandi wajib diisi.' : null;

/// Memeriksa kata sandi yang baru dibuat.
String? periksaSandiBaru(String sandi) => sandi.length < panjangSandiMinimal
    ? 'Kata sandi minimal $panjangSandiMinimal karakter.'
    : null;

/// Memeriksa kata sandi lama di halaman Ubah Kata Sandi.
///
/// Seperti saat masuk, hanya wajib terisi. Benar tidaknya diperiksa backend.
String? periksaSandiLama(String sandi) =>
    sandi.isEmpty ? 'Kata sandi lama wajib diisi.' : null;

/// Memeriksa kata sandi [baru] yang akan menggantikan kata sandi [lama].
///
/// Kata sandi yang sama ditolak, karena mengganti dengan isi yang sama tidak
/// mengubah apa pun dan biasanya berarti salah ketik kolom.
String? periksaSandiPengganti(String lama, String baru) =>
    periksaSandiBaru(baru) ??
    (baru == lama
        ? 'Kata sandi baru harus berbeda dari kata sandi lama.'
        : null);

/// Memeriksa pengulangan kata sandi.
String? periksaKonfirmasi(String sandi, String konfirmasi) {
  if (konfirmasi.isEmpty) return 'Ulangi kata sandi Anda.';
  return sandi == konfirmasi ? null : 'Konfirmasi kata sandi tidak sama.';
}

/// Memeriksa bentuk kode atur ulang.
String? periksaKode(String kode) =>
    _polaKode.hasMatch(kode) ? null : 'Kode terdiri dari $panjangKode angka.';
