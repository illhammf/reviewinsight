# Metrik evaluasi model sentimen sesuai PRD bagian 9: akurasi, precision,
# recall, macro-F1, dan confusion matrix. Ada juga interval bootstrap dan
# metrik untuk set lintas domain yang hanya berlabel positif dan negatif.
#
# Semua fungsi menerima daftar label berupa teks ("negatif", "netral",
# "positif") dan mengembalikan dict biasa, supaya mudah ditulis ke JSON.

import numpy as np
from sklearn.metrics import accuracy_score, confusion_matrix, precision_recall_fscore_support

# Urutan label tetap untuk semua tabel dan matriks.
LABEL = ["negatif", "netral", "positif"]
DUA_KELAS = ["negatif", "positif"]


def metrik_klasifikasi(benar: list, tebak: list, label: list = LABEL) -> dict:
    """Akurasi, precision/recall/F1 per kelas, rata-rata makro, dan confusion matrix.

    Baris matriks adalah label sebenarnya, kolomnya label tebakan, keduanya
    berurutan seperti [label]. Kelas tanpa tebakan diberi precision 0.
    """
    p, r, f, n = precision_recall_fscore_support(benar, tebak, labels=label, average=None, zero_division=0)
    return {
        "jumlah": len(benar),
        "akurasi": float(accuracy_score(benar, tebak)),
        "per_kelas": {
            lb: {"precision": float(p[i]), "recall": float(r[i]), "f1": float(f[i]), "jumlah": int(n[i])}
            for i, lb in enumerate(label)
        },
        "macro_precision": float(np.mean(p)),
        "macro_recall": float(np.mean(r)),
        "macro_f1": float(np.mean(f)),
        "matriks": {"baris": list(label), "kolom": list(label), "isi": confusion_matrix(benar, tebak, labels=label).tolist()},
    }


def _kode(daftar: list, label: list) -> np.ndarray:
    """Mengubah label teks menjadi nomor urut di [label]; label lain menjadi -1."""
    nomor = {lb: i for i, lb in enumerate(label)}
    return np.array([nomor.get(x, -1) for x in daftar])


def _macro_f1_kode(benar: np.ndarray, tebak: np.ndarray, k: int) -> float:
    """Macro-F1 dari label bernomor. F1 kelas = 2TP / (2TP + FP + FN), atau 0 jika penyebutnya 0."""
    nilai = []
    for c in range(k):
        tp = np.sum((benar == c) & (tebak == c))
        fp = np.sum((benar != c) & (tebak == c))
        fn = np.sum((benar == c) & (tebak != c))
        penyebut = 2 * tp + fp + fn
        nilai.append(2 * tp / penyebut if penyebut else 0.0)
    return float(np.mean(nilai))


def macro_f1(benar: list, tebak: list, label: list = LABEL) -> float:
    """Macro-F1 untuk kelas di [label], sama dengan f1_score(average="macro") scikit-learn."""
    return _macro_f1_kode(_kode(benar, label), _kode(tebak, label), len(label))


def _sampel_bootstrap(n: int, ulangan: int, benih: int) -> np.ndarray:
    """Nomor baris acak dengan pengembalian, [ulangan] kali, masing-masing sepanjang [n]."""
    return np.random.default_rng(benih).integers(0, n, size=(ulangan, n))


def bootstrap_macro_f1(benar: list, tebak: list, label: list = LABEL, ulangan: int = 1000, benih: int = 17) -> tuple:
    """Interval 95% macro-F1 dengan bootstrap persentil.

    Data diambil ulang secara acak dengan pengembalian, macro-F1 dihitung
    ulang, lalu diambil persentil 2,5 dan 97,5. Interval ini menunjukkan
    seberapa besar angka bisa bergeser hanya karena pilihan sampel uji.
    """
    b, t = _kode(benar, label), _kode(tebak, label)
    skor = [_macro_f1_kode(b[i], t[i], len(label)) for i in _sampel_bootstrap(len(b), ulangan, benih)]
    return float(np.percentile(skor, 2.5)), float(np.percentile(skor, 97.5))


def bootstrap_selisih(benar: list, tebak_a: list, tebak_b: list, label: list = LABEL, ulangan: int = 1000, benih: int = 17) -> dict:
    """Selisih macro-F1 (B dikurangi A) dan interval 95%-nya dengan bootstrap berpasangan.

    Berpasangan artinya kedua model dinilai pada sampel ulang yang sama,
    sehingga yang diukur benar-benar selisih antarmodel.
    """
    b, ta, tb = _kode(benar, label), _kode(tebak_a, label), _kode(tebak_b, label)
    k = len(label)
    selisih = [
        _macro_f1_kode(b[i], tb[i], k) - _macro_f1_kode(b[i], ta[i], k) for i in _sampel_bootstrap(len(b), ulangan, benih)
    ]
    return {
        "selisih": _macro_f1_kode(b, tb, k) - _macro_f1_kode(b, ta, k),
        "bawah": float(np.percentile(selisih, 2.5)),
        "atas": float(np.percentile(selisih, 97.5)),
        "ulangan": ulangan,
        "benih": benih,
    }


def metrik_lintas_domain(benar: list, tebak: list, peluang, kelas_model: list) -> dict:
    """Metrik untuk set berlabel positif/negatif yang dinilai model tiga kelas.

    - ketat: tebakan "netral" dihitung salah. Precision dan recall hanya untuk
      negatif dan positif. Matriksnya 2 x 3 (baris negatif/positif, kolom
      negatif/netral/positif).
    - netral: berapa persen tebakan "netral", keseluruhan dan per label sebenarnya.
    - paksa_dua_kelas: untuk setiap teks dipilih yang lebih besar antara
      peluang negatif dan positif; peluang netral diabaikan.
    [peluang] berbentuk (jumlah teks, jumlah kelas) dengan urutan kolom [kelas_model].
    """
    p, r, f, n = precision_recall_fscore_support(benar, tebak, labels=DUA_KELAS, average=None, zero_division=0)
    matriks = [[sum(1 for b, t in zip(benar, tebak) if b == baris and t == kolom) for kolom in LABEL] for baris in DUA_KELAS]
    ketat = {
        "jumlah": len(benar),
        "akurasi": float(np.mean([b == t for b, t in zip(benar, tebak)])),
        "per_kelas": {
            lb: {"precision": float(p[i]), "recall": float(r[i]), "f1": float(f[i]), "jumlah": int(n[i])}
            for i, lb in enumerate(DUA_KELAS)
        },
        "macro_f1": float(np.mean(f)),
        "matriks": {"baris": DUA_KELAS, "kolom": LABEL, "isi": matriks},
    }

    per_label = {}
    for lb in DUA_KELAS:
        tebakan_label = [t for b, t in zip(benar, tebak) if b == lb]
        per_label[lb] = 100 * sum(t == "netral" for t in tebakan_label) / len(tebakan_label) if tebakan_label else 0.0
    jumlah_netral = sum(t == "netral" for t in tebak)
    netral = {"jumlah": jumlah_netral, "persen_semua": 100 * jumlah_netral / len(tebak) if tebak else 0.0, "persen_per_label": per_label}

    peluang = np.asarray(peluang)
    i_neg, i_pos = kelas_model.index("negatif"), kelas_model.index("positif")
    paksa = ["positif" if baris[i_pos] > baris[i_neg] else "negatif" for baris in peluang]
    return {"ketat": ketat, "netral": netral, "paksa_dua_kelas": metrik_klasifikasi(benar, paksa, DUA_KELAS)}
