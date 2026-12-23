# Melatih dan menjalankan IndoBERT di Google Colab dengan GPU (laporan 021 dan 022).
#
# PERHATIAN: bagian yang memakai torch dan transformers BELUM PERNAH
# DIJALANKAN di laptop, karena kedua pustaka itu sengaja tidak dipasang di
# sana. Fungsi-fungsi itu ditandai "[BELUM DIJALANKAN LOKAL]". Yang sudah
# diuji di laptop hanya bagian tanpa torch: rencana run, pembacaan paket dan
# manifest, serta pengemasan hasil (ai-service/test/test_latih_indobert_colab.py).
# Karena itu, jalankan --uji-asap lebih dulu di Colab sebelum pelatihan penuh.
#
# Perintah:
#   fase1  Melatih setiap konfigurasi (model x laju belajar, benih 17) dan
#          menyimpan prediksi VALIDASI di setiap epoch. Tidak ada prediksi uji.
#   fase2  Melatih konfigurasi terpilih (pilihan_fase1.json) dengan benih 17,
#          18, dan 19. Untuk setiap benih, epoch dengan macro-F1 validasi
#          terbaik dipakai untuk memprediksi validasi, uji, dan lintas domain.
#          Label uji dan lintas domain tidak pernah ada di Colab.
#   kemas  Mengemas hasil satu fase (tanpa bobot model) menjadi satu zip
#          untuk diunduh ke laptop.
#
# Setiap run langsung ditulis ke folder --keluaran (di Google Drive) setiap
# epoch. Run yang sudah punya selesai.json dilewati, jadi jika sesi Colab
# terputus, cukup jalankan perintah yang sama lagi. Run yang terputus di
# tengah diulang dari awal.
#
# Log hanya berisi angka, nama run, nama berkas, dan waktu. Teks ulasan tidak
# pernah dicetak atau ditulis ke log.
#
# Contoh di Colab (lihat ai-service/indobert/README.md untuk langkah lengkap):
#   python /content/paket/kode/latih_indobert_colab.py fase1 \
#       --paket /content/paket --keluaran /content/drive/MyDrive/reviewinsight/hasil \
#       --model indobert-base-p1

import argparse
import contextlib
import os
import platform
import random
import subprocess
import sys
import time
import zipfile
from datetime import datetime, timezone
from pathlib import Path

FOLDER_INI = Path(__file__).resolve().parent
# Di paket Colab semua modul ada di satu folder (kode/); di repo, metrik.py dan
# prapemrosesan.py ada satu folder di atasnya (ai-service/).
for _jalur in (FOLDER_INI, FOLDER_INI.parent):
    if str(_jalur) not in sys.path:
        sys.path.insert(0, str(_jalur))

import alat_indobert as alat
import metrik
import prapemrosesan
from metrik import LABEL, macro_f1
from prapemrosesan import sha256_berkas

# Banyaknya baris yang dipakai --uji-asap: cukup untuk memeriksa alur, terlalu sedikit untuk dinilai.
JUMLAH_ASAP = 64
UKURAN_BATCH_PREDIKSI = 128


def sekarang() -> str:
    """Waktu UTC sekarang dalam format ISO, untuk log dan metadata."""
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


class Pencatat:
    """Mencetak satu baris log ke layar dan menambahkannya ke log.txt.

    Hanya dipanggil dengan angka, nama run, dan nama berkas. Teks ulasan
    tidak pernah dikirim ke sini.
    """

    def __init__(self, jalur):
        """Menyiapkan folder log.txt."""
        self.jalur = Path(jalur)
        self.jalur.parent.mkdir(parents=True, exist_ok=True)

    def __call__(self, pesan: str):
        """Menulis [pesan] dengan cap waktu."""
        baris = f"[{sekarang()}] {pesan}"
        print(baris, flush=True)
        with open(self.jalur, "a", encoding="utf-8") as f:
            f.write(baris + "\n")


def sidik_kode() -> dict:
    """SHA-256 kode yang sedang berjalan, dengan kunci seperti di manifest (kode/<nama>)."""
    modul = {
        "latih_indobert_colab.py": Path(__file__),
        "alat_indobert.py": Path(alat.__file__),
        "metrik.py": Path(metrik.__file__),
        "prapemrosesan.py": Path(prapemrosesan.__file__),
    }
    return {f"kode/{nama}": sha256_berkas(jalur) for nama, jalur in modul.items()}


def rencana_fase1(daftar_model: list, daftar_laju: list, batch: int, benih: int = alat.BENIH, epoch_maks: int = alat.EPOCH_MAKS) -> list:
    """Daftar run fase 1. Model diurutkan seperti alat.URUTAN_MODEL, jadi indobert-base-p1 selalu lebih dulu."""
    hasil = []
    for model in [m for m in alat.URUTAN_MODEL if m in daftar_model]:
        for laju in daftar_laju:
            hasil.append(
                {
                    "fase": 1,
                    "id_run": alat.id_run(model, laju, batch, benih),
                    "model": model,
                    "laju": laju,
                    "batch": batch,
                    "benih": benih,
                    "epoch_maks": epoch_maks,
                }
            )
    return hasil


def rencana_fase2(pilihan: dict, daftar_benih: list, epoch_maks: int | None = None) -> list:
    """Daftar run fase 2: konfigurasi terpilih (termasuk panjang token maksimumnya) dengan setiap benih."""
    return [
        {
            "fase": 2,
            "id_run": alat.id_run(pilihan["model"], pilihan["laju"], pilihan["batch"], b),
            "model": pilihan["model"],
            "laju": pilihan["laju"],
            "batch": pilihan["batch"],
            "benih": b,
            "epoch_maks": epoch_maks or pilihan["epoch_maks"],
            "panjang_maks": pilihan["panjang_maks"],
        }
        for b in daftar_benih
    ]


def _periksa_manifest(folder: Path, manifest: dict, bagian: str):
    """Menghentikan proses jika ada berkas paket yang hilang atau berubah."""
    masalah = alat.periksa_manifest(folder, manifest[bagian])
    if masalah:
        raise ValueError("Isi paket tidak cocok dengan manifest: " + "; ".join(masalah))


def muat_data(folder_paket, fase: int, batasi: int | None = None) -> dict:
    """Membaca paket yang sudah diekstrak, setelah memeriksa SHA-256 setiap berkasnya.

    Fase 1 dan 2 sama-sama butuh latih dan validasi (dari paket fase 1).
    Fase 2 juga butuh teks uji dan lintas domain serta pilihan_fase1.json
    (dari paket fase 2). Kode yang berjalan harus sama dengan kode di
    manifest fase yang dijalankan. [batasi] mengambil sejumlah baris pertama
    saja, untuk uji asap.
    """
    folder = Path(folder_paket)
    manifest1 = alat.baca_json(folder / "manifest_fase1.json")
    _periksa_manifest(folder, manifest1, "data")
    manifest_kode = manifest1 if fase == 1 else alat.baca_json(folder / "manifest_fase2.json")
    if sidik_kode() != manifest_kode["kode"]:
        raise ValueError(f"Kode yang berjalan berbeda dengan kode di manifest fase {fase}. Ekstrak ulang paketnya.")

    data = {"sha256_data": dict(manifest1["data"]), "sha256_sumber": None}
    for nama in ("latih", "validasi"):
        isi = alat.baca_kolom(folder / "data" / f"{nama}.csv", ["teks", "label"])
        teks, label = isi["teks"][:batasi], isi["label"][:batasi]
        asing = sorted(set(label) - set(LABEL))
        if asing:
            raise ValueError(f"{nama}.csv memuat label di luar {LABEL}: {asing}")
        data[nama] = {"teks": teks, "label": label, "y": [LABEL.index(lb) for lb in label]}

    if fase == 2:
        manifest2 = manifest_kode
        _periksa_manifest(folder, manifest2, "data")
        data["set_prediksi"] = {}
        for nama, rel in manifest2["set_prediksi"].items():
            isi = alat.baca_kolom(folder / rel, ["nomor", "teks"])
            if isi["nomor"] != [str(i) for i in range(1, len(isi["nomor"]) + 1)]:
                raise ValueError(f"{rel}: kolom nomor harus 1, 2, 3, ... berurutan.")
            data["set_prediksi"][nama] = isi["teks"][:batasi]
        data["sha256_data"].update(manifest2["data"])
        data["sha256_sumber"] = manifest2["sumber"]
        data["pilihan"] = alat.baca_json(folder / "pilihan_fase1.json")
    return data


def kemas_hasil(akar, fase: int) -> Path:
    """Mengemas folder fase<n> beserta log dan catatan lingkungan menjadi hasil_fase<n>.zip.

    Folder model/ (bobot, ratusan MB) tidak ikut; unduh terpisah jika dibutuhkan
    untuk pengukuran CPU.
    """
    akar = Path(akar)
    tujuan = akar / f"hasil_fase{fase}.zip"
    with zipfile.ZipFile(tujuan, "w", zipfile.ZIP_DEFLATED) as z:
        for jalur in sorted((akar / f"fase{fase}").rglob("*")):
            rel = jalur.relative_to(akar)
            if jalur.is_file() and "model" not in rel.parts and not jalur.name.endswith(".sementara"):
                z.write(jalur, rel.as_posix())
        for nama in ("lingkungan.json", "pip_freeze_colab.txt", "log.txt"):
            if (akar / nama).exists():
                z.write(akar / nama, nama)
    return tujuan


# ---------------------------------------------------------------------------
# Bagian di bawah ini membutuhkan torch dan transformers.
# [BELUM DIJALANKAN LOKAL]: hanya bisa dijalankan di Colab.
# ---------------------------------------------------------------------------


def _impor_torch():
    """[BELUM DIJALANKAN LOKAL] Mengimpor torch hanya saat dibutuhkan, supaya berkas ini bisa diuji tanpa torch.

    CUBLAS_WORKSPACE_CONFIG harus diatur sebelum CUDA dipakai, agar operasi
    matriks di GPU bisa dibuat deterministik.
    """
    os.environ.setdefault("CUBLAS_WORKSPACE_CONFIG", ":4096:8")
    import torch

    return torch


def _wajib_gpu(torch, uji_asap: bool):
    """[BELUM DIJALANKAN LOKAL] Pelatihan penuh hanya di GPU; uji asap boleh di CPU."""
    if not torch.cuda.is_available() and not uji_asap:
        raise SystemExit("GPU tidak ditemukan. Di Colab pilih Runtime > Change runtime type > GPU, lalu jalankan lagi.")


def catat_lingkungan(torch, akar: Path) -> dict:
    """[BELUM DIJALANKAN LOKAL] Mencatat versi pustaka, GPU, dan pip freeze Colab ke folder keluaran."""
    import transformers

    info = {
        "waktu": sekarang(),
        "python": platform.python_version(),
        "torch": torch.__version__,
        "cuda": torch.version.cuda,
        "transformers": transformers.__version__,
        "gpu": torch.cuda.get_device_name(0) if torch.cuda.is_available() else None,
    }
    try:
        import tokenizers

        info["tokenizers"] = tokenizers.__version__
    except ImportError:
        info["tokenizers"] = None
    freeze = subprocess.run([sys.executable, "-m", "pip", "freeze"], capture_output=True, text=True, check=False).stdout
    akar.mkdir(parents=True, exist_ok=True)
    (akar / "pip_freeze_colab.txt").write_text(freeze, encoding="utf-8")
    alat.tulis_json(akar / "lingkungan.json", info)
    return info


def atur_benih(torch, benih: int):
    """[BELUM DIJALANKAN LOKAL] Menyamakan benih Python, NumPy, dan torch.

    Hasil di GPU tetap bisa sedikit berbeda antarjalankan; mode deterministik
    dipasang dengan warn_only, jadi operasi yang tidak punya versi
    deterministik hanya memberi peringatan.
    """
    import numpy as np

    random.seed(benih)
    np.random.seed(benih)
    torch.manual_seed(benih)
    if torch.cuda.is_available():
        torch.cuda.manual_seed_all(benih)
    torch.backends.cudnn.benchmark = False
    torch.use_deterministic_algorithms(True, warn_only=True)


def muat_tokenizer(model: str):
    """[BELUM DIJALANKAN LOKAL] Tokenizer WordPiece dari vocab.txt model, pada revisi yang dikunci.

    Kelas BertTokenizer dipakai untuk ketiga model, karena kartu model
    IndoBenchmark (termasuk versi lite yang berarsitektur ALBERT) memakai
    BertTokenizer, dan tokenizer_config.json mereka kosong.
    """
    spek = alat.MODEL[model]
    try:
        from transformers import BertTokenizerFast as Kelas
    except ImportError:
        from transformers import BertTokenizer as Kelas
    return Kelas.from_pretrained(spek["repo"], revision=spek["revisi"], do_lower_case=True)


def muat_model(model: str):
    """[BELUM DIJALANKAN LOKAL] Model praltih dengan kepala klasifikasi tiga kelas baru, pada revisi yang dikunci."""
    from transformers import AutoModelForSequenceClassification

    spek = alat.MODEL[model]
    return AutoModelForSequenceClassification.from_pretrained(
        spek["repo"],
        revision=spek["revisi"],
        num_labels=len(LABEL),
        id2label=dict(enumerate(LABEL)),
        label2id={lb: i for i, lb in enumerate(LABEL)},
    )


def tokenisasi(tokenizer, teks: list, panjang_maks: int | None = None) -> list:
    """[BELUM DIJALANKAN LOKAL] Mengubah teks menjadi nomor token, setelah dijadikan huruf kecil.

    Huruf kecil dibuat di sini secara eksplisit karena ketiga model
    uncased. Tanpa [panjang_maks], teks tidak dipotong (untuk langkah 0).
    """
    kecil = [t.lower() for t in teks]
    if panjang_maks is None:
        return tokenizer(kecil, add_special_tokens=True, truncation=False)["input_ids"]
    return tokenizer(kecil, add_special_tokens=True, truncation=True, max_length=panjang_maks)["input_ids"]


def langkah_nol(model: str, tokenizer, teks_latih: list) -> dict:
    """[BELUM DIJALANKAN LOKAL] Sebaran panjang token data latih, panjang maksimum terpilih, dan persen [UNK]."""
    ids = tokenisasi(tokenizer, teks_latih)
    hasil = alat.pilih_panjang_maksimum([len(x) for x in ids])
    hasil["persen_unk"] = alat.persen_token_unk(ids, set(tokenizer.all_special_ids), tokenizer.unk_token_id)
    hasil.update(model=model, kelas_tokenizer=type(tokenizer).__name__, ukuran_kosakata=len(tokenizer), dibuat=sekarang())
    return hasil


def _autocast(torch, perangkat: str):
    """[BELUM DIJALANKAN LOKAL] Presisi campuran fp16 di GPU; di CPU tidak ada perubahan."""
    if perangkat == "cuda":
        return torch.autocast(device_type="cuda", dtype=torch.float16)
    return contextlib.nullcontext()


def ramalkan(torch, model, daftar_ids: list, id_pad: int, perangkat: str, ukuran: int = UKURAN_BATCH_PREDIKSI) -> list:
    """[BELUM DIJALANKAN LOKAL] Peluang per kelas untuk setiap teks, berurutan seperti masukan.

    Teks diurutkan menurut panjang supaya setiap batch hanya diberi padding
    sedikit, lalu hasilnya dikembalikan ke urutan semula. Dipakai juga oleh
    ukur_kecepatan_cpu.py.
    """
    model.eval()
    hasil = [None] * len(daftar_ids)
    urut = alat.urutan_menurut_panjang([len(x) for x in daftar_ids])
    with torch.inference_mode():
        for nomor in alat.potong_batch(urut, ukuran):
            ids, mask = alat.isi_padding([daftar_ids[i] for i in nomor], id_pad)
            with _autocast(torch, perangkat):
                logit = model(input_ids=torch.tensor(ids, device=perangkat), attention_mask=torch.tensor(mask, device=perangkat)).logits
            for i, p in zip(nomor, torch.softmax(logit.float(), dim=-1).cpu().tolist()):
                hasil[i] = p
    return hasil


def buat_pengoptimal(torch, model, laju: float):
    """[BELUM DIJALANKAN LOKAL] AdamW; bias dan bobot normalisasi (tensor 1 dimensi) tidak diberi weight decay."""
    dengan = [p for p in model.parameters() if p.requires_grad and p.ndim > 1]
    tanpa = [p for p in model.parameters() if p.requires_grad and p.ndim <= 1]
    return torch.optim.AdamW(
        [{"params": dengan, "weight_decay": alat.PELURUHAN_BOBOT}, {"params": tanpa, "weight_decay": 0.0}],
        lr=laju,
    )


def jalankan_run(torch, r: dict, data: dict, folder_run: Path, catat, simpan_model: bool) -> dict:
    """[BELUM DIJALANKAN LOKAL] Melatih satu run dan menyimpan hasilnya ke [folder_run] setiap epoch.

    Setiap epoch: latih satu putaran, prediksi validasi, tulis
    validasi_epoch_<n>.csv dan metadata.json. Di fase 2, bobot epoch terbaik
    disalin ke memori CPU, lalu dipakai untuk prediksi akhir validasi, uji,
    dan lintas domain, serta disimpan ke model/ (safetensors).
    """
    perangkat = "cuda" if torch.cuda.is_available() else "cpu"
    pakai_amp = perangkat == "cuda"
    folder_run.mkdir(parents=True, exist_ok=True)
    atur_benih(torch, r["benih"])
    mulai = time.time()

    tokenizer = muat_tokenizer(r["model"])
    model = muat_model(r["model"]).to(perangkat)
    id_pad = tokenizer.pad_token_id
    x_latih = tokenisasi(tokenizer, data["latih"]["teks"], r["panjang_maks"])
    x_validasi = tokenisasi(tokenizer, data["validasi"]["teks"], r["panjang_maks"])
    y_latih = data["latih"]["y"]

    total, pemanasan = alat.hitung_langkah(len(x_latih), r["batch"], r["epoch_maks"])
    pengoptimal = buat_pengoptimal(torch, model, r["laju"])
    jadwal = torch.optim.lr_scheduler.LambdaLR(pengoptimal, lambda s: alat.faktor_laju(s, total, pemanasan))
    penskala = torch.amp.GradScaler("cuda", enabled=pakai_amp)

    meta = {
        **r,
        "repo": alat.MODEL[r["model"]]["repo"],
        "revisi": alat.MODEL[r["model"]]["revisi"],
        "porsi_pemanasan": alat.PORSI_PEMANASAN,
        "langkah_total": total,
        "langkah_pemanasan": pemanasan,
        "peluruhan_bobot": alat.PELURUHAN_BOBOT,
        "batas_norma_gradien": alat.BATAS_NORMA_GRADIEN,
        "presisi": "fp16 campuran" if pakai_amp else "fp32",
        "jumlah": {"latih": len(x_latih), "validasi": len(x_validasi)},
        "sha256_data": data["sha256_data"],
        "sha256_sumber": data["sha256_sumber"],
        "sha256_kode": sidik_kode(),
        "lingkungan": data.get("lingkungan"),
        "kelas_tokenizer": type(tokenizer).__name__,
        "mulai": sekarang(),
        "epoch": [],
    }
    terbaik = {"f1": -1.0, "epoch": None, "keadaan": None}

    for epoch in range(1, r["epoch_maks"] + 1):
        t0 = time.time()
        model.train()
        jumlah_loss, n_batch = 0.0, 0
        for nomor in alat.potong_batch(alat.urutan_acak(len(x_latih), r["benih"], epoch), r["batch"]):
            ids, mask = alat.isi_padding([x_latih[i] for i in nomor], id_pad)
            ids_t = torch.tensor(ids, device=perangkat)
            mask_t = torch.tensor(mask, device=perangkat)
            y_t = torch.tensor([y_latih[i] for i in nomor], device=perangkat)
            with _autocast(torch, perangkat):
                logit = model(input_ids=ids_t, attention_mask=mask_t).logits
            loss = torch.nn.functional.cross_entropy(logit.float(), y_t)
            pengoptimal.zero_grad(set_to_none=True)
            penskala.scale(loss).backward()
            # Gradien dikembalikan ke skala asli dulu, baru dipotong normanya.
            penskala.unscale_(pengoptimal)
            torch.nn.utils.clip_grad_norm_(model.parameters(), alat.BATAS_NORMA_GRADIEN)
            penskala.step(pengoptimal)
            penskala.update()
            jadwal.step()
            jumlah_loss += loss.item()
            n_batch += 1
        detik_latih = time.time() - t0

        t1 = time.time()
        peluang = ramalkan(torch, model, x_validasi, id_pad, perangkat)
        f1 = macro_f1(data["validasi"]["label"], alat.tebakan(peluang))
        alat.tulis_prediksi(folder_run / f"validasi_epoch_{epoch}.csv", peluang)
        meta["epoch"].append(
            {
                "epoch": epoch,
                "loss_rata": jumlah_loss / max(1, n_batch),
                "macro_f1_validasi": f1,
                "detik_latih": detik_latih,
                "detik_validasi": time.time() - t1,
            }
        )
        if f1 > terbaik["f1"]:
            terbaik.update(f1=f1, epoch=epoch)
            if r["fase"] == 2:
                terbaik["keadaan"] = {k: v.detach().to("cpu", copy=True) for k, v in model.state_dict().items()}
        meta.update(epoch_terbaik=terbaik["epoch"], macro_f1_validasi_terbaik=terbaik["f1"])
        alat.tulis_json(folder_run / "metadata.json", meta)
        catat(f"{r['id_run']} epoch {epoch}/{r['epoch_maks']}: loss {meta['epoch'][-1]['loss_rata']:.4f}, macro-F1 validasi {f1:.4f}, latih {detik_latih:.0f} detik")

    if r["fase"] == 2:
        model.load_state_dict(terbaik["keadaan"])
        t2 = time.time()
        set_akhir = {"validasi": x_validasi}
        for nama, teks in data["set_prediksi"].items():
            set_akhir[nama] = tokenisasi(tokenizer, teks, r["panjang_maks"])
        for nama, ids in set_akhir.items():
            peluang = ramalkan(torch, model, ids, id_pad, perangkat)
            alat.tulis_prediksi(folder_run / f"prediksi_{nama}.csv", peluang)
            meta["jumlah"][nama] = len(ids)
            if nama == "validasi":
                meta["macro_f1_validasi_model_akhir"] = macro_f1(data["validasi"]["label"], alat.tebakan(peluang))
        meta["detik_prediksi_akhir"] = time.time() - t2
        if simpan_model:
            # save_pretrained versi baru menyimpan bobot dalam format safetensors (bukan pickle).
            model.save_pretrained(folder_run / "model")
            tokenizer.save_pretrained(folder_run / "model")
            meta["model_disimpan"] = "model/"

    meta.update(detik_total=time.time() - mulai, selesai=sekarang())
    alat.tulis_json(folder_run / "metadata.json", meta)
    alat.tulis_json(folder_run / "selesai.json", {"id_run": r["id_run"], "selesai": meta["selesai"]})
    del model, pengoptimal, terbaik
    if perangkat == "cuda":
        torch.cuda.empty_cache()
    return meta


def _jalankan_rencana(torch, rencana: list, data: dict, folder_fase: Path, catat, simpan_model: bool):
    """[BELUM DIJALANKAN LOKAL] Menjalankan run satu per satu dan melewati run yang sudah selesai."""
    for i, r in enumerate(rencana, start=1):
        folder_run = folder_fase / r["id_run"]
        if (folder_run / "selesai.json").exists():
            catat(f"run {i}/{len(rencana)} {r['id_run']}: sudah selesai, dilewati")
            continue
        catat(f"run {i}/{len(rencana)} {r['id_run']}: mulai (panjang maks {r['panjang_maks']})")
        meta = jalankan_run(torch, r, data, folder_run, catat, simpan_model)
        catat(
            f"run {i}/{len(rencana)} {r['id_run']}: selesai dalam {meta['detik_total'] / 60:.1f} menit, "
            f"macro-F1 validasi terbaik {meta['macro_f1_validasi_terbaik']:.4f} (epoch {meta['epoch_terbaik']})"
        )


def fase1(argumen):
    """[BELUM DIJALANKAN LOKAL] Langkah 0 (panjang token) per model, lalu semua run fase 1."""
    akar = Path(argumen.keluaran) / "asap" if argumen.uji_asap else Path(argumen.keluaran)
    catat = Pencatat(akar / "log.txt")
    torch = _impor_torch()
    _wajib_gpu(torch, argumen.uji_asap)
    data = muat_data(argumen.paket, 1, JUMLAH_ASAP if argumen.uji_asap else None)
    data["lingkungan"] = catat_lingkungan(torch, akar)
    catat(f"fase 1 dimulai: latih {len(data['latih']['y'])} baris, validasi {len(data['validasi']['y'])} baris, GPU {data['lingkungan']['gpu']}")

    rencana = rencana_fase1(argumen.model, argumen.laju, argumen.batch, epoch_maks=1 if argumen.uji_asap else alat.EPOCH_MAKS)
    folder_fase = akar / "fase1"
    panjang = {}
    for model in dict.fromkeys(r["model"] for r in rencana):
        jalur = folder_fase / f"langkah0_{model}.json"
        if not jalur.exists():
            alat.tulis_json(jalur, langkah_nol(model, muat_tokenizer(model), data["latih"]["teks"]))
        info = alat.baca_json(jalur)
        panjang[model] = info["panjang_maks"]
        catat(
            f"langkah 0 {model}: panjang maks {info['panjang_maks']}, terpotong {info['persen_terpotong']:.2f}%, "
            f"p95 {info['persentil']['p95']} token, [UNK] {info['persen_unk']:.3f}%"
        )
    for r in rencana:
        r["panjang_maks"] = panjang[r["model"]]
    _jalankan_rencana(torch, rencana, data, folder_fase, catat, simpan_model=False)
    catat("fase 1 selesai untuk model yang diminta")


def fase2(argumen):
    """[BELUM DIJALANKAN LOKAL] Konfigurasi terpilih dengan tiga benih, beserta prediksi uji dan lintas domain."""
    akar = Path(argumen.keluaran) / "asap" if argumen.uji_asap else Path(argumen.keluaran)
    catat = Pencatat(akar / "log.txt")
    torch = _impor_torch()
    _wajib_gpu(torch, argumen.uji_asap)
    data = muat_data(argumen.paket, 2, JUMLAH_ASAP if argumen.uji_asap else None)
    data["lingkungan"] = catat_lingkungan(torch, akar)
    rencana = rencana_fase2(data["pilihan"], argumen.benih, epoch_maks=1 if argumen.uji_asap else None)
    catat(f"fase 2 dimulai: konfigurasi {data['pilihan']['model']} laju {data['pilihan']['laju']}, benih {argumen.benih}")
    _jalankan_rencana(torch, rencana, data, akar / "fase2", catat, simpan_model=not argumen.tanpa_model)
    catat("fase 2 selesai")


def buat_parser() -> argparse.ArgumentParser:
    """Argumen baris perintah untuk ketiga perintah: fase1, fase2, dan kemas."""
    parser = argparse.ArgumentParser(description="Pelatihan dan prediksi IndoBERT di Google Colab.")
    sub = parser.add_subparsers(dest="perintah", required=True)

    p1 = sub.add_parser("fase1", help="latih semua konfigurasi, prediksi validasi saja")
    p1.add_argument("--paket", required=True, help="folder hasil ekstrak paket_fase1.zip")
    p1.add_argument("--keluaran", required=True, help="folder hasil di Google Drive")
    p1.add_argument("--model", nargs="+", choices=alat.URUTAN_MODEL, default=list(alat.URUTAN_MODEL))
    p1.add_argument("--laju", nargs="+", type=float, default=list(alat.LAJU_BELAJAR))
    p1.add_argument("--batch", type=int, default=alat.UKURAN_BATCH, help="turunkan ke 16 jika memori GPU tidak cukup")
    p1.add_argument("--uji-asap", action="store_true", help=f"{JUMLAH_ASAP} baris dan 1 epoch, hanya memeriksa alur")

    p2 = sub.add_parser("fase2", help="konfigurasi terpilih dengan tiga benih, prediksi uji dan lintas domain")
    p2.add_argument("--paket", required=True, help="folder hasil ekstrak paket_fase1.zip dan paket_fase2.zip")
    p2.add_argument("--keluaran", required=True, help="folder hasil di Google Drive")
    p2.add_argument("--benih", nargs="+", type=int, default=list(alat.BENIH_FASE2))
    p2.add_argument("--tanpa-model", action="store_true", help="jangan simpan bobot model ke Drive")
    p2.add_argument("--uji-asap", action="store_true", help=f"{JUMLAH_ASAP} baris dan 1 epoch, hanya memeriksa alur")

    pk = sub.add_parser("kemas", help="kemas hasil satu fase (tanpa bobot model) menjadi zip")
    pk.add_argument("--keluaran", required=True, help="folder hasil di Google Drive")
    pk.add_argument("--fase", type=int, choices=[1, 2], required=True)
    pk.add_argument("--uji-asap", action="store_true", help="kemas hasil uji asap")
    return parser


def main(daftar_argumen=None):
    """Menjalankan perintah yang diminta. Kesalahan isi paket dicetak sebagai pesan, bukan traceback."""
    argumen = buat_parser().parse_args(daftar_argumen)
    try:
        if argumen.perintah == "fase1":
            fase1(argumen)
        elif argumen.perintah == "fase2":
            fase2(argumen)
        else:
            akar = Path(argumen.keluaran) / "asap" if argumen.uji_asap else Path(argumen.keluaran)
            print(f"Hasil dikemas: {kemas_hasil(akar, argumen.fase)}")
    except (ValueError, FileNotFoundError) as e:
        sys.exit(f"Dihentikan: {e}")


if __name__ == "__main__":
    main()
