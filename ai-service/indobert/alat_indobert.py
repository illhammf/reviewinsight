# Alat bersama untuk eksperimen IndoBERT yang TIDAK membutuhkan torch.
#
# Berkas ini dipakai di dua tempat:
# - di Google Colab, oleh latih_indobert_colab.py (pelatihan dengan GPU);
# - di laptop, oleh buat_paket_colab.py, evaluasi_indobert.py,
#   simpan_prediksi_baseline.py, dan ukur_kecepatan_cpu.py.
# Karena tidak membutuhkan torch, semua fungsi di sini bisa diuji di laptop
# (lihat ai-service/test/test_alat_indobert.py).
#
# Isinya: daftar model dan hyperparameter (rencana laporan 021 dengan
# perubahan di laporan 022), aturan panjang token maksimum, urutan batch yang
# bisa diulang, jadwal laju belajar, format berkas prediksi, pemeriksaan
# manifest SHA-256, dan ambang kecepatan CPU. Sejak laporan 023 juga: subset
# acak berstratifikasi untuk uji asap, peta label konfigurasi model,
# pemeriksaan folder bobot hasil unduhan, sidik teks untuk langkah 0, dan
# kecepatan dalam baris per detik.

import csv
import hashlib
import json
import math
import os
import random
import statistics
from pathlib import Path

from metrik import LABEL
from prapemrosesan import sha256_berkas

# Model yang dibandingkan. Revisi dikunci ke commit yang diperiksa di laporan
# 021, karena bobotnya berformat pickle dan isi repositori bisa berubah.
# byte_bobot (ukuran pytorch_model.bin) dipakai untuk mengurutkan model dari
# yang terkecil saat skor seri, karena jumlah parameter IndoLEM tidak
# dinyatakan di kartu modelnya. sha256_bobot adalah SHA-256 pytorch_model.bin
# pada revisi itu (lfs.oid dari API pohon berkas Hugging Face, dibaca 23
# Desember 2026, laporan 023); skrip Colab menolak bobot yang berbeda.
MODEL = {
    "indobert-base-p1": {
        "repo": "indobenchmark/indobert-base-p1",
        "revisi": "c2cd0b51ddce6580eb35263b39b0a1e5fb0a39e2",
        "byte_bobot": 497_810_400,
        "sha256_bobot": "725fead20c01d47e0192426ac1474eff19e993b52b971c05bca5e96054be41f8",
    },
    "indobert-lite-base-p1": {
        "repo": "indobenchmark/indobert-lite-base-p1",
        "revisi": "5b3f705b18a164b7917e4a94e8ed2cdbdbb8b639",
        "byte_bobot": 46_739_879,
        "sha256_bobot": "5e934d3f0a095dff24acf3349458c72ae1297ca71f92f70e70e3430d005018ac",
    },
    "indolem-base-uncased": {
        "repo": "indolem/indobert-base-uncased",
        "revisi": "7ccb3cd0f5b08ffbaa465aade22328e8600e23eb",
        "byte_bobot": 444_780_374,
        "sha256_bobot": "f8b5cef307af1f6953a241c7d993104418321ca56f7155681b0656f7a2bc62c3",
    },
}
# Berkas bobot yang dipakai. Ketiga revisi tidak punya model.safetensors.
BERKAS_BOBOT = "pytorch_model.bin"
# Berkas yang diunduh dari revisi terkunci: konfigurasi, tokenizer, dan bobot
# PyTorch. Bobot TensorFlow (tf_model.h5) dan Flax (flax_model.msgpack) tidak diunduh.
POLA_UNDUHAN = ["config.json", "vocab.txt", "special_tokens_map.json", "tokenizer_config.json", "added_tokens.json", BERKAS_BOBOT]
# Peta label kepala klasifikasi. Urutannya sama dengan metrik.LABEL.
PETA_ID_LABEL = dict(enumerate(LABEL))
PETA_LABEL_ID = {lb: i for i, lb in enumerate(LABEL)}
# indobert-base-p1 dijalankan lebih dulu untuk mengukur waktu per run (laporan 022).
URUTAN_MODEL = ["indobert-base-p1", "indobert-lite-base-p1", "indolem-base-uncased"]

# Hyperparameter awal (laporan 021 bagian B.2).
LAJU_BELAJAR = [2e-5, 3e-5, 5e-5]
UKURAN_BATCH = 32
EPOCH_MAKS = 4
PORSI_PEMANASAN = 0.1
PELURUHAN_BOBOT = 0.01
BATAS_NORMA_GRADIEN = 1.0
BENIH = 17
# Konfigurasi terpilih diulang dengan tiga benih di fase 2.
BENIH_FASE2 = [17, 18, 19]

# Panjang token maksimum: kandidat terkecil yang memuat penuh >= 95% teks latih.
KANDIDAT_PANJANG = [64, 96, 128, 160, 192, 256]
CAKUPAN_PANJANG = 0.95

# Skor validasi yang selisihnya kurang dari ini dianggap seri (sama dengan baseline).
BATAS_SERI = 0.001
# Selisih macro-F1 validasi minimal agar IndoBERT dipakai di backend.
# Angka 0,02 adalah PILIHAN PENGGUNA (laporan 022), bukan standar.
SELISIH_MINIMAL = 0.02
# Ambang CPU di laptop pengguna (laporan 022). PRD bagian 10 tidak memberi target waktu.
AMBANG_CPU = {"baris": 5000, "detik": 600, "ram_mb": 3072}

KOLOM_PREDIKSI = ["nomor"] + [f"p_{lb}" for lb in LABEL]
# Toleransi jumlah peluang satu baris terhadap 1, karena pembulatan float.
TOLERANSI_PELUANG = 1e-3


def id_run(model: str, laju: float, batch: int, benih: int) -> str:
    """Nama folder satu run, memuat semua pengaturan yang membedakannya dari run lain."""
    return f"{model}_lr{laju:.0e}_b{batch}_s{benih}"


def persentil(nilai: list, p: float):
    """Persentil cara peringkat terdekat: nilai terkecil yang sedikitnya p% data tidak melebihinya."""
    urut = sorted(nilai)
    k = max(0, math.ceil(p / 100 * len(urut)) - 1)
    return urut[k]


def pilih_panjang_maksimum(panjang: list, kandidat: list = KANDIDAT_PANJANG, cakupan: float = CAKUPAN_PANJANG) -> dict:
    """Memilih panjang token maksimum dari sebaran panjang token data latih.

    Dipilih kandidat terkecil yang memuat penuh sedikitnya [cakupan] teks.
    Jika tidak ada yang cukup, dipakai kandidat terbesar dan "cukup" bernilai
    False, supaya hal itu tercatat. Persentase teks yang terpotong selalu dicatat.
    """
    if not panjang:
        raise ValueError("Daftar panjang token kosong.")
    n = len(panjang)
    dipilih, cukup = max(kandidat), False
    for k in sorted(kandidat):
        if sum(1 for p in panjang if p <= k) / n >= cakupan:
            dipilih, cukup = k, True
            break
    return {
        "panjang_maks": dipilih,
        "cukup": cukup,
        "cakupan_minimal": cakupan,
        "kandidat": list(kandidat),
        "persen_terpotong": 100 * sum(1 for p in panjang if p > dipilih) / n,
        "persentil": {f"p{q}": persentil(panjang, q) for q in (50, 90, 95, 99)},
        "maks": max(panjang),
        "jumlah": n,
    }


def persen_token_unk(daftar_ids: list, id_khusus: set, id_unk: int) -> float:
    """Persen token [UNK] di antara token biasa (token khusus seperti [CLS] dan [SEP] tidak dihitung).

    Angka yang tinggi berarti banyak kata tidak dikenal tokenizer, misalnya
    karena huruf besar pada tokenizer huruf kecil.
    """
    bukan_unk = id_khusus - {id_unk}
    total = sum(1 for ids in daftar_ids for t in ids if t not in bukan_unk)
    unk = sum(1 for ids in daftar_ids for t in ids if t == id_unk)
    return 100 * unk / total if total else 0.0


def subset_berstrata(label: list, jumlah: int, benih: int) -> list:
    """Nomor baris (terurut) untuk subset acak berstratifikasi, dipakai uji asap.

    Jatah tiap kelas sebanding dengan sebarannya: bagian bulat kuota lebih
    dulu, lalu sisa baris diberikan ke pecahan terbesar. Setiap kelas yang ada
    mendapat sedikitnya satu baris, supaya macro-F1 uji asap tidak dihitung
    dari satu kelas saja. Baris dalam kelas dipilih acak dengan [benih],
    jadi hasilnya selalu sama. Berkas latih dan validasi tersusun berkelompok
    menurut label, sehingga baris awal berkas hanya berisi satu kelas.
    """
    n = len(label)
    if jumlah >= n:
        return list(range(n))
    kelompok = {}
    for i, lb in enumerate(label):
        kelompok.setdefault(lb, []).append(i)
    kelas = sorted(kelompok)
    if jumlah < len(kelas):
        raise ValueError(f"Subset {jumlah} baris terlalu kecil untuk {len(kelas)} kelas.")
    kuota = {k: jumlah * len(kelompok[k]) / n for k in kelas}
    jatah = {k: max(1, math.floor(kuota[k])) for k in kelas}
    # Kelebihan hanya terjadi jika kelas yang sangat kecil dinaikkan ke satu baris.
    while sum(jatah.values()) > jumlah:
        k = max((k for k in kelas if jatah[k] > 1), key=lambda k: (jatah[k] - kuota[k], k))
        jatah[k] -= 1
    urut_sisa = sorted(kelas, key=lambda k: (jatah[k] - kuota[k], k))
    while sum(jatah.values()) < jumlah:
        for k in urut_sisa:
            if sum(jatah.values()) < jumlah and jatah[k] < len(kelompok[k]):
                jatah[k] += 1
    acak = random.Random(benih)
    return sorted(i for k in kelas for i in acak.sample(kelompok[k], jatah[k]))


def subset_acak(n: int, jumlah: int, benih: int) -> list:
    """Nomor baris (terurut) untuk subset acak berbenih tetap, untuk teks tanpa label di uji asap fase 2."""
    if jumlah >= n:
        return list(range(n))
    return sorted(random.Random(benih).sample(range(n), jumlah))


def atur_label_konfigurasi(konfigurasi):
    """Memberi konfigurasi model tiga label bernama (negatif, netral, positif), lalu mengembalikannya.

    config.json indobert-base-p1 membawa lima label bawaan (LABEL_0 sampai
    LABEL_4) dan "_num_labels": 5. id2label dan label2id diganti lebih dulu,
    baru num_labels diatur, karena di transformers 5 pengatur num_labels
    mengganti id2label dengan LABEL_i jika jumlahnya berbeda. _num_labels
    disamakan supaya config.json yang disimpan tidak memuat angka 5 lagi.
    """
    konfigurasi.id2label = dict(PETA_ID_LABEL)
    konfigurasi.label2id = dict(PETA_LABEL_ID)
    konfigurasi.num_labels = len(LABEL)
    if hasattr(konfigurasi, "_num_labels"):
        konfigurasi._num_labels = len(LABEL)
    return konfigurasi


def periksa_label_konfigurasi(isi: dict) -> list:
    """Masalah label pada isi config.json (atau config.to_dict()). Kosong berarti sesuai PETA_ID_LABEL.

    Kunci id2label boleh berupa teks, karena JSON selalu menyimpan kunci sebagai teks.
    """
    masalah = []
    try:
        id2label = {int(k): v for k, v in (isi.get("id2label") or {}).items()}
    except ValueError:
        id2label = None
    if id2label != PETA_ID_LABEL:
        masalah.append(f"id2label {isi.get('id2label')}, seharusnya {PETA_ID_LABEL}")
    if isi.get("label2id") != PETA_LABEL_ID:
        masalah.append(f"label2id {isi.get('label2id')}, seharusnya {PETA_LABEL_ID}")
    for kunci in ("num_labels", "_num_labels"):
        if kunci in isi and isi[kunci] != len(LABEL):
            masalah.append(f"{kunci} {isi[kunci]}, seharusnya {len(LABEL)}")
    return masalah


def periksa_folder_bobot(folder, spek: dict, sha256: str | None = None) -> list:
    """Masalah pada folder unduhan model. Kosong berarti bobotnya adalah pytorch_model.bin dari revisi terkunci.

    Diperiksa: pytorch_model.bin ada dengan ukuran [spek]["byte_bobot"], SHA-256
    sama dengan [spek]["sha256_bobot"] (jika [sha256] diberikan), dan tidak
    ada berkas safetensors, karena transformers memilih safetensors lebih
    dulu jika ada di folder yang sama.
    """
    folder = Path(folder)
    masalah = []
    bobot = folder / BERKAS_BOBOT
    if not bobot.is_file():
        masalah.append(f"{BERKAS_BOBOT} tidak ada di {folder}")
    elif bobot.stat().st_size != spek["byte_bobot"]:
        masalah.append(f"{BERKAS_BOBOT} berukuran {bobot.stat().st_size} byte, seharusnya {spek['byte_bobot']}")
    if sha256 is not None and sha256 != spek["sha256_bobot"]:
        masalah.append(f"SHA-256 {BERKAS_BOBOT} {sha256}, seharusnya {spek['sha256_bobot']}")
    lain = sorted(p.name for p in folder.glob("*.safetensors*"))
    if lain:
        masalah.append(f"ada berkas {lain} di folder model; yang boleh dipakai hanya {BERKAS_BOBOT}")
    return masalah


def sidik_teks(teks: list) -> str:
    """SHA-256 daftar teks, dengan urutannya. Dipakai untuk mencatat teks mana yang dihitung tanpa menyimpan teksnya."""
    return hashlib.sha256(json.dumps(teks, ensure_ascii=False).encode("utf-8")).hexdigest()


def langkah0_masih_berlaku(info: dict | None, teks_latih: list) -> bool:
    """Apakah hasil langkah 0 yang tersimpan dihitung dari [teks_latih] yang sama persis.

    Jika tidak (misalnya berkas dari uji asap atau dari versi lama tanpa
    sidik), langkah 0 harus dihitung ulang.
    """
    return bool(info) and info.get("jumlah") == len(teks_latih) and info.get("sidik_teks_latih") == sidik_teks(teks_latih)


def baris_per_detik(jumlah: int, detik: float):
    """Kecepatan dalam baris per detik. None jika waktunya nol, supaya tidak terjadi pembagian dengan nol."""
    return jumlah / detik if detik > 0 else None


def urutan_acak(n: int, benih: int, epoch: int) -> list:
    """Urutan data latih untuk satu epoch: acak, tetapi selalu sama untuk benih dan epoch yang sama."""
    urutan = list(range(n))
    random.Random(benih * 1000 + epoch).shuffle(urutan)
    return urutan


def potong_batch(urutan: list, ukuran: int) -> list:
    """Memotong daftar nomor data menjadi batch berukuran [ukuran]; batch terakhir boleh lebih kecil."""
    return [urutan[i : i + ukuran] for i in range(0, len(urutan), ukuran)]


def urutan_menurut_panjang(panjang: list) -> list:
    """Nomor data dari yang terpanjang. Saat prediksi, teks sepanjang mirip satu batch, jadi padding sedikit."""
    return sorted(range(len(panjang)), key=lambda i: (-panjang[i], i))


def isi_padding(daftar_ids: list, id_pad: int) -> tuple:
    """Menyamakan panjang satu batch dengan token padding, beserta attention mask (1 = token asli)."""
    pjg = max(len(ids) for ids in daftar_ids)
    ids = [x + [id_pad] * (pjg - len(x)) for x in daftar_ids]
    mask = [[1] * len(x) + [0] * (pjg - len(x)) for x in daftar_ids]
    return ids, mask


def hitung_langkah(jumlah_data: int, batch: int, epoch: int, porsi_pemanasan: float = PORSI_PEMANASAN) -> tuple:
    """Jumlah langkah optimasi seluruh pelatihan dan jumlah langkah pemanasan."""
    total = math.ceil(jumlah_data / batch) * epoch
    return total, math.ceil(porsi_pemanasan * total)


def faktor_laju(langkah: int, total: int, pemanasan: int) -> float:
    """Pengali laju belajar: naik linear dari 0 selama pemanasan, lalu turun linear ke 0 di akhir.

    Rumusnya sama dengan jadwal linear yang umum dipakai untuk fine-tuning
    BERT. Ditulis sendiri supaya tidak bergantung pada versi pustaka.
    """
    if langkah < pemanasan:
        return langkah / max(1, pemanasan)
    return max(0.0, (total - langkah) / max(1, total - pemanasan))


def tulis_prediksi(jalur, peluang: list):
    """Menulis peluang per kelas, satu baris per data, berurutan seperti CSV sumber.

    Hanya nomor baris (mulai 1) dan peluang yang ditulis, tanpa teks dan label,
    supaya berkas hasil dari Colab tidak memuat isi dataset.
    """
    jalur = Path(jalur)
    jalur.parent.mkdir(parents=True, exist_ok=True)
    sementara = jalur.with_name(jalur.name + ".sementara")
    with open(sementara, "w", encoding="utf-8", newline="") as f:
        penulis = csv.writer(f, lineterminator="\n")
        penulis.writerow(KOLOM_PREDIKSI)
        for i, baris in enumerate(peluang, start=1):
            if len(baris) != len(LABEL):
                raise ValueError(f"Baris {i}: ada {len(baris)} peluang, seharusnya {len(LABEL)}.")
            # repr menyimpan float lengkap, supaya tebakan dari berkas sama dengan tebakan saat prediksi.
            penulis.writerow([i] + [repr(float(p)) for p in baris])
    os.replace(sementara, jalur)


def baca_prediksi(jalur) -> list:
    """Membaca berkas prediksi dan memeriksa bentuknya: kepala kolom, nomor 1..n, peluang 0..1 berjumlah 1."""
    with open(jalur, encoding="utf-8", newline="") as f:
        pembaca = csv.reader(f)
        kepala = next(pembaca, None)
        if kepala != KOLOM_PREDIKSI:
            raise ValueError(f"{jalur}: kepala kolom {kepala}, seharusnya {KOLOM_PREDIKSI}.")
        hasil = []
        for i, baris in enumerate(pembaca, start=1):
            if int(baris[0]) != i:
                raise ValueError(f"{jalur}: nomor baris ke-{i} adalah {baris[0]}, seharusnya {i}.")
            p = [float(x) for x in baris[1:]]
            if len(p) != len(LABEL) or any(x < 0 or x > 1 for x in p) or abs(sum(p) - 1) > TOLERANSI_PELUANG:
                raise ValueError(f"{jalur}: peluang baris {i} tidak sah.")
            hasil.append(p)
    return hasil


def tebakan(peluang: list) -> list:
    """Label dengan peluang terbesar. Jika sama besar, dipilih yang lebih dulu di LABEL."""
    return [LABEL[max(range(len(LABEL)), key=lambda k: (baris[k], -k))] for baris in peluang]


def tebakan_paksa(peluang: list) -> list:
    """Tebakan dua kelas untuk set lintas domain: positif jika peluang positif lebih besar dari negatif.

    Aturannya sama dengan "paksa_dua_kelas" di metrik.metrik_lintas_domain.
    """
    i_neg, i_pos = LABEL.index("negatif"), LABEL.index("positif")
    return ["positif" if baris[i_pos] > baris[i_neg] else "negatif" for baris in peluang]


def baca_kolom(jalur, kolom: list) -> dict:
    """Membaca kolom tertentu dari CSV ber-kepala. Kolom yang tidak ada membuat proses berhenti."""
    with open(jalur, encoding="utf-8", newline="") as f:
        pembaca = csv.DictReader(f)
        kurang = [k for k in kolom if k not in (pembaca.fieldnames or [])]
        if kurang:
            raise ValueError(f"{jalur}: kolom {kurang} tidak ada.")
        hasil = {k: [] for k in kolom}
        for baris in pembaca:
            for k in kolom:
                hasil[k].append(baris[k])
    return hasil


def tulis_json(jalur, isi):
    """Menulis JSON lewat berkas sementara lalu mengganti namanya, supaya tidak tertinggal setengah jadi."""
    jalur = Path(jalur)
    jalur.parent.mkdir(parents=True, exist_ok=True)
    sementara = jalur.with_name(jalur.name + ".sementara")
    sementara.write_text(json.dumps(isi, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    os.replace(sementara, jalur)


def baca_json(jalur):
    """Membaca berkas JSON."""
    return json.loads(Path(jalur).read_text(encoding="utf-8"))


def buat_manifest(folder, daftar_relatif: list) -> dict:
    """SHA-256 setiap berkas, dengan kunci jalur relatif terhadap [folder]."""
    folder = Path(folder)
    return {rel: sha256_berkas(folder / rel) for rel in daftar_relatif}


def periksa_manifest(folder, manifest: dict) -> list:
    """Daftar masalah: berkas yang hilang atau isinya berbeda dari manifest. Kosong berarti semua cocok."""
    folder = Path(folder)
    masalah = []
    for rel, sidik in manifest.items():
        jalur = folder / rel
        if not jalur.is_file():
            masalah.append(f"{rel}: tidak ditemukan")
        elif sha256_berkas(jalur) != sidik:
            masalah.append(f"{rel}: SHA-256 berbeda dengan manifest")
    return masalah


def median(nilai: list) -> float:
    """Nilai tengah, dipakai untuk merangkum pengukuran waktu yang diulang."""
    return statistics.median(nilai)


def lolos_ambang_cpu(detik_muat: float, detik_proses: float, ram_mb: float, ambang: dict = AMBANG_CPU) -> dict:
    """Apakah satu unggahan penuh (5.000 baris) bisa diproses di CPU dalam ambang waktu dan RAM.

    Waktu muat model ikut dijumlahkan supaya ambangnya ketat, walaupun
    keduanya tetap dilaporkan terpisah.
    """
    total = detik_muat + detik_proses
    return {
        "detik_muat": detik_muat,
        "detik_proses": detik_proses,
        "detik_total": total,
        "ram_mb": ram_mb,
        "ambang": dict(ambang),
        "lolos_waktu": total <= ambang["detik"],
        "lolos_ram": ram_mb <= ambang["ram_mb"],
        "lolos": total <= ambang["detik"] and ram_mb <= ambang["ram_mb"],
    }
