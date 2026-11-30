import os
import re
import time
import shutil
import threading
import logging
import pandas as pd
from flask import Flask, request, jsonify, g
from flask_cors import CORS
from sklearn.preprocessing import MinMaxScaler
from sklearn.neighbors import KNeighborsClassifier
from datetime import datetime
from auth import require_firebase_user, require_admin_or_petugas
from satusehat_client import client, SatuSehatError
from satusehat_sync import sync_patient
from dotenv import load_dotenv

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
env_path = os.path.join(BASE_DIR, ".env")
load_dotenv(env_path)

print("LOKASI ENV:", env_path)
print("FILE ENV ADA:", os.path.exists(env_path))
print("AUTO ENABLED:", repr(os.getenv("SATUSEHAT_AUTO_ENABLED")))
print("AUTO DRYRUN:", repr(os.getenv("SATUSEHAT_AUTO_DRYRUN")))
from satusehat_watcher import start_satusehat_watcher


class SensitiveDataFilter(logging.Filter):
    """
    Filter logging untuk menyamarkan NIK, Client Secret, dan token dari seluruh log.
    Menyamarkan parameter nik=<angka> menjadi nik=**** (termasuk format URL-encoded).
    """
    NIK_REGEX = re.compile(r'(nik\s*[=:]\s*|\bnik%3D|\bnik%3d)([0-9]{16})', re.IGNORECASE)
    NIK_PIPE_REGEX = re.compile(r'(\|%7C|\|)([0-9]{16})', re.IGNORECASE)
    BEARER_REGEX = re.compile(r'Bearer\s+[A-Za-z0-9\-_.]+', re.IGNORECASE)

    def filter(self, record: logging.LogRecord) -> bool:
        if isinstance(record.msg, str):
            record.msg = self.sanitize(record.msg)
        if record.args:
            if isinstance(record.args, dict):
                record.args = {k: self.sanitize(v) if isinstance(v, str) else v for k, v in record.args.items()}
            elif isinstance(record.args, tuple):
                record.args = tuple(self.sanitize(v) if isinstance(v, str) else v for v in record.args)
        return True

    @classmethod
    def sanitize(cls, text: str) -> str:
        if not isinstance(text, str):
            return text
        text = cls.NIK_REGEX.sub(r'\g<1>****', text)
        text = cls.NIK_PIPE_REGEX.sub(r'\g<1>****', text)
        text = cls.BEARER_REGEX.sub('Bearer ****', text)
        return text


# Inisialisasi logging dengan filter data sensitif
logging.basicConfig(level=logging.INFO, format="%(asctime)s - %(levelname)s - %(message)s")
logger = logging.getLogger(__name__)

sensitive_filter = SensitiveDataFilter()
logging.getLogger().addFilter(sensitive_filter)
logging.getLogger("werkzeug").addFilter(sensitive_filter)

# Rate limiter in-memory untuk endpoint /satusehat/sync-me
_last_sync_me_time = {}
_sync_me_lock = threading.Lock()
RATE_LIMIT_SYNC_ME_SECONDS = 60.0

app = Flask(__name__)
CORS(app)

# Konstanta Konfigurasi
BEST_K = 3
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATASET_PATH = os.path.join(BASE_DIR, "dataset_master.csv")
DATASET_ORIGINAL_PATH = os.path.join(BASE_DIR, "dataset_master_original.csv")

# Urutan 13 Fitur Wajib Persis
FEATURE_COLUMNS = [
    "IMT",
    "Usia",
    "Riwayat Keluarga",
    "Riwayat Payudara Sebelumnya",
    "Nyeri Payudara",
    "Benjolan pada Payudara",
    "Benjolan pada Ketiak",
    "Perubahan Bentuk dan Ukuran Payudara",
    "Keluarnya Cairan dari Puting",
    "Perubahan pada Puting",
    "Kelainan pada Kulit Payudara",
    "Status Lokalis",
    "Ukuran Tumor"
]
LABEL_COLUMN = "Stadium"

# Pemetaan alias key JSON yang diterima pada endpoint /prediksi
KEY_MAPPINGS = {
    "imt": ["imt", "nilai_imt", "nilaiimt", "bmi"],
    "usia": ["usia", "umur", "age"],
    "riwayat_keluarga": ["riwayat_keluarga", "riwayatkeluarga", "riwayat_keluarga_kanker", "riwayat keluarga"],
    "riwayat_payudara_sebelumnya": ["riwayat_payudara_sebelumnya", "riwayatpayudarasebelumnya", "riwayat_tumor_sebelumnya", "riwayat payudara sebelumnya"],
    "nyeri_payudara": ["nyeri_payudara", "nyeripayudara", "nyeri payudara"],
    "benjolan_payudara": ["benjolan_payudara", "benjolanpayudara", "benjolan_pada_payudara", "benjolan pada payudara"],
    "benjolan_ketiak": ["benjolan_ketiak", "benjolanketiak", "benjolan_pada_ketiak", "benjolan pada ketiak"],
    "perubahan_bentuk_ukuran": ["perubahan_bentuk_ukuran", "perubahanbentukukuran", "perubahan_bentuk_dan_ukuran_payudara", "perubahan bentuk dan ukuran payudara"],
    "cairan_puting": ["cairan_puting", "cairanputing", "keluarnya_cairan_dari_puting", "keluarnya cairan dari puting"],
    "perubahan_puting": ["perubahan_puting", "perubahanputing", "perubahan pada puting"],
    "kelainan_kulit": ["kelainan_kulit", "kelainankulit", "kelainan_pada_kulit_payudara", "kelainan pada kulit payudara"],
    "status_lokalis": ["status_lokalis", "statuslokalis", "status lokalis"],
    "ukuran_tumor": ["ukuran_tumor", "ukurantumor", "ukuran tumor"]
}

# Thread lock untuk sinkronisasi penulisan file dan training ulang
model_lock = threading.Lock()

# Model aktif dan scaler di memori
active_model = None
active_scaler = None
active_row_count = 0


def _norm(s):
    """Normalisasi teks string untuk pencocokan nilai kategorikal."""
    return str(s).strip().lower().replace(" ", "").replace("cm", "").replace("≤", "<=")


def encode_ya_tidak(val, field_name):
    """Ya = 1, Tidak = 0 (tidak peka huruf besar-kecil)."""
    if isinstance(val, bool):
        return 1 if val else 0
    if isinstance(val, (int, float)):
        if val in (1, 1.0):
            return 1
        if val in (0, 0.0):
            return 0
    s = str(val).strip().lower()
    if s in ("ya", "y", "1", "true"):
        return 1
    if s in ("tidak", "t", "0", "false"):
        return 0
    raise ValueError(f"Nilai untuk '{field_name}' tidak valid: '{val}'. Harus 'Ya' atau 'Tidak'.")


def encode_usia(val):
    """usia < 50 = 0, selain itu 1."""
    try:
        age = float(val)
    except (ValueError, TypeError):
        raise ValueError(f"Nilai usia tidak valid: '{val}'. Harus berupa angka.")
    if age < 0:
        raise ValueError(f"Nilai usia tidak valid: '{val}'. Tidak boleh bernilai negatif.")
    return 0 if age < 50 else 1


def encode_imt(val):
    """imt < 25 = 0, selain itu 1."""
    try:
        bmi = float(val)
    except (ValueError, TypeError):
        raise ValueError(f"Nilai IMT tidak valid: '{val}'. Harus berupa angka.")
    if bmi < 0:
        raise ValueError(f"Nilai IMT tidak valid: '{val}'. Tidak boleh bernilai negatif.")
    return 0 if bmi < 25 else 1


def encode_status_lokalis(val):
    """
    Status Lokalis:
    "unilateral" / "salahsatupayudara(unilateral)" / "0" = 0
    "bilateral" / "keduapayudara(bilateral)" / "1" = 1
    """
    norm = _norm(val)
    if norm in ("unilateral", "salahsatupayudara(unilateral)", "0"):
        return 0
    if norm in ("bilateral", "keduapayudara(bilateral)", "1"):
        return 1
    raise ValueError(
        f"Nilai status_lokalis tidak valid: '{val}'. "
        "Pilihan yang valid: 'Unilateral', 'Salah satu payudara (Unilateral)', 'Bilateral', 'Kedua payudara (Bilateral)'."
    )


def encode_ukuran_tumor(val):
    """
    Ukuran Tumor:
    "<=2" / "0" = 0
    ">2<=5" / "2-5" / ">2-<=5" / ">2sampai<=5" / "1" = 1
    ">5" / "2" = 2
    """
    norm = _norm(val)
    if norm in ("<=2", "0"):
        return 0
    if norm in (">2<=5", "2-5", ">2-<=5", ">2sampai<=5", "1"):
        return 1
    if norm in (">5", "2"):
        return 2
    raise ValueError(
        f"Nilai ukuran_tumor tidak valid: '{val}'. "
        "Pilihan yang valid: '<=2', '2-5' (atau '>2<=5'), '>5'."
    )


def ensure_trailing_newline(filepath):
    """Memastikan file diakhiri dengan newline agar penambahan baris baru tidak merusak baris sebelumnya."""
    if os.path.exists(filepath) and os.path.getsize(filepath) > 0:
        with open(filepath, "rb+") as f:
            f.seek(-1, os.SEEK_END)
            last_char = f.read(1)
            if last_char not in (b"\n", b"\r"):
                f.write(b"\n")


def train_model():
    """Membaca dataset_master.csv dan melatih MinMaxScaler dan KNN(k=3) di memori."""
    global active_model, active_scaler, active_row_count

    if not os.path.exists(DATASET_PATH):
        raise FileNotFoundError(f"File dataset {DATASET_PATH} tidak ditemukan.")

    df = pd.read_csv(DATASET_PATH)
    active_row_count = len(df)

    X = df[FEATURE_COLUMNS]
    y = df[LABEL_COLUMN]

    scaler = MinMaxScaler()
    X_scaled = scaler.fit_transform(X)

    knn = KNeighborsClassifier(n_neighbors=BEST_K)
    knn.fit(X_scaled, y)

    active_scaler = scaler
    active_model = knn

    logger.info(f"Model berhasil dilatih dari {DATASET_PATH}. Total data: {active_row_count} baris.")


def init_app():
    """Inisialisasi dataset cadangan dan model aktif saat startup."""
    # 1. Jika dataset_master_original.csv belum ada, salin dari dataset_master.csv
    if not os.path.exists(DATASET_ORIGINAL_PATH) and os.path.exists(DATASET_PATH):
        shutil.copy2(DATASET_PATH, DATASET_ORIGINAL_PATH)
        logger.info(f"Dataset cadangan dibuat: {DATASET_ORIGINAL_PATH}")

    # 2. Bangun model aktif dari dataset_master.csv
    train_model()


# Inisialisasi model saat modul dimuat
init_app()


@app.route("/health", methods=["GET"])
def health():
    """Pemeriksaan status server."""
    return jsonify({
        "status": "ok"
    }), 200


@app.route("/jumlah-data", methods=["GET"])
def get_jumlah_data():
    """Mengembalikan jumlah baris data di dataset_master.csv."""
    with model_lock:
        if os.path.exists(DATASET_PATH):
            df = pd.read_csv(DATASET_PATH)
            count = len(df)
        else:
            count = active_row_count

    return jsonify({
        "jumlah_data": count
    }), 200


@app.route("/prediksi", methods=["POST"])
def prediksi():
    """
    Menerima JSON data skrining, melakukan encoding, prediksi dengan model aktif,
    menambahkan data baru ke dataset_master.csv, dan melatih ulang model di memori.
    """
    if not request.is_json:
        return jsonify({
            "status": "error",
            "error": "Request body harus berupa JSON."
        }), 422

    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify({
            "status": "error",
            "error": "Payload JSON harus berupa object."
        }), 422

    # Ekstraksi field dengan dukungan alias nama key
    extracted_data = {}
    missing_fields = []

    for canonical_name, aliases in KEY_MAPPINGS.items():
        found = False
        for alias in aliases:
            if alias in data and data[alias] is not None:
                val = data[alias]
                if isinstance(val, str) and val.strip() == "":
                    continue
                extracted_data[canonical_name] = val
                found = True
                break
        if not found:
            missing_fields.append(canonical_name)

    if missing_fields:
        return jsonify({
            "status": "error",
            "error": f"Field berikut wajib diisi dan tidak boleh kosong: {', '.join(missing_fields)}",
            "missing_fields": missing_fields
        }), 422

    # Lakukan encoding sesuai aturan
    try:
        encoded_row = {
            "IMT": encode_imt(extracted_data["imt"]),
            "Usia": encode_usia(extracted_data["usia"]),
            "Riwayat Keluarga": encode_ya_tidak(extracted_data["riwayat_keluarga"], "riwayat_keluarga"),
            "Riwayat Payudara Sebelumnya": encode_ya_tidak(extracted_data["riwayat_payudara_sebelumnya"], "riwayat_payudara_sebelumnya"),
            "Nyeri Payudara": encode_ya_tidak(extracted_data["nyeri_payudara"], "nyeri_payudara"),
            "Benjolan pada Payudara": encode_ya_tidak(extracted_data["benjolan_payudara"], "benjolan_payudara"),
            "Benjolan pada Ketiak": encode_ya_tidak(extracted_data["benjolan_ketiak"], "benjolan_ketiak"),
            "Perubahan Bentuk dan Ukuran Payudara": encode_ya_tidak(extracted_data["perubahan_bentuk_ukuran"], "perubahan_bentuk_ukuran"),
            "Keluarnya Cairan dari Puting": encode_ya_tidak(extracted_data["cairan_puting"], "cairan_puting"),
            "Perubahan pada Puting": encode_ya_tidak(extracted_data["perubahan_puting"], "perubahan_puting"),
            "Kelainan pada Kulit Payudara": encode_ya_tidak(extracted_data["kelainan_kulit"], "kelainan_kulit"),
            "Status Lokalis": encode_status_lokalis(extracted_data["status_lokalis"]),
            "Ukuran Tumor": encode_ukuran_tumor(extracted_data["ukuran_tumor"])
        }
    except ValueError as e:
        return jsonify({
            "status": "error",
            "error": str(e)
        }), 422

    # Prediksi dan update dataset dengan perlindungan Threading Lock
    with model_lock:
        # Susun DataFrame 1 baris sesuai urutan 13 fitur
        input_values = [encoded_row[col] for col in FEATURE_COLUMNS]
        input_df = pd.DataFrame([input_values], columns=FEATURE_COLUMNS)

        # Transform dengan scaler aktif dan prediksi dengan model aktif
        X_scaled = active_scaler.transform(input_df)
        pred = int(active_model.predict(X_scaled)[0])
        hasil_text = "Stadium Awal" if pred == 0 else "Stadium Lanjut"

        # Simpan baris baru ke dataset_master.csv (13 fitur hasil encoding + Stadium)
        # JANGAN menyimpan data identitas (nama, nomor HP, email)
        new_row_df = input_df.copy()
        new_row_df[LABEL_COLUMN] = pred

        ensure_trailing_newline(DATASET_PATH)
        new_row_df.to_csv(DATASET_PATH, mode="a", header=False, index=False)

        # Bangun ulang model dari CSV terbaru
        train_model()

    return jsonify({
        "hasil_kode": pred,
        "hasil": hasil_text
    }), 200


@app.route("/reset-dataset", methods=["POST"])
def reset_dataset():
    """Mengembalikan dataset_master.csv dari dataset_master_original.csv dan melatih ulang model."""
    with model_lock:
        if not os.path.exists(DATASET_ORIGINAL_PATH):
            return jsonify({
                "status": "error",
                "error": f"File cadangan {DATASET_ORIGINAL_PATH} tidak ditemukan."
            }), 500

        shutil.copy2(DATASET_ORIGINAL_PATH, DATASET_PATH)
        train_model()
        count = active_row_count

    logger.info("Dataset berhasil di-reset ke kondisi awal 476 data.")
    return jsonify({
        "status": "success",
        "message": "Dataset berhasil dikembalikan ke dataset_master_original.csv dan model telah diperbarui.",
        "jumlah_data": count
    }), 200


# =====================================================================
# ENDPOINT SATUSEHAT SANDBOX (Memerlukan Firebase User Authentication)
# =====================================================================

@app.route("/satusehat/health", methods=["GET"])
@require_firebase_user
def satusehat_health():
    """
    Cek koneksi SATUSEHAT Sandbox dan perolehan access token OAuth2.
    Access token tidak pernah ditampilkan demi keamanan privasi.
    """
    try:
        client.get_token()
        return jsonify({
            "status": "ok",
            "message": "Koneksi SATUSEHAT Sandbox berhasil.",
            "env": "sandbox"
        }), 200
    except SatuSehatError as e:
        status_code = e.status_code if (e.status_code and 400 <= e.status_code < 600) else 500
        return jsonify({
            "status": "error",
            "message": f"Koneksi SATUSEHAT gagal: {e.message}",
            "env": "sandbox"
        }), status_code
    except Exception as e:
        logger.error("Error tidak terduga pada /satusehat/health: %s", e)
        return jsonify({
            "status": "error",
            "message": "Terjadi kesalahan internal pada server.",
            "env": "sandbox"
        }), 500


@app.route("/satusehat/sync-me", methods=["POST"])
@require_firebase_user
def satusehat_sync_me():
    """
    Sinkronisasi profil pasien yang sedang login dengan SATUSEHAT (Manual trigger).
    Ketentuan:
    - UID diambil dari Firebase ID Token yang telah diverifikasi (g.firebase_user).
    - Rate limit: minimal 60 detik per UID (mengembalikan HTTP 429 jika terlalu cepat).
    - Memanggil fungsi inti sync_patient(uid).
    - Mengembalikan HTTP status sesuai hasil:
      * 200 OK jika sudah terdaftar / sudah memiliki IHS
      * 201 Created jika berhasil didaftarkan via POST
      * 422 jika data identitas belum lengkap
      * 429 jika terkena rate limit
      * 5xx jika terjadi error sistem
    """
    user = getattr(g, "firebase_user", None)
    if not user or not user.get("uid"):
        return jsonify({
            "status": "error",
            "message": "Autentikasi Firebase diperlukan."
        }), 401

    uid = user["uid"]
    now = time.time()

    # Rate limiting 60 detik per UID
    with _sync_me_lock:
        last_time = _last_sync_me_time.get(uid, 0.0)
        if now - last_time < RATE_LIMIT_SYNC_ME_SECONDS:
            remaining = int(RATE_LIMIT_SYNC_ME_SECONDS - (now - last_time))
            return jsonify({
                "status": "error",
                "message": f"Terlalu banyak permintaan. Silakan tunggu {remaining} detik sebelum sinkronisasi ulang."
            }), 429

        _last_sync_me_time[uid] = now

    result = sync_patient(uid, allow_create=True)
    http_status = result.pop("http_status", 200)
    return jsonify(result), http_status

@app.route("/satusehat/patient", methods=["GET"])
@require_firebase_user
@require_admin_or_petugas
def satusehat_get_patient_by_nik():
    """
    Mencari data pasien SATUSEHAT berdasarkan 16 digit NIK.
    Hanya dapat diakses oleh role admin atau petugas.
    Respons: {found, ihs_number, nama, env: "sandbox"}.
    """
    nik = request.args.get("nik", "").strip()
    if not nik:
        return jsonify({
            "status": "error",
            "message": "Parameter 'nik' wajib disertakan."
        }), 422

    if not nik.isdigit() or len(nik) != 16:
        return jsonify({
            "status": "error",
            "message": "NIK tidak valid: harus berupa 16 digit angka numerik."
        }), 422

    try:
        result = client.get_patient_by_nik(nik)
        return jsonify(result), 200
    except SatuSehatError as e:
        status_code = e.status_code if (e.status_code and 400 <= e.status_code < 600) else 500
        return jsonify({
            "status": "error",
            "message": e.message
        }), status_code
    except Exception as e:
        logger.error("Error pada GET /satusehat/patient: %s", e)
        return jsonify({
            "status": "error",
            "message": "Terjadi kesalahan internal saat mencari pasien."
        }), 500


@app.route("/satusehat/patient/<ihs_number>", methods=["GET"])
@require_firebase_user
@require_admin_or_petugas
def satusehat_get_patient_by_id(ihs_number):
    """
    Mencari data pasien SATUSEHAT berdasarkan IHS Number.
    Hanya dapat diakses oleh role admin atau petugas.
    Respons: {found, ihs_number, nama, env: "sandbox"}.
    """
    ihs_clean = (ihs_number or "").strip()
    if not ihs_clean:
        return jsonify({
            "status": "error",
            "message": "IHS number tidak boleh kosong."
        }), 422

    try:
        result = client.get_patient_by_id(ihs_clean)
        return jsonify(result), 200
    except SatuSehatError as e:
        status_code = e.status_code if (e.status_code and 400 <= e.status_code < 600) else 500
        return jsonify({
            "status": "error",
            "message": e.message
        }), status_code
    except Exception as e:
        logger.error("Error pada GET /satusehat/patient/<ihs_number>: %s", e)
        return jsonify({
            "status": "error",
            "message": "Terjadi kesalahan internal saat mengambil data pasien."
        }), 500


@app.route("/satusehat/patient", methods=["POST"])
@require_firebase_user
@require_admin_or_petugas
def satusehat_create_patient():
    """
    Mendaftarkan pasien baru ke SATUSEHAT (idempotent).
    Hanya dapat diakses oleh role admin atau petugas.
    Validasi:
    - nik: 16 digit angka
    - nama: teks tidak kosong
    - tanggal_lahir: format YYYY-MM-DD
    - jenis_kelamin: 'male' atau 'female'
    """
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify({
            "status": "error",
            "message": "Body request harus berupa JSON yang valid."
        }), 422

    nik = str(data.get("nik", "")).strip()
    nama = str(data.get("nama", "")).strip()
    tanggal_lahir = str(data.get("tanggal_lahir", "")).strip()
    jenis_kelamin = str(data.get("jenis_kelamin", "")).strip().lower()

    # Validasi NIK
    if not nik or not nik.isdigit() or len(nik) != 16:
        return jsonify({
            "status": "error",
            "message": "Field 'nik' tidak valid: harus terdiri dari 16 digit angka numerik."
        }), 422

    # Validasi Nama
    if not nama:
        return jsonify({
            "status": "error",
            "message": "Field 'nama' wajib diisi dan tidak boleh kosong."
        }), 422

    # Validasi Tanggal Lahir (YYYY-MM-DD)
    try:
        datetime.strptime(tanggal_lahir, "%Y-%m-%d")
    except (ValueError, TypeError):
        return jsonify({
            "status": "error",
            "message": "Field 'tanggal_lahir' tidak valid: harus berformat YYYY-MM-DD (contoh: 1995-08-17)."
        }), 422

    # Validasi Jenis Kelamin ('male' atau 'female')
    if jenis_kelamin not in ("male", "female"):
        return jsonify({
            "status": "error",
            "message": "Field 'jenis_kelamin' tidak valid: harus bernilai 'male' atau 'female'."
        }), 422

    try:
        # Cek keberadaan pasien terlebih dahulu (Idempotent)
        existing = client.get_patient_by_nik(nik)
        if existing.get("found"):
            return jsonify({
                "status": "success",
                "message": "Pasien sudah terdaftar sebelumnya di SATUSEHAT (idempotent).",
                "ihs_number": existing.get("ihs_number"),
                "nama": existing.get("nama") or nama,
                "env": "sandbox"
            }), 200

        # Daftarkan pasien baru jika belum ditemukan
        created = client.create_patient(
            nik=nik,
            nama=nama,
            tanggal_lahir=tanggal_lahir,
            jenis_kelamin=jenis_kelamin
        )
        return jsonify(created), 201

    except SatuSehatError as e:
        status_code = e.status_code if (e.status_code and 400 <= e.status_code < 600) else 500
        return jsonify({
            "status": "error",
            "message": e.message
        }), status_code
    except Exception as e:
        logger.error("Error pada POST /satusehat/patient: %s", e)
        return jsonify({
            "status": "error",
            "message": "Terjadi kesalahan internal saat mendaftarkan pasien."
        }), 500


if __name__ == "__main__":
    start_satusehat_watcher(app)
    app.run(host="0.0.0.0", port=8000, debug=False)
