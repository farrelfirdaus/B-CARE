"""
satusehat_sync.py
Fungsi inti sinkronisasi pasien B-CARE dengan SATUSEHAT Sandbox.

Ketentuan Utama:
1. Satu-satunya field yang disimpan/diperbarui ke Firebase adalah: `ihsNumber`.
   JANGAN menyimpan status sinkronisasi, pesan error, waktu sinkronisasi, jumlah percobaan,
   atau informasi proses lainnya ke Firebase.
2. Seluruh status proses dikembalikan melalui respons dan ditampilkan di log/PowerShell.
3. Alur GET & POST:
   - WAJIB melakukan GET by NIK terlebih dahulu.
   - Jika sudah ditemukan: jangan POST ulang, simpan IHS Number, return HTTP 200.
   - Jika belum ditemukan: lakukan POST, ambil IHS Number, simpan IHS Number, return HTTP 201.
   - Jika terjadi gangguan API (timeout/5xx/401/403/dll): JANGAN anggap sebagai 'tidak ditemukan'
     dan JANGAN melakukan POST.
4. Idempotensi: Jika `ihsNumber` sudah ada di Firestore, jangan panggil GET/POST kembali.
5. Thread-safe per UID untuk mencegah dua proses sinkronisasi bersamaan pada pasien yang sama.
6. Kepatuhan privasi data: Client Secret, Access Token, NIK, dan nama pasien TIDAK PERNAH dicetak ke log.
"""

import os
import re
import logging
import threading
from datetime import datetime, date, timezone, timedelta
from typing import Optional, Dict, Any, Tuple
from address_mapper import map_address
from firebase_admin_client import get_firestore_client
from satusehat_client import client as default_satusehat_client, SatuSehatError

logger = logging.getLogger(__name__)

# Kunci sinkronisasi per UID (thread-safe)
_uid_locks_mutex = threading.Lock()
_uid_locks: Dict[str, threading.Lock] = {}


def get_uid_lock(uid: str) -> threading.Lock:
    """Mengambil atau membuat threading.Lock khusus per UID."""
    with _uid_locks_mutex:
        if uid not in _uid_locks:
            _uid_locks[uid] = threading.Lock()
        return _uid_locks[uid]

def map_gender(raw_gender: Any) -> Optional[str]:
    """
    Memetakan jenis kelamin menjadi 'male' atau 'female' tanpa membedakan huruf besar/kecil.
    Normalisasi spasi dan huruf sebelum pemetaan:
    - perempuan, female -> female
    - laki-laki, laki laki, male -> male
    """
    if raw_gender is None:
        return None
    s = str(raw_gender).strip().lower()
    s_clean = s.replace("-", " ").strip()
    s_nospace = s.replace("-", "").replace(" ", "").strip()

    if s in ("female", "perempuan") or s_clean in ("perempuan", "wanita") or s_nospace in ("female", "perempuan", "wanita", "p", "f"):
        return "female"
    if s in ("male", "laki-laki", "laki laki") or s_clean in ("laki laki", "pria") or s_nospace in ("male", "lakilaki", "pria", "l", "m"):
        return "male"

    return None

def format_birth_date(raw_date: Any) -> Optional[str]:
    """
    Mengonversi tanggal lahir ke format YYYY-MM-DD untuk SATUSEHAT.
    Ketentuan:
    - Jika Firestore Timestamp atau Python datetime: konversi ke zona waktu Asia/Jakarta (UTC+7).
    - Ambil tanggal kalender setelah konversi.
    - Jangan menambahkan 7 jam secara membabi buta jika data sudah berupa tanggal tanpa zona waktu.
    - Jika data berupa string YYYY-MM-DD, pertahankan tanggalnya.
    - Memastikan tanggal lahir tidak bergeser satu hari.
    """
    if raw_date is None:
        return None

    # 1. Jika string
    if isinstance(raw_date, str):
        cleaned = raw_date.strip()
        if not cleaned:
            return None
        # Format string YYYY-MM-DD langsung
        if len(cleaned) == 10 and cleaned[4] == "-" and cleaned[7] == "-":
            try:
                datetime.strptime(cleaned, "%Y-%m-%d")
                return cleaned
            except ValueError:
                pass
        # ISO format string dengan timezone atau waktu (mis. 2001-04-20T00:00:00Z)
        try:
            dt = datetime.fromisoformat(cleaned.replace("Z", "+00:00"))
            if dt.tzinfo is not None:
                tz_jakarta = timezone(timedelta(hours=7))
                dt = dt.astimezone(tz_jakarta)
            return dt.strftime("%Y-%m-%d")
        except Exception:
            return None

    # 2. Jika Firestore Timestamp (memiliki fungsi to_datetime)
    if hasattr(raw_date, "to_datetime"):
        try:
            dt = raw_date.to_datetime()
            tz_jakarta = timezone(timedelta(hours=7))
            if dt.tzinfo is not None:
                dt_jakarta = dt.astimezone(tz_jakarta)
            else:
                dt_jakarta = dt.replace(tzinfo=timezone.utc).astimezone(tz_jakarta)
            return dt_jakarta.strftime("%Y-%m-%d")
        except Exception:
            return None

    # 3. Jika Python datetime
    if isinstance(raw_date, datetime):
        if raw_date.tzinfo is None:
            # Naive datetime: jika jam 00:00:00, anggap murni tanggal tanpa zona waktu
            if raw_date.hour == 0 and raw_date.minute == 0 and raw_date.second == 0:
                return raw_date.strftime("%Y-%m-%d")
            # Jika ada komponen jam, konversi sebagai UTC ke Asia/Jakarta
            tz_jakarta = timezone(timedelta(hours=7))
            dt_jakarta = raw_date.replace(tzinfo=timezone.utc).astimezone(tz_jakarta)
            return dt_jakarta.strftime("%Y-%m-%d")
        else:
            tz_jakarta = timezone(timedelta(hours=7))
            dt_jakarta = raw_date.astimezone(tz_jakarta)
            return dt_jakarta.strftime("%Y-%m-%d")

    # 4. Jika Python date murni
    if isinstance(raw_date, date):
        return raw_date.strftime("%Y-%m-%d")

    return None


def validate_patient_data(
    nik: Optional[str],
    nama: Optional[str],
    tanggal_lahir: Any,
    jenis_kelamin: Any
) -> Tuple[bool, str, Dict[str, str]]:
    """
    Memvalidasi kelengkapan data pasien sebelum menghubungi SATUSEHAT.
    Validasi:
    - NIK: tepat 16 digit angka.
    - Nama: tidak boleh kosong.
    - Tanggal lahir: harus valid YYYY-MM-DD.
    - Jenis kelamin: dapat dipetakan menjadi 'male' atau 'female'.

    Catatan Privasi: Pesan error TIDAK memuat nilai NIK atau nama pasien.
    """
    clean_nik = str(nik or "").strip()
    if not clean_nik or not clean_nik.isdigit() or len(clean_nik) != 16:
        return False, "NIK tidak valid: harus terdiri dari tepat 16 digit angka.", {}

    clean_name = str(nama or "").strip()
    if not clean_name:
        return False, "Nama pasien tidak boleh kosong.", {}

    birth_date_str = format_birth_date(tanggal_lahir)
    if not birth_date_str:
        return False, "Tanggal lahir tidak valid: gunakan format YYYY-MM-DD.", {}

    gender_mapped = map_gender(jenis_kelamin)
    if not gender_mapped:
        return False, "Jenis kelamin tidak valid: harus perempuan/female atau laki-laki/male.", {}

    return True, "Data lengkap", {
        "nik": clean_nik,
        "nama": clean_name,
        "tanggal_lahir": birth_date_str,
        "jenis_kelamin": gender_mapped
    }


def sync_patient(
    uid: str,
    firestore_db=None,
    satusehat_client_instance=None,
    allow_create: bool = False
) -> Dict[str, Any]:
    """
    Fungsi inti sinkronisasi pasien dengan SATUSEHAT.

    Alur:
    1. Periksa dokumen users/{uid}. Jika tidak ada, return 404.
    2. Cek apakah field `ihsNumber` sudah ada. Jika ada, return sukses (idempotent) tanpa GET/POST.
    3. Ambil data identitas: utamakan subkoleksi users/{uid}/data_pribadi/identitas,
       fallback ke dokumen utama users/{uid}.
    4. Validasi kelengkapan data pasien. Jika belum lengkap, return data_belum_lengkap (422)
       tanpa memanggil SATUSEHAT dan tanpa mengubah Firebase.
    5. Panggil GET SATUSEHAT berdasarkan NIK:
       - Pastikan NIK pada hasil pencarian benar-benar cocok.
       - Jika ditemukan: simpan HANYA `ihsNumber` ke users/{uid}, return 200 OK.
       - Jika gangguan API / error: return error, JANGAN lanjutkan ke POST.
    6. Jika dipastikan tidak ditemukan (200 OK total 0):
       - Panggil POST SATUSEHAT.
       - Jika berhasil: simpan HANYA `ihsNumber` ke users/{uid}, return 201 Created.
    7. Jika penyimpanan ke Firebase gagal: laporkan bahwa IHS diperoleh tetapi Firebase gagal.
    """
    uid_clean = str(uid or "").strip()
    if not uid_clean:
        return {
            "status": "error",
            "message": "UID pengguna tidak boleh kosong.",
            "ihs_number": None,
            "source": None,
            "http_status": 400
        }

    # Kunci per UID untuk mencegah dua proses sinkronisasi bersamaan
    lock = get_uid_lock(uid_clean)
    with lock:
        db = firestore_db or get_firestore_client()
        if db is None:
            logger.warning("Firebase Admin SDK belum tersedia untuk sinkronisasi uid=%s.", uid_clean)
            return {
                "status": "error",
                "message": "Firebase Admin SDK belum dikonfigurasi pada server.",
                "ihs_number": None,
                "source": None,
                "http_status": 503
            }

        client = satusehat_client_instance or default_satusehat_client

        # -------------------------------------------------------------
        # A. Membaca data pengguna dari Firestore
        # -------------------------------------------------------------
        try:
            user_ref = db.collection("users").document(uid_clean)
            user_snap = user_ref.get()
        except Exception as e:
            logger.error("Gagal membaca dokumen users/%s: %s", uid_clean, type(e).__name__)
            return {
                "status": "error",
                "message": "Gagal membaca data profil pengguna dari Firestore.",
                "ihs_number": None,
                "source": None,
                "http_status": 500
            }

        if not user_snap.exists:
            logger.info("Dokumen pengguna users/%s tidak ditemukan.", uid_clean)
            return {
                "status": "error",
                "message": "Dokumen pengguna tidak ditemukan di Firestore.",
                "ihs_number": None,
                "source": None,
                "http_status": 404
            }

        user_data = user_snap.to_dict() or {}

        # Cek Idempotensi: Apakah ihsNumber sudah tersimpan di users/{uid}?
        existing_ihs = str(user_data.get("ihsNumber") or "").strip()
        if existing_ihs:
            logger.info("Pasien uid=%s sudah memiliki ihsNumber di Firebase. Sinkronisasi dilewati.", uid_clean)
            return {
                "status": "success",
                "message": "Pasien sudah memiliki IHS Number di Firebase.",
                "ihs_number": existing_ihs,
                "source": "CACHE",
                "http_status": 200
            }

        # Periksa apakah ada subkoleksi data_pribadi/identitas
        identitas_data = {}
        try:
            identitas_ref = user_ref.collection("data_pribadi").document("identitas")
            identitas_snap = identitas_ref.get()
            if identitas_snap.exists:
                identitas_data = identitas_snap.to_dict() or {}
        except Exception as e:
            logger.debug("Tidak dapat membaca data_pribadi/identitas untuk uid=%s: %s", uid_clean, e)

        # Prioritaskan NIK, tanggalLahir, jenisKelamin dari identitas_data
        raw_nik = identitas_data.get("nik") or user_data.get("nik")
        raw_tgl_lahir = (
            identitas_data.get("tanggalLahir")
            or identitas_data.get("birthDate")
            or identitas_data.get("dob")
            or user_data.get("tanggalLahir")
            or user_data.get("birthDate")
            or user_data.get("dob")
        )
        raw_gender = (
            identitas_data.get("jenisKelamin")
            or identitas_data.get("gender")
            or user_data.get("jenisKelamin")
            or user_data.get("gender")
        )

        raw_alamat = (
            identitas_data.get("alamat")
            or identitas_data.get("address")
            or user_data.get("alamat")
            or user_data.get("address")
            or ""
            )

        # Gabungkan firstName dan lastName menjadi nama lengkap
        first_name = str(user_data.get("firstName") or "").strip()
        last_name = str(user_data.get("lastName") or "").strip()
        if first_name or last_name:
            nama_pasien = f"{first_name} {last_name}".strip()
        else:
            nama_pasien = str(user_data.get("fullName") or user_data.get("name") or "").strip()

        # -------------------------------------------------------------
        # B. Validasi data pasien
        # -------------------------------------------------------------
        is_valid, val_msg, valid_payload = validate_patient_data(
            nik=raw_nik,
            nama=nama_pasien,
            tanggal_lahir=raw_tgl_lahir,
            jenis_kelamin=raw_gender
        )

        if not is_valid:
            logger.info("Data identitas pasien uid=%s belum lengkap: %s", uid_clean, val_msg)
            return {
                "status": "data_belum_lengkap",
                "message": f"Data identitas belum lengkap untuk sinkronisasi SATUSEHAT: {val_msg}",
                "ihs_number": None,
                "source": None,
                "http_status": 422
            }

        nik_val = valid_payload["nik"]
        nama_val = valid_payload["nama"]
        tgl_val = valid_payload["tanggal_lahir"]
        gender_val = valid_payload["jenis_kelamin"]

        # -------------------------------------------------------------
        # C. GET SATUSEHAT terlebih dahulu berdasarkan NIK
        # -------------------------------------------------------------
        logger.info("Melakukan pengecekan GET Patient ke SATUSEHAT untuk uid=%s...", uid_clean)
        try:
            get_result = client.get_patient_by_nik(nik_val)
        except SatuSehatError as sse:
            logger.warning(
                "GET Patient SATUSEHAT gagal untuk uid=%s dengan HTTP %s.",
                uid_clean,
                sse.status_code
                )
            return {
                "status": "error",
                "message": f"Gangguan komunikasi SATUSEHAT saat pencarian pasien: {sse.message}",
                "ihs_number": None,
                "source": None,
                "http_status": sse.status_code if sse.status_code and 400 <= sse.status_code < 600 else 502
            }
        except Exception as e:
            logger.error("Error tak terduga saat GET SATUSEHAT untuk uid=%s: %s", uid_clean, type(e).__name__)
            return {
                "status": "error",
                "message": "Terjadi kesalahan internal saat menghubungi SATUSEHAT.",
                "ihs_number": None,
                "source": None,
                "http_status": 500
            }

        # Periksa apakah hasil GET dapat diverifikasi
        if get_result.get("verification_required"):
            logger.warning(
                "Identitas pasien belum dapat diverifikasi untuk uid=%s.",
                uid_clean
            )
            return {
                "status": "verification_required",
                "message": "Hasil pencarian SATUSEHAT belum dapat diverifikasi. POST dibatalkan.",
                "ihs_number": None,
                "source": "GET",
                "http_status": 409
            }

        # Pastikan pembuatan pasien baru diizinkan
        if not get_result.get("found") and not allow_create:
            return {
                "status": "not_found",
                "message": "Pasien tidak ditemukan dan pembuatan pasien baru tidak diizinkan.",
                "ihs_number": None,
                "source": "GET",
                "http_status": 404
            }

        # -------------------------------------------------------------
        # D. Skenario 1: Pasien SUDAH ditemukan melalui GET
        # -------------------------------------------------------------
        if get_result.get("found"):
            ihs_number = get_result.get("ihs_number")
            if not ihs_number:
                logger.error("GET SATUSEHAT menyatakan ditemukan namun IHS Number kosong untuk uid=%s.", uid_clean)
                return {
                    "status": "error",
                    "message": "IHS Number tidak ditemukan pada respons SATUSEHAT.",
                    "ihs_number": None,
                    "source": "GET",
                    "http_status": 502
                }

            logger.info("Pasien ditemukan via GET di SATUSEHAT (uid=%s). Menyimpan HANYA ihsNumber ke Firebase.", uid_clean)
            saved = _save_ihs_to_firebase(user_ref, ihs_number, uid_clean)
            if not saved:
                return {
                    "status": "partial_success",
                    "message": "IHS Number berhasil diperoleh dari SATUSEHAT tetapi gagal disimpan ke Firebase.",
                    "ihs_number": ihs_number,
                    "source": "GET",
                    "http_status": 500
                }

            return {
                "status": "success",
                "message": "Pasien sudah terdaftar di SATUSEHAT.",
                "ihs_number": ihs_number,
                "source": "GET",
                "http_status": 200
            }

        # -------------------------------------------------------------
        # E. Skenario 2: Pasien BELUM ditemukan -> Lakukan POST Patient
        # -------------------------------------------------------------

        if not str(raw_alamat).strip():
            return {
                "status": "data_belum_lengkap",
                "message": "Alamat pasien belum diisi.",
                "ihs_number": None,
                "source": None,
                "http_status": 422
            }

        # Petakan alamat menggunakan database kode wilayah
        try:
            alamat_mapped = map_address(str(raw_alamat).strip())
        except Exception as e:
            logger.error(
                "Gagal memproses alamat pasien uid=%s: %s",
                uid_clean,
                type(e).__name__
            )
            return {
                "status": "error",
                "message": "Gagal memproses referensi alamat.",
                "ihs_number": None,
                "source": "ADDRESS",
                "http_status": 500
            }

        if not alamat_mapped:
            return {
                "status": "data_belum_lengkap",
                "message": (
                    "Alamat belum dapat dicocokkan dengan database "
                    "wilayah. Mohon perjelas alamat pengguna."
                ),
                "ihs_number": None,
                "source": "ADDRESS",
                "http_status": 422
            }

        # Kirim data pasien dan hasil pemetaan ke SATUSEHAT
        alamat_mapped["line"] = str(raw_alamat).strip()

        logger.info(
            "Pasien belum terdaftar di SATUSEHAT "
            "(uid=%s). Mendaftarkan via POST Patient...",
            uid_clean
        )

        try:
            post_result = client.create_patient(
                nik=nik_val,
                nama=nama_val,
                tanggal_lahir=tgl_val,
                jenis_kelamin=gender_val,
                alamat_data=alamat_mapped
            )

        except SatuSehatError as sse:
            # Jika POST menghasilkan indikasi duplikasi/konflik, lakukan cek ulang GET secara aman
            if sse.status_code in (409, 422):
                logger.info("POST SATUSEHAT mengindikasikan duplikasi (uid=%s). Mencoba GET ulang...", uid_clean)
                try:
                    re_get = client.get_patient_by_nik(nik_val)
                    if re_get.get("found") and re_get.get("ihs_number"):
                        re_ihs = re_get["ihs_number"]
                        saved = _save_ihs_to_firebase(user_ref, re_ihs, uid_clean)
                        if not saved:
                            return {
                                "status": "partial_success",
                                "message": "IHS Number berhasil diperoleh dari SATUSEHAT tetapi gagal disimpan ke Firebase.",
                                "ihs_number": re_ihs,
                                "source": "GET",
                                "http_status": 500
                            }
                        return {
                            "status": "success",
                            "message": "Pasien sudah terdaftar di SATUSEHAT.",
                            "ihs_number": re_ihs,
                            "source": "GET",
                            "http_status": 200
                        }
                except Exception:
                    pass

            logger.warning(
                "POST Patient SATUSEHAT gagal untuk uid=%s dengan HTTP %s.",
                uid_clean,
                sse.status_code
                )
            return {
                "status": "error",
                "message": f"Gagal mendaftarkan pasien ke SATUSEHAT: {sse.message}",
                "ihs_number": None,
                "source": "POST",
                "http_status": sse.status_code if sse.status_code and 400 <= sse.status_code < 600 else 502
            }
        except Exception as e:
            logger.error("Error tak terduga saat POST SATUSEHAT untuk uid=%s: %s", uid_clean, type(e).__name__)
            return {
                "status": "error",
                "message": "Terjadi kesalahan internal saat mendaftarkan pasien ke SATUSEHAT.",
                "ihs_number": None,
                "source": "POST",
                "http_status": 500
            }

        ihs_number = post_result.get("ihs_number")
        if not ihs_number:
            logger.error("POST SATUSEHAT berhasil namun id/ihs_number kosong untuk uid=%s.", uid_clean)
            return {
                "status": "error",
                "message": "Respons pendaftaran SATUSEHAT tidak memuat IHS Number.",
                "ihs_number": None,
                "source": "POST",
                "http_status": 502
            }

        logger.info("Pasien berhasil didaftarkan via POST (uid=%s). Menyimpan HANYA ihsNumber ke Firebase.", uid_clean)
        saved = _save_ihs_to_firebase(user_ref, ihs_number, uid_clean)
        if not saved:
            return {
                "status": "partial_success",
                "message": "Pasien berhasil didaftarkan ke SATUSEHAT tetapi gagal disimpan ke Firebase.",
                "ihs_number": ihs_number,
                "source": "POST",
                "http_status": 500
            }

        return {
            "status": "success",
            "message": "Pasien berhasil didaftarkan ke SATUSEHAT.",
            "ihs_number": ihs_number,
            "source": "POST",
            "http_status": 201
        }


def _save_ihs_to_firebase(user_ref, ihs_number: str, uid: str) -> bool:
    """
    Menyimpan HANYA field ihsNumber ke dokumen users/{uid}.
    Ketentuan Ketat:
    - Hanya memperbarui dokumen yang sudah ada (user_ref.update).
    - Tidak membuat koleksi satusehat_pasien.
    - Tidak membuat subkoleksi sync.
    - Tidak menyimpan status, error, waktu sync, atau retry count ke Firebase.
    """
    try:
        user_ref.update({"ihsNumber": str(ihs_number).strip()})
        return True
    except Exception as e:
        logger.error("Gagal menyimpan ihsNumber ke Firestore users/%s: %s", uid, type(e).__name__)
        return False
