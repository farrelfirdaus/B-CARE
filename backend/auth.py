"""
auth.py
Middleware autentikasi Firebase ID Token menggunakan google-auth untuk B-CARE backend.
"""

import os
import logging
from functools import wraps
from flask import request, jsonify, g
from google.oauth2 import id_token
from google.auth.transport import requests as google_requests
from dotenv import load_dotenv
from firebase_admin_client import get_firestore_client
from firebase_admin import auth as firebase_auth

logger = logging.getLogger(__name__)

# Memuat konfigurasi lingkungan
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
ENV_PATH = os.path.join(BASE_DIR, ".env")
if os.path.exists(ENV_PATH):
    load_dotenv(ENV_PATH)
else:
    load_dotenv()

def require_firebase_user(f):
    """
    Memverifikasi Firebase ID Token dari header Authorization.
    """
    @wraps(f)
    def decorated_function(*args, **kwargs):
        auth_header = request.headers.get("Authorization", "").strip()

        if not auth_header:
            return jsonify({
                "status": "error",
                "message": "Header Authorization diperlukan."
            }), 401

        parts = auth_header.split(" ", 1)

        if (
            len(parts) != 2
            or parts[0].lower() != "bearer"
            or not parts[1].strip()
        ):
            return jsonify({
                "status": "error",
                "message": "Format Authorization tidak valid."
            }), 401

        token = parts[1].strip()


        try:
            # Inisialisasi Firebase Admin SDK terlebih dahulu.
            db = get_firestore_client()

            if db is None:
                logger.error(
                    "Firebase Admin SDK belum tersedia untuk verifikasi token."
                )
                return jsonify({
                    "status": "error",
                    "message": "Firebase Admin SDK belum berhasil diinisialisasi."
                }), 503

            # Verifikasi Firebase ID Token.
            decoded_token = firebase_auth.verify_id_token(token)

            # Simpan identitas pengguna.
            g.firebase_user = decoded_token

        except Exception as e:
            logger.warning(
                "Verifikasi Firebase ID Token gagal. Tipe: %s | Penyebab: %s",
                type(e).__name__,
                str(e)
            )

            return jsonify({
                "status": "error",
                "message": "Firebase ID Token tidak valid atau kedaluwarsa."
            }), 401

        return f(*args, **kwargs)

    return decorated_function

def require_admin_or_petugas(f):
    """
    Membatasi akses endpoint hanya untuk role admin atau petugas.
    Role diperiksa melalui dokumen Firestore users/{uid}.
    """
    @wraps(f)
    def decorated_function(*args, **kwargs):
        user = getattr(g, "firebase_user", None)

        if not user or not user.get("uid"):
            return jsonify({
                "status": "error",
                "message": "Autentikasi diperlukan sebelum pemeriksaan otorisasi."
            }), 401

        uid = user["uid"]
        db = get_firestore_client()

        if db is None:
            logger.warning(
                "Firebase Admin SDK belum tersedia untuk pemeriksaan role."
            )
            return jsonify({
                "status": "error",
                "message": "Firebase Admin SDK belum dikonfigurasi."
            }), 503

        try:
            doc_snap = db.collection("users").document(uid).get()

            if not doc_snap.exists:
                return jsonify({
                    "status": "error",
                    "message": "Profil pengguna tidak ditemukan."
                }), 403

            user_data = doc_snap.to_dict() or {}
            role = str(user_data.get("role") or "").strip().lower()

            if role not in ("admin", "petugas"):
                return jsonify({
                    "status": "error",
                    "message": "Endpoint hanya dapat diakses admin atau petugas."
                }), 403

            g.user_role = role

        except Exception as e:
            logger.error(
                "Gagal memeriksa role pengguna: %s",
                type(e).__name__
            )
            return jsonify({
                "status": "error",
                "message": "Gagal memverifikasi hak akses pengguna."
            }), 403

        return f(*args, **kwargs)

    return decorated_function
