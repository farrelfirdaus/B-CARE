"""
satusehat_watcher.py
Pemantau otomatis (watcher) Firestore untuk sinkronisasi pasien SATUSEHAT Sandbox.

Ketentuan Konfigurasi:
- SATUSEHAT_AUTO_ENABLED: boolean (default 'false').
- SATUSEHAT_AUTO_SINCE: waktu ISO 8601 (wajib diisi jika auto enabled).
- SATUSEHAT_AUTO_DRYRUN: boolean (default 'true').
- Jika dry-run aktif: hanya deteksi akun yang memenuhi syarat, tidak memanggil SATUSEHAT atau Firestore.
- Thread-safe, pencegahan duplicate watcher, dan debounce 5 detik.
- Seluruh informasi retry dikelola di memori backend (Firestore hanya menyimpan ihsNumber).
"""

import os
import time
import logging
import threading
from datetime import datetime, timezone, timedelta
from typing import Optional, Dict, Any

from firebase_admin_client import get_firestore_client, is_firebase_admin_available
from satusehat_sync import sync_patient, validate_patient_data

logger = logging.getLogger(__name__)

# State pemantau & lock
_watcher_lock = threading.Lock()
_watcher_active = False
_watcher_subscription = None
_periodic_retry_thread = None
_stop_event = threading.Event()

# Debounce timers & In-memory Retry Queue
_debounce_lock = threading.Lock()
_debounce_timers: Dict[str, threading.Timer] = {}

_retry_lock = threading.Lock()
_retry_queue: Dict[str, Dict[str, Any]] = {}  # uid -> {attempts: int, next_retry: float, permanent: bool}

MAX_RETRIES = 5
RETRY_DELAY_SECONDS = 60
PERIODIC_CHECK_SECONDS = 600  # 10 menit
DEBOUNCE_DELAY_SECONDS = 5.0


def parse_iso_datetime(dt_str: Optional[str]) -> Optional[datetime]:
    """Mengonversi string ISO 8601 menjadi objek datetime UTC."""
    if not dt_str:
        return None
    try:
        cleaned = str(dt_str).strip()
        if not cleaned:
            return None
        dt = datetime.fromisoformat(cleaned.replace("Z", "+00:00"))
        if dt.tzinfo is None:
            # Jika naive, asumsikan UTC
            dt = dt.replace(tzinfo=timezone.utc)
        else:
            dt = dt.astimezone(timezone.utc)
        return dt
    except Exception as e:
        logger.warning("Format SATUSEHAT_AUTO_SINCE tidak valid: %s", e)
        return None

def _to_utc_datetime(value):
    """Mengubah nilai tanggal menjadi datetime UTC."""
    if value is None:
        return None

    if hasattr(value, "to_datetime"):
        value = value.to_datetime()

    if isinstance(value, datetime):
        if value.tzinfo is None:
            return value.replace(tzinfo=timezone.utc)
        return value.astimezone(timezone.utc)

    if isinstance(value, str):
        try:
            parsed = datetime.fromisoformat(
                value.strip().replace("Z", "+00:00")
            )
            if parsed.tzinfo is None:
                return parsed.replace(tzinfo=timezone.utc)
            return parsed.astimezone(timezone.utc)
        except ValueError:
            return None

    return None

def extract_created_at_utc(doc_data: Dict[str, Any]) -> Optional[datetime]:
    """Mengekstrak field createdAt dari data dokumen Firestore dan mengonversinya ke UTC datetime."""
    raw = doc_data.get("createdAt") or doc_data.get("created_at")
    if raw is None:
        return None

    if hasattr(raw, "to_datetime"):
        dt = raw.to_datetime()
        if dt.tzinfo is None:
            return dt.replace(tzinfo=timezone.utc)
        return dt.astimezone(timezone.utc)

    if isinstance(raw, datetime):
        if raw.tzinfo is None:
            return raw.replace(tzinfo=timezone.utc)
        return raw.astimezone(timezone.utc)

    if isinstance(raw, str):
        return parse_iso_datetime(raw)

    return None


def is_user_eligible(doc_data: Dict[str, Any], since_dt: datetime) -> bool:
    """
    Memeriksa apakah akun pengguna memenuhi kriteria pemantau:
    1. Role adalah 'user' atau dokumen tanpa role (bukan 'admin' atau 'petugas').
    2. createdAt >= SATUSEHAT_AUTO_SINCE.
    3. ihsNumber masih kosong/belum ada.
    """
    role = str(doc_data.get("role") or "user").strip().lower()
    if role in ("admin", "petugas"):
        return False

    ihs = str(doc_data.get("ihsNumber") or "").strip()
    if ihs:
        return False
        

    created_at = extract_created_at_utc(doc_data)

    updated_at = _to_utc_datetime(
        doc_data.get("updatedAt") or doc_data.get("updated_at")
    )

    activity_dates = [
        dt for dt in (created_at, updated_at)
        if dt is not None
    ]

    if not activity_dates:
        return False

    activity_at = max(activity_dates)

    if activity_at < since_dt:
        return False

    return True

def schedule_debounced_sync(uid: str, dry_run: bool) -> None:
    """Menjadwalkan sinkronisasi pasien dengan jeda 5 detik (debounce)."""
    with _debounce_lock:
        if uid in _debounce_timers:
            try:
                _debounce_timers[uid].cancel()
            except Exception:
                pass

        timer = threading.Timer(
            DEBOUNCE_DELAY_SECONDS,
            _process_patient_debounced,
            args=[uid, dry_run]
        )
        _debounce_timers[uid] = timer
        timer.daemon = True
        timer.start()


def _process_patient_debounced(uid: str, dry_run: bool) -> None:
    """
    Dieksekusi setelah jeda debounce 5 detik:
    Membaca data terbaru dari Firestore, validasi kelengkapan, dan panggil sinkronisasi.
    """
    with _debounce_lock:
        _debounce_timers.pop(uid, None)

    db = get_firestore_client()
    if db is None:
        return

    try:
        user_ref = db.collection("users").document(uid)
        snap = user_ref.get()
        if not snap.exists:
            return

        data = snap.to_dict() or {}
        # Cek jika ihsNumber sudah terisi
        if str(data.get("ihsNumber") or "").strip():
            return

        # Cek kelengkapan data sebelum memanggil SATUSEHAT
        raw_nik = data.get("nik")
        raw_tgl = data.get("tanggalLahir") or data.get("birthDate") or data.get("dob")
        raw_gender = data.get("jenisKelamin") or data.get("gender")

        # Cek juga subkoleksi data_pribadi/identitas
        try:
            ident_snap = user_ref.collection("data_pribadi").document("identitas").get()
            if ident_snap.exists:
                id_data = ident_snap.to_dict() or {}
                raw_nik = id_data.get("nik") or raw_nik
                raw_tgl = id_data.get("tanggalLahir") or id_data.get("birthDate") or raw_tgl
                raw_gender = id_data.get("jenisKelamin") or id_data.get("gender") or raw_gender
        except Exception:
            pass

        first_name = str(data.get("firstName") or "").strip()
        last_name = str(data.get("lastName") or "").strip()
        nama_pasien = f"{first_name} {last_name}".strip() or str(data.get("fullName") or data.get("name") or "").strip()

        is_valid, _, _ = validate_patient_data(raw_nik, nama_pasien, raw_tgl, raw_gender)
        if not is_valid:
            logger.info("[Watcher] Data pasien uid=%s belum lengkap, sinkronisasi ditunda.", uid)
            return

        if dry_run:
            logger.info(
                "[DRY-RUN] Akun memenuhi syarat sinkronisasi otomatis: uid=%s (tanpa panggilan API atau penulisan Firestore).",
                uid
            )
            return


        # Jalankan sinkronisasi dan izinkan POST jika pasien benar-benar belum terdaftar
        res = sync_patient(
            uid,
            firestore_db=db,
            allow_create=True
        )

        status = res.get("status")

        with _retry_lock:
            if status in ("success", "partial_success"):
                _retry_queue.pop(uid, None)
            elif status in ("data_belum_lengkap", "verification_required"):
                # Hentikan retry otomatis.
                # Perlu melengkapi data atau verifikasi identitas secara manual.
                _retry_queue[uid] = {"attempts": MAX_RETRIES, "permanent": True, "next_retry": 0}
            else:
                # Temporary failure
                current_attempts = _retry_queue.get(uid, {}).get("attempts", 0) + 1
                if current_attempts <= MAX_RETRIES:
                    _retry_queue[uid] = {
                        "attempts": current_attempts,
                        "permanent": False,
                        "next_retry": time.time() + RETRY_DELAY_SECONDS
                    }
                    logger.info("[Watcher] Menjadwalkan retry sinkronisasi uid=%s (percobaan %s/%s).", uid, current_attempts, MAX_RETRIES)
                else:
                    logger.warning("[Watcher] Batas maksimal %s retry tercapai untuk uid=%s. Menghentikan retry otomatis.", MAX_RETRIES, uid)
                    _retry_queue[uid] = {
                        "attempts": current_attempts,
                        "permanent": True,
                        "next_retry": 0
                    }

    except Exception as e:
        logger.error("[Watcher] Kesalahan saat memproses pasien uid=%s: %s", uid, type(e).__name__)


def _periodic_retry_worker(dry_run: bool) -> None:
    """Thread latar belakang untuk memeriksa antrean retry secara periodik setiap 10 menit."""
    while not _stop_event.is_set():
        try:
            time.sleep(10)  # Polling interval singkat untuk merespons next_retry
            now = time.time()
            uids_to_retry = []

            with _retry_lock:
                for uid, item in list(_retry_queue.items()):
                    if item.get("permanent"):
                        continue
                    if item.get("attempts", 0) <= MAX_RETRIES and now >= item.get("next_retry", 0):
                        uids_to_retry.append(uid)

            for uid in uids_to_retry:
                if _stop_event.is_set():
                    break
                schedule_debounced_sync(uid, dry_run)

        except Exception as e:
            logger.error("[Watcher] Kesalahan pada periodic retry worker: %s", type(e).__name__)


def start_satusehat_watcher(app=None) -> None:
    """
    Memulai watcher Firestore jika SATUSEHAT_AUTO_ENABLED=true.
    Garis pertahanan thread & singleton:
    - Tidak dijalankan saat TESTING=True.
    - Tidak dijalankan ganda saat Flask debug reloader aktif.
    - Tidak dijalankan jika Firebase Admin belum dikonfigurasi.
    """
    global _watcher_active, _watcher_subscription, _periodic_retry_thread

    # 1. Cek TESTING
    if app and app.config.get("TESTING"):
        logger.debug("[Watcher] Mode testing aktif, watcher dinonaktifkan.")
        return

    # 2. Cek Flask debug reloader (hanya jalankan pada worker utama)
    if os.environ.get("FLASK_ENV") == "development" and os.environ.get("WERKZEUG_RUN_MAIN") != "true":
        logger.debug("[Watcher] Proses induk Flask reloader dilewati.")
        return

    # 3. Cek SATUSEHAT_AUTO_ENABLED
    auto_enabled = os.getenv("SATUSEHAT_AUTO_ENABLED", "false").strip().lower() in ("true", "1", "yes")
    if not auto_enabled:
        logger.info("[Watcher] SATUSEHAT_AUTO_ENABLED bernilai false. Pemantau otomatis dinonaktifkan.")
        return

    # 4. Cek SATUSEHAT_AUTO_SINCE
    raw_since = os.getenv("SATUSEHAT_AUTO_SINCE", "").strip()
    since_dt = parse_iso_datetime(raw_since)
    if not since_dt:
        logger.warning(
            "[Watcher] SATUSEHAT_AUTO_SINCE tidak valid atau kosong ('%s'). Pemantau otomatis tidak dijalankan.",
            raw_since
        )
        return

    # 5. Cek ketersediaan Firebase Admin
    if not is_firebase_admin_available():
        logger.warning("[Watcher] Firebase Admin SDK belum tersedia. Pemantau otomatis tidak dapat dijalankan.")
        return

    # 6. Mode Dry Run
    dry_run = os.getenv("SATUSEHAT_AUTO_DRYRUN", "true").strip().lower() in ("true", "1", "yes")

    with _watcher_lock:
        if _watcher_active:
            logger.info("[Watcher] Pemantau otomatis sudah aktif berjalan.")
            return

        db = get_firestore_client()
        if db is None:
            return

        logger.info(
            "[Watcher] Memulai pemantau otomatis SATUSEHAT (since: %s, dry-run: %s)...",
            since_dt.isoformat(),
            dry_run
        )

        def on_snapshot_callback(col_snapshot, changes, read_time):
            """Callback saat ada snapshot perubahan koleksi users."""
            try:
                for change in changes:
                    doc = change.document
                    doc_data = doc.to_dict() or {}
                    uid = doc.id
                    if is_user_eligible(doc_data, since_dt):
                        schedule_debounced_sync(uid, dry_run)
            except Exception as ex:
                logger.error("[Watcher] Kesalahan pada callback snapshot: %s", type(ex).__name__)

        try:
            # Pasang listener on_snapshot pada koleksi users
            _watcher_subscription = db.collection("users").on_snapshot(on_snapshot_callback)
            _watcher_active = True

            # Jalankan worker retry periodik
            _stop_event.clear()
            _periodic_retry_thread = threading.Thread(
                target=_periodic_retry_worker,
                args=[dry_run],
                name="SatuSehatWatcherRetry",
                daemon=True
            )
            _periodic_retry_thread.start()

            logger.info("[Watcher] Pemantau otomatis SATUSEHAT berhasil diaktifkan.")

        except Exception as e:
            logger.error("[Watcher] Gagal memulai listener on_snapshot: %s", type(e).__name__)
            _watcher_active = False


def stop_satusehat_watcher() -> None:
    """Menghentikan watcher dan membatalkan seluruh timer/thread."""
    global _watcher_active, _watcher_subscription, _periodic_retry_thread

    with _watcher_lock:
        _stop_event.set()
        if _watcher_subscription:
            try:
                _watcher_subscription.unsubscribe()
            except Exception:
                pass
            _watcher_subscription = None

        with _debounce_lock:
            for timer in _debounce_timers.values():
                try:
                    timer.cancel()
                except Exception:
                    pass
            _debounce_timers.clear()

        with _retry_lock:
            _retry_queue.clear()

        _watcher_active = False
        logger.info("[Watcher] Pemantau otomatis SATUSEHAT telah dihentikan.")
