# Membuat salah_lebih_5mb.csv, contoh file yang ditolak karena lebih dari 5 MB.
#
# File itu tidak disimpan di Git karena akan memperbesar repository selamanya.
# Jalankan skrip ini setiap kali butuh filenya:
#
#     python3 docs/contoh_csv/buat_berkas_besar.py
#
# Isinya 4.800 baris dengan ulasan panjang, jadi jumlah barisnya masih di
# bawah 5.000. Dengan begitu yang ditolak memang ukurannya, bukan jumlah
# barisnya.

import os

# Letak file hasil: satu folder dengan skrip ini.
TUJUAN = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'salah_lebih_5mb.csv')

JUMLAH_BARIS = 4800

# Satu kalimat keluhan yang diulang agar setiap ulasan sekitar 1.200 byte.
KALIMAT = 'Aplikasi sering keluar sendiri saat membuka halaman pembayaran. '


def buat():
    """Menulis file CSV lalu mencetak ukurannya."""
    with open(TUJUAN, 'w', encoding='utf-8', newline='\n') as berkas:
        berkas.write('ulasan,rating,tanggal\n')
        for nomor in range(1, JUMLAH_BARIS + 1):
            ulasan = f'Ulasan {nomor}. ' + KALIMAT * 18
            tanggal = f'2026-11-{(nomor % 28) + 1:02d}'
            berkas.write(f'{ulasan.strip()},{(nomor % 5) + 1},{tanggal}\n')
    ukuran = os.path.getsize(TUJUAN)
    print(f'{TUJUAN} dibuat: {ukuran:,} byte, {JUMLAH_BARIS:,} baris data.')


if __name__ == '__main__':
    buat()
