# Menilai hasil IndoBERT dari Colab di laptop, dengan metrik.py yang sama
# dengan baseline (laporan 021 bagian B.6 dan laporan 022).
#
# Tiga perintah, dijalankan berurutan:
#   pilih      Fase 1. Menghitung ulang macro-F1 validasi setiap epoch dari
#              berkas prediksi, mencocokkannya dengan catatan Colab, lalu
#              memilih konfigurasi. Panjang token maksimum setiap run harus
#              dihitung dari seluruh teks latih (sidik teks dicocokkan).
#              Hasilnya pilihan_fase1.json (tidak bisa ditimpa). Data uji
#              tidak disentuh.
#   putuskan   Fase 2. Skor validasi dihitung dari prediksi tiga run SEGAR
#              fase 2 (benih 17, 18, 19), bukan dari skor fase 1. Bobot
#              ketiga run harus tercatat tersimpan. Dipakai benih dengan
#              macro-F1 validasi median. IndoBERT dibandingkan dengan baseline
#              di VALIDASI memakai bootstrap berpasangan. Aturan keputusan
#              (ditulis sebelum ada hasil): selisih >= +0,02 DAN batas bawah
#              interval 95% > 0. Angka 0,02 adalah pilihan pengguna, bukan
#              standar. Hasilnya keputusan_validasi.json (tidak bisa ditimpa).
#   uji        Membuka data uji IndoBERT SEKALI (dicatat di
#              keluaran/indobert/uji_sudah_dibuka.json), setelah keputusan
#              validasi ada, baik IndoBERT lolos maupun tidak. Melaporkan
#              metrik uji dan lintas domain kedua model beserta interval
#              bootstrap. Hasil uji tidak mengubah keputusan.
#
# Syarat lain untuk backend (kecepatan CPU dan lisensi) diperiksa di luar
# berkas ini: ukur_kecepatan_cpu.py dan pemeriksaan lisensi manual.
#
# Jalankan dari folder root project, misalnya:
#   ai-service/.venv/bin/python ai-service/indobert/evaluasi_indobert.py pilih

import argparse
import json
import sys
from datetime import datetime, timezone
from pathlib import Path

FOLDER_INI = Path(__file__).resolve().parent
FOLDER_AI = FOLDER_INI.parent
ROOT = FOLDER_AI.parent
for _jalur in (FOLDER_AI, FOLDER_INI):
    if str(_jalur) not in sys.path:
        sys.path.insert(0, str(_jalur))

import alat_indobert as alat
from evaluasi_baseline import UjiSudahDibuka, catat_pembukaan
from metrik import DUA_KELAS, LABEL, bootstrap_macro_f1, bootstrap_selisih, macro_f1, metrik_klasifikasi, metrik_lintas_domain
from prapemrosesan import sha256_berkas

DATA_BAWAAN = ROOT / "data" / "olahan" / "siap"
KELUARAN_BAWAAN = FOLDER_AI / "keluaran" / "indobert"
HASIL_BAWAAN = KELUARAN_BAWAAN / "hasil"
BASELINE_BAWAAN = FOLDER_AI / "keluaran" / "prediksi_baseline"
# Selisih yang masih dianggap sama antara macro-F1 hitungan laptop dan catatan Colab.
TOLERANSI_SKOR = 1e-6
ATURAN_PILIH = (
    "macro-F1 validasi tertinggi (epoch terbaik setiap run); skor yang kurang dari 0,001 di bawah "
    "skor tertinggi dianggap seri, lalu dipilih bobot model terkecil, kemudian laju belajar terkecil"
)


def _sekarang() -> str:
    """Waktu UTC sekarang dalam format ISO."""
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def _run_selesai(folder_hasil, fase: int) -> list:
    """Pasangan (metadata, folder) untuk setiap run fase [fase] yang punya selesai.json."""
    folder = Path(folder_hasil) / f"fase{fase}"
    if not folder.exists():
        return []
    return [
        (alat.baca_json(jalur), jalur.parent)
        for jalur in sorted(folder.glob("*/metadata.json"))
        if (jalur.parent / "selesai.json").exists()
    ]


def _sha_data_lokal(folder_data: Path) -> dict:
    """SHA-256 latih dan validasi di laptop, dengan kunci seperti di manifest paket."""
    return {rel: sha256_berkas(folder_data / Path(rel).name) for rel in ("data/latih.csv", "data/validasi.csv")}


def _periksa_data(meta: dict, sha_lokal: dict):
    """Run harus dilatih dan dinilai dengan data yang sama persis dengan data di laptop."""
    for rel, sidik in sha_lokal.items():
        if meta["sha256_data"].get(rel) != sidik:
            raise ValueError(f"{meta['id_run']}: SHA-256 {rel} berbeda dengan data di laptop.")


def _periksa_langkah0(meta: dict, langkah0_lokal: dict):
    """Panjang token maksimum run harus dihitung dari seluruh teks latih di laptop (jumlah dan sidik sama)."""
    catatan = meta.get("langkah0") or {}
    if any(catatan.get(k) != v for k, v in langkah0_lokal.items()):
        raise ValueError(
            f"{meta['id_run']}: panjang token maksimum tidak dihitung dari seluruh data latih "
            f"(langkah 0 dari {catatan.get('jumlah')} baris, seharusnya {langkah0_lokal['jumlah']})."
        )


def _baca_prediksi_sepanjang(jalur: Path, jumlah: int) -> list:
    """Membaca berkas prediksi dan memastikan jumlah barisnya sama dengan data sumbernya."""
    peluang = alat.baca_prediksi(jalur)
    if len(peluang) != jumlah:
        raise ValueError(f"{jalur}: {len(peluang)} baris, seharusnya {jumlah}.")
    return peluang


def skor_epoch(folder_run: Path, meta: dict, label_validasi: list) -> list:
    """Macro-F1 validasi setiap epoch, dihitung ulang di laptop dan dicocokkan dengan catatan Colab."""
    hasil = []
    for e in meta["epoch"]:
        peluang = _baca_prediksi_sepanjang(folder_run / f"validasi_epoch_{e['epoch']}.csv", len(label_validasi))
        lokal = macro_f1(label_validasi, alat.tebakan(peluang))
        if abs(lokal - e["macro_f1_validasi"]) > TOLERANSI_SKOR:
            raise ValueError(
                f"{meta['id_run']} epoch {e['epoch']}: macro-F1 hitungan laptop {lokal:.6f} "
                f"tidak cocok dengan catatan Colab {e['macro_f1_validasi']:.6f}."
            )
        hasil.append({"epoch": e["epoch"], "macro_f1_validasi": lokal})
    return hasil


def pilih_konfigurasi(kandidat: list) -> dict:
    """Konfigurasi dengan skor validasi tertinggi; yang seri diputus dengan bobot model terkecil, lalu laju terkecil.

    Seri artinya skornya kurang dari alat.BATAS_SERI di bawah skor tertinggi,
    sama dengan aturan pemilihan baseline.
    """
    tertinggi = max(k["skor"] for k in kandidat)
    seri = [k for k in kandidat if tertinggi - k["skor"] < alat.BATAS_SERI]
    return min(seri, key=lambda k: (alat.MODEL[k["model"]]["byte_bobot"], k["laju"]))


def pilih(folder_hasil=HASIL_BAWAAN, folder_data=DATA_BAWAAN, keluaran=KELUARAN_BAWAAN, daftar_model=alat.URUTAN_MODEL) -> dict:
    """Memilih konfigurasi fase 1 dari validasi saja dan menulis pilihan_fase1.json.

    Setiap model di [daftar_model] harus punya run selesai untuk ketiga laju
    belajar. Jika ada model yang sengaja dilewati, keluarkan dari
    [daftar_model] dan tulis alasannya di laporan.
    """
    folder_data, keluaran = Path(folder_data), Path(keluaran)
    tujuan = keluaran / "pilihan_fase1.json"
    if tujuan.exists():
        raise FileExistsError(f"{tujuan} sudah ada. Pilihan fase 1 dikunci dan tidak ditimpa.")
    label_validasi = alat.baca_kolom(folder_data / "validasi.csv", ["label"])["label"]
    sha_lokal = _sha_data_lokal(folder_data)
    teks_latih = alat.baca_kolom(folder_data / "latih.csv", ["teks"])["teks"]
    langkah0_lokal = {"jumlah": len(teks_latih), "sidik_teks_latih": alat.sidik_teks(teks_latih)}
    runs = _run_selesai(folder_hasil, 1)

    kandidat, kurang = [], []
    for model in [m for m in alat.URUTAN_MODEL if m in daftar_model]:
        for laju in alat.LAJU_BELAJAR:
            cocok = [(m, f) for m, f in runs if m["model"] == model and m["laju"] == laju and m["benih"] == alat.BENIH]
            if not cocok:
                kurang.append(alat.id_run(model, laju, alat.UKURAN_BATCH, alat.BENIH))
                continue
            if len(cocok) > 1:
                raise ValueError(f"Ada {len(cocok)} run selesai untuk {model} laju {laju:.0e}: {[m['id_run'] for m, _ in cocok]}. Sisakan satu.")
            meta, folder = cocok[0]
            _periksa_data(meta, sha_lokal)
            _periksa_langkah0(meta, langkah0_lokal)
            if meta["revisi"] != alat.MODEL[model]["revisi"]:
                raise ValueError(f"{meta['id_run']}: revisi model {meta['revisi']} berbeda dengan revisi yang dikunci.")
            skor = skor_epoch(folder, meta, label_validasi)
            # Epoch terbaik: skor tertinggi; jika sama, epoch yang lebih awal.
            terbaik = max(skor, key=lambda s: (s["macro_f1_validasi"], -s["epoch"]))
            kandidat.append(
                {
                    "id_run": meta["id_run"],
                    "model": model,
                    "laju": laju,
                    "batch": meta["batch"],
                    "panjang_maks": meta["panjang_maks"],
                    "epoch_maks": meta["epoch_maks"],
                    "skor": terbaik["macro_f1_validasi"],
                    "epoch_terbaik": terbaik["epoch"],
                    "skor_per_epoch": skor,
                    "detik_total": meta.get("detik_total"),
                }
            )
    if kurang:
        raise ValueError(
            "Run fase 1 belum lengkap: " + ", ".join(kurang) + ". Jalankan di Colab, atau batasi --model "
            "jika model itu memang dilewati (tulis alasannya di laporan)."
        )

    t = pilih_konfigurasi(kandidat)
    pilihan = {
        "model": t["model"],
        "repo": alat.MODEL[t["model"]]["repo"],
        "revisi": alat.MODEL[t["model"]]["revisi"],
        "laju": t["laju"],
        "batch": t["batch"],
        "panjang_maks": t["panjang_maks"],
        "epoch_maks": t["epoch_maks"],
        "benih_fase2": list(alat.BENIH_FASE2),
        "id_run_fase1": t["id_run"],
        "skor_validasi": t["skor"],
        "epoch_terbaik": t["epoch_terbaik"],
        "model_dibandingkan": [m for m in alat.URUTAN_MODEL if m in daftar_model],
        "aturan": ATURAN_PILIH,
        "semua_run": kandidat,
        "sha256_data": sha_lokal,
        "dipilih": _sekarang(),
    }
    alat.tulis_json(tujuan, pilihan)
    return pilihan


def benih_median(daftar: list) -> dict:
    """Benih dengan skor validasi di tengah (diurutkan menurut skor, lalu benih).

    Dipakai supaya hasil yang dilaporkan dan dipakai di backend tidak
    sekadar benih yang kebetulan paling beruntung.
    """
    urut = sorted(daftar, key=lambda d: (d["skor"], d["benih"]))
    return urut[len(urut) // 2]


def lolos_aturan_validasi(selisih: dict) -> bool:
    """Aturan keputusan validasi: selisih macro-F1 minimal +0,02 DAN batas bawah interval 95% di atas nol."""
    return selisih["selisih"] >= alat.SELISIH_MINIMAL and selisih["bawah"] > 0


def _runs_fase2(folder_hasil, pilihan: dict, sha_lokal: dict) -> list:
    """Run fase 2 untuk setiap benih di pilihan, dengan pemeriksaan bahwa pengaturannya sama dengan pilihan fase 1.

    Setiap run juga harus mencatat bahwa bobotnya tersimpan (model_disimpan),
    supaya model benih mana pun bisa dipakai untuk pengukuran CPU dan backend.
    """
    runs = _run_selesai(folder_hasil, 2)
    hasil = []
    for benih in pilihan["benih_fase2"]:
        target = alat.id_run(pilihan["model"], pilihan["laju"], pilihan["batch"], benih)
        cocok = [(m, f) for m, f in runs if m["id_run"] == target]
        if not cocok:
            raise ValueError(f"Run fase 2 {target} belum selesai.")
        meta, folder = cocok[0]
        for kunci in ("model", "revisi", "laju", "batch", "panjang_maks"):
            if meta.get(kunci) != pilihan[kunci]:
                raise ValueError(f"{target}: {kunci} = {meta.get(kunci)}, berbeda dengan pilihan fase 1 ({pilihan[kunci]}).")
        _periksa_data(meta, sha_lokal)
        if not (meta.get("model_disimpan") or {}).get("sha256"):
            raise ValueError(f"{target}: bobot model tidak tercatat tersimpan. Jalankan ulang run ini di Colab.")
        hasil.append((meta, folder))
    return hasil


def _prediksi_baseline(folder_baseline: Path, folder_data: Path, nama_set: str, jumlah: int) -> list:
    """Prediksi baseline per sampel, hanya jika dibuat dari berkas data yang sama dengan di laptop."""
    ringkasan = alat.baca_json(folder_baseline / "ringkasan.json")
    berkas = f"{nama_set}.csv"
    if ringkasan["sha256_data"].get(berkas) != sha256_berkas(folder_data / berkas):
        raise ValueError(f"Prediksi baseline {nama_set} dibuat dari {berkas} yang berbeda dengan data di laptop.")
    return _baca_prediksi_sepanjang(folder_baseline / f"prediksi_{nama_set}.csv", jumlah)


def putuskan(folder_hasil=HASIL_BAWAAN, folder_data=DATA_BAWAAN, keluaran=KELUARAN_BAWAAN, folder_baseline=BASELINE_BAWAAN, ulangan: int = 1000) -> dict:
    """Menerapkan aturan keputusan di validasi dan menulis keputusan_validasi.json.

    Yang dibandingkan adalah IndoBERT benih median dengan baseline yang
    dibekukan, pada baris validasi yang sama (bootstrap berpasangan).
    """
    folder_data, keluaran, folder_baseline = Path(folder_data), Path(keluaran), Path(folder_baseline)
    tujuan = keluaran / "keputusan_validasi.json"
    if tujuan.exists():
        raise FileExistsError(f"{tujuan} sudah ada. Keputusan validasi dikunci dan tidak ditimpa.")
    pilihan = alat.baca_json(keluaran / "pilihan_fase1.json")
    label = alat.baca_kolom(folder_data / "validasi.csv", ["label"])["label"]
    runs = _runs_fase2(folder_hasil, pilihan, _sha_data_lokal(folder_data))

    per_benih = []
    for meta, folder in runs:
        tebak = alat.tebakan(_baca_prediksi_sepanjang(folder / "prediksi_validasi.csv", len(label)))
        skor = macro_f1(label, tebak)
        skor_colab = meta.get("macro_f1_validasi_terbaik")
        per_benih.append(
            {
                "benih": meta["benih"],
                "id_run": meta["id_run"],
                # Skor dari prediksi model akhir (bobot epoch terbaik yang dimuat ulang). Inilah yang dipakai.
                "skor": skor,
                "skor_colab_epoch_terbaik": skor_colab,
                # Seharusnya sama; jika tidak, prediksi fp16 di GPU tidak deterministik dan perlu dicatat di laporan.
                "skor_sama_dengan_colab": skor_colab is not None and abs(skor - skor_colab) <= TOLERANSI_SKOR,
                "epoch_terbaik": meta.get("epoch_terbaik"),
                "tebak": tebak,
            }
        )
    median = benih_median(per_benih)
    tebak_baseline = alat.tebakan(_prediksi_baseline(folder_baseline, folder_data, "validasi", len(label)))
    skor_baseline = macro_f1(label, tebak_baseline)
    selisih = bootstrap_selisih(label, tebak_baseline, median["tebak"], LABEL, ulangan, alat.BENIH)
    lolos = lolos_aturan_validasi(selisih)

    keputusan = {
        "dibuat": _sekarang(),
        "pilihan_fase1": {k: pilihan[k] for k in ("model", "revisi", "laju", "batch", "panjang_maks")},
        "benih_median": median["benih"],
        "id_run_median": median["id_run"],
        "per_benih": [
            {**{k: v for k, v in p.items() if k != "tebak"}, "selisih_dengan_baseline": p["skor"] - skor_baseline} for p in per_benih
        ],
        "baseline_macro_f1_validasi": skor_baseline,
        "selisih_validasi": selisih,
        "syarat": {
            "validasi": {
                "lolos": lolos,
                "aturan": (
                    f"selisih macro-F1 validasi (IndoBERT benih median dikurangi baseline) >= {alat.SELISIH_MINIMAL} "
                    "DAN batas bawah interval 95% bootstrap berpasangan > 0"
                ),
                "catatan": "Angka 0,02 adalah pilihan pengguna (laporan 022), bukan standar.",
            },
            "cpu": {
                "status": "belum diukur" if lolos else "tidak diukur karena tidak lolos aturan validasi",
                "ambang": dict(alat.AMBANG_CPU),
            },
            "lisensi": {
                "status": "belum dipastikan",
                "catatan": "Model berlisensi MIT menurut halaman modelnya; lisensi data Multilabel dan kamus IndoCollex belum pasti.",
            },
        },
        "kesimpulan": (
            "IndoBERT lolos aturan validasi. Lanjutkan pengukuran CPU dan pemeriksaan lisensi sebelum dipakai di backend."
            if lolos
            else "IndoBERT tidak lolos aturan validasi. Baseline tetap dipakai di backend."
        ),
    }
    alat.tulis_json(tujuan, keputusan)
    return keputusan


def _nilai_lintas(label: list, peluang: list, ulangan: int) -> tuple:
    """Metrik lintas domain (ketat, persen netral, paksa dua kelas) beserta interval 95% macro-F1-nya."""
    tebak, paksa = alat.tebakan(peluang), alat.tebakan_paksa(peluang)
    hasil = metrik_lintas_domain(label, tebak, peluang, LABEL)
    hasil["ketat"]["interval_95_macro_f1"] = list(bootstrap_macro_f1(label, tebak, DUA_KELAS, ulangan, alat.BENIH))
    hasil["paksa_dua_kelas"]["interval_95_macro_f1"] = list(bootstrap_macro_f1(label, paksa, DUA_KELAS, ulangan, alat.BENIH))
    return hasil, tebak, paksa


def nilai_uji(
    folder_hasil=HASIL_BAWAAN,
    folder_data=DATA_BAWAAN,
    keluaran=KELUARAN_BAWAAN,
    folder_baseline=BASELINE_BAWAAN,
    ulangan: int = 1000,
    ulang_alasan: str | None = None,
) -> dict:
    """Membuka data uji IndoBERT sekali dan menulis perbandingan_akhir.json.

    Semua pemeriksaan (keputusan validasi ada, data sama dengan yang dipakai
    di Colab dan oleh baseline) dilakukan sebelum pembukaan dicatat dan
    sebelum label uji dibaca.
    """
    folder_data, keluaran, folder_baseline = Path(folder_data), Path(keluaran), Path(folder_baseline)
    jalur_keputusan = keluaran / "keputusan_validasi.json"
    if not jalur_keputusan.exists():
        raise FileNotFoundError(f"{jalur_keputusan} belum ada. Jalankan putuskan lebih dulu; data uji dibuka setelah keputusan validasi.")
    keputusan = alat.baca_json(jalur_keputusan)
    pilihan = alat.baca_json(keluaran / "pilihan_fase1.json")
    runs = _runs_fase2(folder_hasil, pilihan, _sha_data_lokal(folder_data))

    ringkasan_data = json.loads((folder_data / "ringkasan.json").read_text(encoding="utf-8"))
    nama_lintas = list(ringkasan_data.get("lintas_domain", {}))
    daftar_set = ["uji"] + [f"lintas_{n}" for n in nama_lintas]
    for nama in daftar_set:
        sidik = sha256_berkas(folder_data / f"{nama}.csv")
        for meta, _ in runs:
            if (meta.get("sha256_sumber") or {}).get(nama) != sidik:
                raise ValueError(f"{meta['id_run']}: teks {nama} di Colab berasal dari {nama}.csv yang berbeda dengan data di laptop.")
    jumlah = {nama: len(alat.baca_kolom(folder_data / f"{nama}.csv", ["teks"])["teks"]) for nama in daftar_set}
    peluang_baseline = {nama: _prediksi_baseline(folder_baseline, folder_data, nama, jumlah[nama]) for nama in daftar_set}
    peluang_indobert = {
        meta["benih"]: {nama: _baca_prediksi_sepanjang(folder / f"prediksi_{nama}.csv", jumlah[nama]) for nama in daftar_set}
        for meta, folder in runs
    }
    benih_m = keputusan["benih_median"]
    folder_median = next(folder for meta, folder in runs if meta["benih"] == benih_m)

    catatan = catat_pembukaan(keluaran, sha256_berkas(folder_median / "prediksi_uji.csv"), ulang_alasan)

    label = alat.baca_kolom(folder_data / "uji.csv", ["label"])["label"]
    per_benih = {}
    for benih, peluang in peluang_indobert.items():
        tebak = alat.tebakan(peluang["uji"])
        per_benih[str(benih)] = metrik_klasifikasi(label, tebak)
        per_benih[str(benih)]["interval_95_macro_f1"] = list(bootstrap_macro_f1(label, tebak, LABEL, ulangan, alat.BENIH))
    tebak_b = alat.tebakan(peluang_baseline["uji"])
    metrik_b = metrik_klasifikasi(label, tebak_b)
    metrik_b["interval_95_macro_f1"] = list(bootstrap_macro_f1(label, tebak_b, LABEL, ulangan, alat.BENIH))
    hasil_uji = {
        "jumlah": len(label),
        "indobert": {"benih_median": benih_m, "per_benih": per_benih},
        "baseline": metrik_b,
        "selisih_indobert_kurang_baseline": bootstrap_selisih(
            label, tebak_b, alat.tebakan(peluang_indobert[benih_m]["uji"]), LABEL, ulangan, alat.BENIH
        ),
    }

    hasil_lintas = {}
    for n in nama_lintas:
        nama = f"lintas_{n}"
        label = alat.baca_kolom(folder_data / f"{nama}.csv", ["label"])["label"]
        m_i, t_i, p_i = _nilai_lintas(label, peluang_indobert[benih_m][nama], ulangan)
        m_b, t_b, p_b = _nilai_lintas(label, peluang_baseline[nama], ulangan)
        hasil_lintas[n] = {
            "jumlah": len(label),
            "indobert": m_i,
            "indobert_per_benih_macro_f1": {
                str(b): {
                    "ketat": metrik_lintas_domain(label, alat.tebakan(p[nama]), p[nama], LABEL)["ketat"]["macro_f1"],
                    "paksa_dua_kelas": macro_f1(label, alat.tebakan_paksa(p[nama]), DUA_KELAS),
                }
                for b, p in peluang_indobert.items()
            },
            "baseline": m_b,
            "selisih_ketat": bootstrap_selisih(label, t_b, t_i, DUA_KELAS, ulangan, alat.BENIH),
            "selisih_paksa_dua_kelas": bootstrap_selisih(label, p_b, p_i, DUA_KELAS, ulangan, alat.BENIH),
        }

    hasil = {
        "dibuat": _sekarang(),
        "pembukaan_ke": len(catatan),
        "catatan": "Hasil uji dan lintas domain hanya dilaporkan. Keputusan backend sudah ditetapkan dari validasi (keputusan_validasi.json).",
        "keputusan_validasi": {k: keputusan[k] for k in ("benih_median", "selisih_validasi", "syarat", "kesimpulan")},
        "uji": hasil_uji,
        "lintas_domain": hasil_lintas,
    }
    alat.tulis_json(keluaran / "perbandingan_akhir.json", hasil)
    return hasil


def main():
    """Membaca argumen lalu menjalankan pilih, putuskan, atau uji, dan mencetak ringkasannya."""
    parser = argparse.ArgumentParser(description="Evaluasi hasil IndoBERT dari Colab dengan metrik.py.")
    sub = parser.add_subparsers(dest="perintah", required=True)
    for nama, bantuan in [("pilih", "pilih konfigurasi dari validasi fase 1"), ("putuskan", "aturan keputusan di validasi fase 2"), ("uji", "buka data uji sekali")]:
        p = sub.add_parser(nama, help=bantuan)
        p.add_argument("--hasil", default=HASIL_BAWAAN, help="folder hasil Colab yang sudah diekstrak")
        p.add_argument("--data", default=DATA_BAWAAN)
        p.add_argument("--keluaran", default=KELUARAN_BAWAAN)
        if nama == "pilih":
            p.add_argument("--model", nargs="+", choices=alat.URUTAN_MODEL, default=list(alat.URUTAN_MODEL))
        else:
            p.add_argument("--baseline", default=BASELINE_BAWAAN, help="folder hasil simpan_prediksi_baseline.py")
            p.add_argument("--ulangan-bootstrap", type=int, default=1000)
        if nama == "uji":
            p.add_argument("--ulang", metavar="ALASAN", help="alasan membuka data uji lagi")
    a = parser.parse_args()
    try:
        if a.perintah == "pilih":
            p = pilih(a.hasil, a.data, a.keluaran, a.model)
            for k in p["semua_run"]:
                print(f"{k['id_run']}: macro-F1 validasi {k['skor']:.4f} (epoch {k['epoch_terbaik']}), {(k['detik_total'] or 0) / 60:.1f} menit")
            print(f"Terpilih: {p['model']} laju {p['laju']:.0e}, panjang maks {p['panjang_maks']}, macro-F1 validasi {p['skor_validasi']:.4f}")
        elif a.perintah == "putuskan":
            k = putuskan(a.hasil, a.data, a.keluaran, a.baseline, a.ulangan_bootstrap)
            s = k["selisih_validasi"]
            print(f"Benih median: {k['benih_median']}. Selisih macro-F1 validasi {s['selisih']:+.4f}, interval 95% [{s['bawah']:+.4f}, {s['atas']:+.4f}]")
            print(k["kesimpulan"])
        else:
            r = nilai_uji(a.hasil, a.data, a.keluaran, a.baseline, a.ulangan_bootstrap, a.ulang)
            u = r["uji"]
            mi = u["indobert"]["per_benih"][str(u["indobert"]["benih_median"])]
            print(f"Uji (pembukaan ke-{r['pembukaan_ke']}): IndoBERT macro-F1 {mi['macro_f1']:.4f} {mi['interval_95_macro_f1']}, baseline {u['baseline']['macro_f1']:.4f} {u['baseline']['interval_95_macro_f1']}")
            s = u["selisih_indobert_kurang_baseline"]
            print(f"Selisih uji {s['selisih']:+.4f}, interval 95% [{s['bawah']:+.4f}, {s['atas']:+.4f}]. {r['catatan']}")
    except (UjiSudahDibuka, ValueError, FileNotFoundError, FileExistsError) as e:
        sys.exit(f"Dihentikan: {e}")


if __name__ == "__main__":
    main()
