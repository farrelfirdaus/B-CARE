"""
firebase_admin_client.py
Modul inisialisasi Firebase Admin SDK secara lazy dan thread-safe untuk B-CARE backend.

Fitur:
1. Inisialisasi Firebase Admin menggunakan credentials.Certificate().
2. Mengambil path file dari variabel lingkungan FIREBASE_SERVICE_ACCOUNT_PATH.
3. Thread-safe lazy initialization (hanya inisialisasi 1 kali).
4. Penanganan graceful jika path kosong, file tidak ditemukan, atau kredensial tidak valid
   sehingga fitur KNN dan endpoint backend lainnya tetap berjalan normal.
5. Tidak pernah mencetak isi kredensial atau rahasia ke log.
"""

import os
import logging
import threading
from typing import Optional
from dotenv import load_dotenv

logger = logging.getLogger(__name__)

# Memuat konfigurasi lingkungan
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
ENV_PATH = os.path.join(BASE_DIR, ".env")
if os.path.exists(ENV_PATH):
    load_dotenv(ENV_PATH)
else:
    load_dotenv()

_firebase_lock = threading.Lock()
_firebase_initialized = False
_firestore_client = None
_firebase_app = None


def _resolve_service_account_path(raw_path: str) -> str:
    """Mengonversi path relatif ke path absolut berdasarkan backend atau root."""
    if os.path.isabs(raw_path):
        return raw_path
    # Cek relatif terhadap folder backend
    candidate_backend = os.path.join(BASE_DIR, raw_path)
    if os.path.exists(candidate_backend):
        return candidate_backend
    # Cek relatif terhadap root C:\B-CARE
    candidate_root = os.path.join(os.path.dirname(BASE_DIR), raw_path)
    if os.path.exists(candidate_root):
        return candidate_root
    return candidate_backend


def get_firestore_client():
    """
    Mengambil client Firestore dari Firebase Admin SDK dengan lazy initialization.
    Mengembalikan None jika Firebase Admin SDK belum terkonfigurasi atau gagal diinisialisasi.
    """
    global _firebase_initialized, _firestore_client, _firebase_app

    if _firebase_initialized:
        return _firestore_client

    with _firebase_lock:
        if _firebase_initialized:
            return _firestore_client

        service_account_path = os.getenv("FIREBASE_SERVICE_ACCOUNT_PATH", "").strip()
        if not service_account_path:
            logger.warning(
                "FIREBASE_SERVICE_ACCOUNT_PATH belum diatur di .env. "
                "Fitur sinkronisasi otomatis SATUSEHAT dinonaktifkan."
            )
            _firebase_initialized = True
            _firestore_client = None
            return None

        resolved_path = _resolve_service_account_path(service_account_path)
        if not os.path.exists(resolved_path):
            logger.warning(
                "File Firebase Service Account tidak ditemukan pada path yang ditentukan. "
                "Fitur sinkronisasi otomatis dinonaktifkan."
            )
            _firebase_initialized = True
            _firestore_client = None
            return None

        try:
            import firebase_admin
            from firebase_admin import credentials, firestore

            if not firebase_admin._apps:
                cred = credentials.Certificate(resolved_path)
                _firebase_app = firebase_admin.initialize_app(cred)
                logger.info("Firebase Admin SDK berhasil diinisialisasi.")
            else:
                _firebase_app = firebase_admin.get_app()

            _firestore_client = firestore.client()
            _firebase_initialized = True
            return _firestore_client

        except Exception as e:
            logger.warning(
                "Gagal menginisialisasi Firebase Admin SDK: %s. "
                "Fitur otomatis dinonaktifkan, server tetap berjalan normal.",
                type(e).__name__
            )
            _firebase_initialized = True
            _firestore_client = None
            return None


def is_firebase_admin_available() -> bool:
    """Mengecek apakah client Firestore Firebase Admin aktif dan dapat digunakan."""
    client = get_firestore_client()
    return client is not None


def reset_firebase_admin_client() -> None:
    """Mereset state client Firebase Admin (digunakan khusus untuk unit test)."""
    global _firebase_initialized, _firestore_client, _firebase_app
    with _firebase_lock:
        _firebase_initialized = False
        _firestore_client = None
        _firebase_app = None
