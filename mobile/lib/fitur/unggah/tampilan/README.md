# Tampilan Unggah

Folder ini berisi kedua halaman fitur unggah dan kontrak antara halaman dan presenternya.

| File | Penjelasan | Diubah jika |
|---|---|---|
| `kontrak_unggah.dart` | `TampilanUnggah` dan `TampilanStatusProses` (perintah yang bisa diberikan presenter), `KolomUnggah`, dan keadaan kotak file `KeadaanBerkas` | Presenter perlu memerintahkan hal baru |
| `halaman_unggah.dart` | Halaman Unggah Dataset, `ArgumenUnggah` untuk isian awal, dan kotak file `_KotakBerkas` | Susunan atau tulisan halaman unggah berubah |
| `halaman_status_proses.dart` | Halaman Status Proses dengan langkah-langkahnya | Susunan atau tulisan halaman status berubah |

Kedua halaman tidak ada di folder desain. Warna, huruf, dan komponennya mengikuti halaman lain.

## Unggah Dataset

```text
┌──────────────────────────────────┐
│ ←  Unggah Dataset                │
├──────────────────────────────────┤
│ Nama analisis                    │
│ [ Ulasan Gojek Juni           ]  │
│ Nama aplikasi                    │
│ [ Gojek                       ]  │
│                                  │
│ File CSV                         │
│ ┌──────────────────────────────┐ │
│ │ 📄 ulasan_gojek.csv    Ganti │ │
│ │    2 KB • 32 baris           │ │
│ │    Kolom: ulasan, rating,    │ │
│ │    tanggal                   │ │
│ └──────────────────────────────┘ │
│ Kolom lain, termasuk nama        │
│ penulis, diabaikan dan tidak     │
│ disimpan.                        │
│                                  │
│ [        Mulai Analisis        ] │
└──────────────────────────────────┘
```

Sebelum file dipilih, kotak file menuliskan aturan formatnya: kolom wajib `ulasan`, kolom pilihan `rating` (1–5) dan `tanggal` (YYYY-MM-DD), serta batas UTF-8, 5 MB, dan 5.000 baris. Pengguna bisa tahu bentuk file yang benar sebelum memilih.

Kotak file punya empat keadaan, sesuai `KeadaanBerkas` dari presenter:

| Keadaan | Yang terlihat |
|---|---|
| Belum ada file | Ikon unggah, "Pilih file CSV", dan aturan format |
| `BerkasDiperiksa` | Nama file dan "Memeriksa file..." |
| `BerkasSiap` | Nama file, ukuran, jumlah baris, dan kolom yang dikenali |
| `BerkasSalah` | Bingkai merah, nama file, alasan, dan petunjuk |

`KeadaanBerkas` adalah kelas `sealed`, sama seperti `HasilPemeriksaan` di model. Halaman memakai `switch` untuk memilih isi kotak, dan Dart memastikan tidak ada keadaan yang terlupa.

Halaman ini memakai `ListView`, sehingga tetap bisa digulir saat keyboard terbuka atau tulisan diperbesar 2 kali. Tombol Mulai Analisis berada di dalam daftar, bukan menempel di bawah, agar tidak menutupi kolom isian di layar kecil.

### Isian awal

`HalamanUnggah` menerima `isianAwal` berupa `ArgumenUnggah`. Isian ini dipakai oleh tombol **Unggah Ulang** di Status Proses: analisis yang gagal dibuka lagi di Unggah Dataset dengan nama dan nama aplikasi yang sama, sehingga pengguna cukup memilih file yang sudah diperbaiki.

```dart
Navigator.pushReplacementNamed(
  context,
  Rute.unggah,
  arguments: ArgumenUnggah(nama: 'Ulasan Gojek', namaAplikasi: 'Gojek'),
);
```

### Pindah ke Status Proses

Setelah file diterima, halaman memakai `pushReplacementNamed`, bukan `pushNamed`. Bedanya:

```text
pushNamed:            Beranda → Unggah → Status    (tombol kembali → Unggah)
pushReplacementNamed: Beranda → Status             (tombol kembali → Beranda)
```

Kembali ke Unggah Dataset setelah file terkirim tidak berguna, dan bisa membuat pengguna mengirim file yang sama dua kali.

## Status Proses

```text
┌──────────────────────────────────┐
│ ←  Status Proses                 │
├──────────────────────────────────┤
│ ┌──────────────────────────────┐ │
│ │ Ulasan Gojek Juni            │ │
│ │ Gojek • 13 Des 2026          │ │
│ │ [Diproses]                   │ │
│ └──────────────────────────────┘ │
│                                  │
│ ✓ File diterima                  │
│ │ 30 ulasan diterima. 1 baris    │
│ │ kosong dan 1 ulasan duplikat   │
│ │ dilewati.                      │
│ ◌ Menganalisis sentimen dan topik│
│ │                                │
│ ○ Selesai                        │
│                                  │
│ Anda boleh menutup halaman ini.  │
│ Analisis tetap berjalan.         │
└──────────────────────────────────┘
```

Langkah kedua berubah menurut status:

| Status | Langkah kedua | Bagian bawah |
|---|---|---|
| Menunggu | "Menunggu giliran" dengan putaran | Keterangan bahwa halaman boleh ditutup |
| Diproses | "Menganalisis sentimen dan topik" dengan putaran | Keterangan bahwa halaman boleh ditutup |
| Selesai | Centang | Tombol **Lihat Hasil** |
| Gagal | "Analisis gagal" dan alasannya, berwarna merah | Tombol **Unggah Ulang** |

Saat status menjadi Selesai, halaman **tidak** pindah sendiri ke hasil. Pengguna mungkin sedang membaca keterangan file, dan halaman yang tiba-tiba berganti terasa mengejutkan. Tombol Lihat Hasil membiarkan pengguna memilih kapan pindah.

Analisis yang sudah dihapus menampilkan "Analisis tidak ditemukan" dengan tombol Kembali, memakai `PesanKeadaan` yang sama dengan halaman lain.

### Aplikasi di latar belakang

Halaman ini mendengarkan perubahan keadaan aplikasi dengan `AppLifecycleListener`:

```dart
_pendengar = AppLifecycleListener(
  onHide: _presenter.jeda,    // aplikasi ditinggal, misalnya tombol Home
  onShow: _presenter.lanjut,  // aplikasi dibuka lagi
);
```

Pendengar ini wajib dilepas di `dispose()`. Jika lupa, pendengar tetap hidup walaupun halamannya sudah ditutup, dan terus memanggil presenter yang sudah tidak dipakai.

## Kontrak

Presenter tidak mengenal widget. Ia hanya memanggil perintah di `TampilanUnggah` dan `TampilanStatusProses`, misalnya:

```dart
abstract interface class TampilanStatusProses {
  void tampilkanStatus(Analisis analisis, {required bool gangguan});
  void tampilkanTidakDitemukan();
}
```

Halaman `implements` kontrak itu. Pengujian presenter memakai kelas lain yang juga `implements` kontrak yang sama, tetapi hanya mencatat perintah yang diterimanya.
