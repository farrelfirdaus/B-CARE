"""
test_satusehat.py
Unit test komprehensif integrasi SATUSEHAT Sandbox & Firebase Admin untuk B-CARE backend.
Seluruh panggilan eksternal (SATUSEHAT HTTP & Firestore) menggunakan mock.

Mencakup 24 kondisi pengujian:
1. Pasien sudah ditemukan via GET -> tidak POST -> IHS tersimpan -> HTTP 200.
2. Pasien belum ditemukan -> POST berhasil -> IHS tersimpan -> HTTP 201.
3. GET timeout -> tidak melakukan POST.
4. GET HTTP error -> tidak menganggap pasien tidak ditemukan.
5. POST gagal -> IHS lama tidak berubah.
6. Penyimpanan Firebase gagal -> proses tidak dianggap sepenuhnya berhasil.
7. Data pasien belum lengkap -> tidak memanggil SATUSEHAT.
8. Gender perempuan menjadi female.
9. Gender laki-laki menjadi male.
10. Konversi tanggal lahir Timestamp (Asia/Jakarta) berjalan benar tanpa geser hari.
11. Akun sebelum SATUSEHAT_AUTO_SINCE diabaikan.
12. Role admin dan petugas tidak diproses oleh watcher otomatis.
13. Dry-run tidak memanggil SATUSEHAT dan tidak menulis ke Firestore.
14. Idempotensi berdasarkan keberadaan ihsNumber berjalan benar.
15. Proses dengan UID yang sama tidak berjalan bersamaan (per-UID lock).
16. Retry dibatasi maksimal 5 kali.
17. Endpoint sync-me memerlukan Firebase ID Token.
18. Endpoint sync-me mengambil UID dari token, bukan body request.
19. Pengguna biasa menerima HTTP 403 pada endpoint pencarian Patient.
20. Hanya field ihsNumber yang diperbarui di Firestore.
21. Tidak ada koleksi baru satusehat_pasien yang dibuat.
22. Tidak ada field status, error, waktu sync, atau retry yang ditulis ke Firebase.
23. Endpoint KNN lama tetap berfungsi normal.
24. Seluruh unit test lama (cache token, retry 401, NIK validation 422) tetap lulus.
"""

import os
import time
import pytest
from datetime import datetime, date, timezone, timedelta
from unittest.mock import patch, MagicMock

from app import app, SensitiveDataFilter
from satusehat_client import client, SatuSehatClient, SatuSehatError
from satusehat_sync import (
    sync_patient,
    map_gender,
    format_birth_date,
    validate_patient_data,
    get_uid_lock
)
from satusehat_watcher import (
    is_user_eligible,
    parse_iso_datetime,
    _process_patient_debounced,
    _retry_queue,
    MAX_RETRIES
)


@pytest.fixture(autouse=True)
def setup_env():
    """Mengatur variabel lingkungan pengujian dan mereset cache token."""
    mock_env = {
        "SATUSEHAT_CLIENT_ID": "dummy_client_id_12345",
        "SATUSEHAT_CLIENT_SECRET": "dummy_client_secret_67890",
        "SATUSEHAT_ORGANIZATION_ID": "dummy_org_10001",
        "SATUSEHAT_AUTH_URL": "https://api-satusehat-stg.dto.kemkes.go.id/oauth2/v1/accesstoken",
        "SATUSEHAT_BASE_URL": "https://api-satusehat-stg.dto.kemkes.go.id/fhir-r4/v1",
        "FIREBASE_PROJECT_ID": "b-care-test-project",
        "FIREBASE_SERVICE_ACCOUNT_PATH": "",
        "SATUSEHAT_AUTO_ENABLED": "false",
        "SATUSEHAT_AUTO_SINCE": "2026-01-01T00:00:00Z"
    }
    with patch.dict(os.environ, mock_env, clear=False):
        client.reset_token_cache()
        yield
        client.reset_token_cache()


@pytest.fixture
def flask_client():
    """Client pengujian Flask."""
    app.config["TESTING"] = True
    with app.test_client() as c:
        yield c


@pytest.fixture
def mock_firebase_auth():
    """Mock verifikasi Firebase ID Token (default: role petugas agar lolos otorisasi admin/petugas)."""
    with patch("auth.id_token.verify_firebase_token") as mock_verify:
        with patch("auth.get_firestore_client") as mock_get_fs:
            mock_verify.return_value = {
                "uid": "test_petugas_uid_123",
                "email": "petugas@bcare.id",
                "aud": "b-care-test-project"
            }

            mock_db = MagicMock()
            mock_doc = MagicMock()
            mock_doc.exists = True
            mock_doc.to_dict.return_value = {"role": "petugas"}
            mock_db.collection.return_value.document.return_value.get.return_value = mock_doc
            mock_get_fs.return_value = mock_db

            yield mock_verify


AUTH_HEADER = {"Authorization": "Bearer valid_mock_firebase_token_abc"}


# =====================================================================
# KELAS MOCK FIRESTORE SEDERHANA
# =====================================================================

class MockDocument:
    def __init__(self, doc_id, data=None):
        self.id = doc_id
        self._data = data if data is not None else {}
        self.updated_fields = {}
        self.subcollections = {}

    def get(self):
        snap = MagicMock()
        snap.id = self.id
        snap.exists = self._data is not None
        snap.to_dict.return_value = self._data.copy() if self._data else {}
        return snap

    def update(self, fields):
        self.updated_fields.update(fields)
        if self._data:
            self._data.update(fields)

    def collection(self, name):
        if name not in self.subcollections:
            self.subcollections[name] = MockCollection(f"{self.id}/{name}")
        return self.subcollections[name]


class MockCollection:
    def __init__(self, name):
        self.name = name
        self.docs = {}

    def document(self, doc_id):
        if doc_id not in self.docs:
            self.docs[doc_id] = MockDocument(doc_id)
        return self.docs[doc_id]


class MockFirestoreDb:
    def __init__(self):
        self.collections = {}

    def collection(self, name):
        if name not in self.collections:
            self.collections[name] = MockCollection(name)
        return self.collections[name]


# =====================================================================
# 1 - 6. UJI INTI sync_patient & INTEGRASI SATUSEHAT
# =====================================================================

def test_sync_patient_found_via_get_does_not_post():
    """1. Pasien sudah ditemukan via GET -> tidak melakukan POST -> IHS tersimpan -> HTTP 200."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_001")
    user_doc._data = {
        "firstName": "Aulia",
        "lastName": "Putri",
        "nik": "3414121007331111",
        "tanggalLahir": "2001-04-20",
        "jenisKelamin": "perempuan",
        "ihsNumber": None
    }

    mock_client = MagicMock()
    mock_client.get_patient_by_nik.return_value = {
        "found": True,
        "ihs_number": "P12345678901",
        "nama": "Aulia Putri",
        "env": "sandbox"
    }

    res = sync_patient("user_001", firestore_db=db, satusehat_client_instance=mock_client)

    assert res["status"] == "success"
    assert res["http_status"] == 200
    assert res["source"] == "GET"
    assert res["ihs_number"] == "P12345678901"

    # Verifikasi: create_patient (POST) TIDAK dipanggil sama sekali
    mock_client.create_patient.assert_not_called()

    # Verifikasi: HANYA field ihsNumber yang diupdate di Firestore
    assert user_doc.updated_fields == {"ihsNumber": "P12345678901"}


def test_sync_patient_not_found_calls_post_success():
    """2. Pasien belum ditemukan via GET -> POST berhasil -> IHS tersimpan -> HTTP 201."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_002")
    user_doc._data = {
        "firstName": "Rina",
        "lastName": "Sari",
        "nik": "3414121007332222",
        "tanggalLahir": "1995-08-17",
        "jenisKelamin": "female",
        "ihsNumber": None
    }

    mock_client = MagicMock()
    mock_client.get_patient_by_nik.return_value = {"found": False, "ihs_number": None}
    mock_client.create_patient.return_value = {
        "status": "success",
        "ihs_number": "P98765432100",
        "nama": "Rina Sari",
        "env": "sandbox"
    }

    res = sync_patient("user_002", firestore_db=db, satusehat_client_instance=mock_client)

    assert res["status"] == "success"
    assert res["http_status"] == 201
    assert res["source"] == "POST"
    assert res["ihs_number"] == "P98765432100"

    mock_client.get_patient_by_nik.assert_called_once()
    mock_client.create_patient.assert_called_once()
    assert user_doc.updated_fields == {"ihsNumber": "P98765432100"}


def test_sync_patient_get_timeout_does_not_post():
    """3. GET mengalami timeout -> tidak melakukan POST -> mengembalikan error 504."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_003")
    user_doc._data = {
        "firstName": "Budi",
        "lastName": "Santoso",
        "nik": "3414121007333333",
        "tanggalLahir": "1990-01-01",
        "jenisKelamin": "laki-laki"
    }

    mock_client = MagicMock()
    mock_client.get_patient_by_nik.side_effect = SatuSehatError("Koneksi timeout 15 detik", status_code=504)

    res = sync_patient("user_003", firestore_db=db, satusehat_client_instance=mock_client)

    assert res["status"] == "error"
    assert res["http_status"] == 504
    mock_client.create_patient.assert_not_called()
    assert user_doc.updated_fields == {}


def test_sync_patient_get_http_error_does_not_assume_not_found():
    """4. GET mengalami HTTP error 500 -> tidak menganggap tidak ditemukan -> tidak POST."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_004")
    user_doc._data = {
        "firstName": "Siti",
        "lastName": "Aminah",
        "nik": "3414121007334444",
        "tanggalLahir": "1992-03-10",
        "jenisKelamin": "female"
    }

    mock_client = MagicMock()
    mock_client.get_patient_by_nik.side_effect = SatuSehatError("Internal Server Error", status_code=500)

    res = sync_patient("user_004", firestore_db=db, satusehat_client_instance=mock_client)

    assert res["status"] == "error"
    assert res["http_status"] == 500
    mock_client.create_patient.assert_not_called()


def test_sync_patient_post_fails_preserves_old_ihs():
    """5. POST gagal -> IHS lama tidak berubah dan tidak dihapus."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_005")
    user_doc._data = {
        "firstName": "Dewi",
        "lastName": "Lestari",
        "nik": "3414121007335555",
        "tanggalLahir": "1994-06-25",
        "jenisKelamin": "female"
    }

    mock_client = MagicMock()
    mock_client.get_patient_by_nik.return_value = {"found": False}
    mock_client.create_patient.side_effect = SatuSehatError("Service Unavailable", status_code=503)

    res = sync_patient("user_005", firestore_db=db, satusehat_client_instance=mock_client)

    assert res["status"] == "error"
    assert res["http_status"] == 503
    assert user_doc.updated_fields == {}


def test_sync_patient_firebase_save_fails():
    """6. Penyimpanan Firebase gagal -> proses tidak dianggap sepenuhnya berhasil (partial_success)."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_006")
    user_doc._data = {
        "firstName": "Maya",
        "lastName": "Indah",
        "nik": "3414121007336666",
        "tanggalLahir": "1993-11-12",
        "jenisKelamin": "female"
    }

    # Simulasikan Firestore update error
    user_doc.update = MagicMock(side_effect=Exception("Firestore write permission denied"))

    mock_client = MagicMock()
    mock_client.get_patient_by_nik.return_value = {
        "found": True,
        "ihs_number": "P11223344556",
        "nama": "Maya Indah"
    }

    res = sync_patient("user_006", firestore_db=db, satusehat_client_instance=mock_client)

    assert res["status"] == "partial_success"
    assert res["http_status"] == 500
    assert res["ihs_number"] == "P11223344556"
    assert "gagal disimpan ke Firebase" in res["message"]


# =====================================================================
# 7 - 10. VALIDASI DATA, GENDER MAPPING & BIRTHDATE CONVERSION
# =====================================================================

def test_sync_patient_incomplete_data_does_not_call_satusehat():
    """7. Data pasien belum lengkap -> tidak memanggil SATUSEHAT (status data_belum_lengkap)."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_incomplete")
    user_doc._data = {
        "firstName": "Tanpa",
        "lastName": "NIK",
        "nik": "",  # NIK kosong
        "tanggalLahir": "1990-01-01",
        "jenisKelamin": "female"
    }

    mock_client = MagicMock()

    res = sync_patient("user_incomplete", firestore_db=db, satusehat_client_instance=mock_client)

    assert res["status"] == "data_belum_lengkap"
    assert res["http_status"] == 422
    mock_client.get_patient_by_nik.assert_not_called()
    mock_client.create_patient.assert_not_called()


def test_gender_mapping_female():
    """8. Gender perempuan/female dipetakan menjadi 'female'."""
    assert map_gender("perempuan") == "female"
    assert map_gender("Perempuan") == "female"
    assert map_gender("female") == "female"
    assert map_gender("FEMALE") == "female"
    assert map_gender("wanita") == "female"


def test_gender_mapping_male():
    """9. Gender laki-laki/male dipetakan menjadi 'male'."""
    assert map_gender("laki-laki") == "male"
    assert map_gender("laki laki") == "male"
    assert map_gender("Laki-Laki") == "male"
    assert map_gender("male") == "male"
    assert map_gender("MALE") == "male"
    assert map_gender("pria") == "male"


def test_birth_date_conversion_timestamp_asia_jakarta():
    """10. Konversi tanggal lahir Timestamp/datetime ke Asia/Jakarta (UTC+7) tanpa bergeser hari."""
    # Skenario A: Firestore Timestamp yang menyimpan UTC jam 00:00 (misal: 2001-04-20 00:00 UTC = 07:00 WIB)
    mock_ts = MagicMock()
    mock_ts.to_datetime.return_value = datetime(2001, 4, 20, 0, 0, 0, tzinfo=timezone.utc)
    res_a = format_birth_date(mock_ts)
    assert res_a == "2001-04-20"

    # Skenario B: Timestamp yang diinput malam hari UTC (misal: 1990-05-11 20:00 UTC = 1990-05-12 03:00 WIB)
    mock_ts_night = MagicMock()
    mock_ts_night.to_datetime.return_value = datetime(1990, 5, 11, 20, 0, 0, tzinfo=timezone.utc)
    res_b = format_birth_date(mock_ts_night)
    assert res_b == "1990-05-12"

    # Skenario C: String YYYY-MM-DD langsung (tetap dipertahankan tanpa pergeseran)
    assert format_birth_date("2001-04-20") == "2001-04-20"

    # Skenario D: Naive datetime jam 00:00:00 murni (tidak ditambah 7 jam secara membabi buta)
    naive_dt = datetime(2001, 4, 20, 0, 0, 0)
    assert format_birth_date(naive_dt) == "2001-04-20"


# =====================================================================
# 11 - 13. PEMANTAU OTOMATIS & DRY-RUN
# =====================================================================

def test_watcher_ignores_accounts_before_auto_since():
    """11. Akun yang dibuat sebelum SATUSEHAT_AUTO_SINCE diabaikan."""
    since_dt = datetime(2026, 6, 1, 0, 0, 0, tzinfo=timezone.utc)

    # Akun lama (dibuat Mei 2026)
    old_account = {
        "role": "user",
        "createdAt": datetime(2026, 5, 15, 0, 0, 0, tzinfo=timezone.utc),
        "ihsNumber": None
    }
    assert is_user_eligible(old_account, since_dt) is False

    # Akun baru (dibuat Juli 2026)
    new_account = {
        "role": "user",
        "createdAt": datetime(2026, 7, 10, 0, 0, 0, tzinfo=timezone.utc),
        "ihsNumber": None
    }
    assert is_user_eligible(new_account, since_dt) is True


def test_watcher_ignores_admin_and_petugas_roles():
    """12. Role admin dan petugas tidak diproses oleh watcher otomatis."""
    since_dt = datetime(2026, 1, 1, 0, 0, 0, tzinfo=timezone.utc)
    recent_time = datetime(2026, 6, 1, 0, 0, 0, tzinfo=timezone.utc)

    admin_doc = {"role": "admin", "createdAt": recent_time, "ihsNumber": None}
    petugas_doc = {"role": "petugas", "createdAt": recent_time, "ihsNumber": None}
    user_doc = {"role": "user", "createdAt": recent_time, "ihsNumber": None}
    no_role_doc = {"createdAt": recent_time, "ihsNumber": None}

    assert is_user_eligible(admin_doc, since_dt) is False
    assert is_user_eligible(petugas_doc, since_dt) is False
    assert is_user_eligible(user_doc, since_dt) is True
    assert is_user_eligible(no_role_doc, since_dt) is True


def test_watcher_dry_run_does_not_call_satusehat_or_firestore():
    """13. Mode dry-run hanya mendeteksi tanpa memanggil SATUSEHAT atau menulis ke Firestore."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_dryrun")
    user_doc._data = {
        "firstName": "Test",
        "lastName": "Dryrun",
        "nik": "3414121007337777",
        "tanggalLahir": "1998-02-14",
        "jenisKelamin": "female",
        "ihsNumber": None
    }

    with patch("satusehat_watcher.get_firestore_client", return_value=db):
        with patch("satusehat_watcher.sync_patient") as mock_sync:
            _process_patient_debounced("user_dryrun", dry_run=True)

            # Pastikan sync_patient TIDAK dipanggil saat dry_run=True
            mock_sync.assert_not_called()
            assert user_doc.updated_fields == {}


# =====================================================================
# 14 - 16. IDEMPOTENSI, THREAD SAFETY & RETRY LIMIT
# =====================================================================

def test_idempotency_when_ihs_already_present():
    """14. Idempotensi: jika ihsNumber sudah ada di Firestore, jangan panggil GET/POST lagi."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_already_has_ihs")
    user_doc._data = {
        "firstName": "Carmenita",
        "lastName": "Lestari",
        "nik": "3414121007338888",
        "tanggalLahir": "1994-08-20",
        "jenisKelamin": "female",
        "ihsNumber": "P00099988877"
    }

    mock_client = MagicMock()
    res = sync_patient("user_already_has_ihs", firestore_db=db, satusehat_client_instance=mock_client)

    assert res["status"] == "success"
    assert res["http_status"] == 200
    assert res["source"] == "CACHE"
    assert res["ihs_number"] == "P00099988877"
    mock_client.get_patient_by_nik.assert_not_called()
    mock_client.create_patient.assert_not_called()


def test_thread_lock_per_uid():
    """15. Proses dengan UID yang sama mendapatkan objek Lock yang sama (tidak berjalan bersamaan)."""
    lock1 = get_uid_lock("uid_alpha")
    lock2 = get_uid_lock("uid_alpha")
    lock3 = get_uid_lock("uid_beta")

    assert lock1 is lock2
    assert lock1 is not lock3


def test_retry_limited_to_max_5_times():
    """16. Retry pada antrean pemantau otomatis dibatasi maksimal 5 kali."""
    uid = "test_retry_limit_uid"
    _retry_queue[uid] = {"attempts": MAX_RETRIES, "permanent": False, "next_retry": time.time() - 10}

    db = MockFirestoreDb()
    user_doc = db.collection("users").document(uid)
    user_doc._data = {
        "firstName": "Retry",
        "lastName": "Max",
        "nik": "3414121007339999",
        "tanggalLahir": "1991-07-07",
        "jenisKelamin": "female"
    }

    with patch("satusehat_watcher.get_firestore_client", return_value=db):
        with patch("satusehat_watcher.sync_patient", return_value={"status": "error", "http_status": 502}):
            _process_patient_debounced(uid, dry_run=False)

            assert _retry_queue[uid]["attempts"] > MAX_RETRIES
            assert _retry_queue[uid]["permanent"] is True


# =====================================================================
# 17 - 18. ENDPOINT MANUAL POST /satusehat/sync-me
# =====================================================================

def test_sync_me_requires_firebase_token(flask_client):
    """17. Endpoint /satusehat/sync-me menolak request tanpa Firebase token (HTTP 401)."""
    res = flask_client.post("/satusehat/sync-me")
    assert res.status_code == 401


def test_sync_me_uses_uid_from_token_not_body(flask_client, mock_firebase_auth):
    """18. Endpoint /satusehat/sync-me mengambil UID dari token (bukan dari body request)."""
    with patch("app.sync_patient") as mock_sync:
        mock_sync.return_value = {
            "status": "success",
            "ihs_number": "P12345",
            "source": "GET",
            "http_status": 200
        }

        # Body mencoba mengoper UID lain (misal: "attacker_uid")
        payload = {"uid": "attacker_uid"}
        res = flask_client.post("/satusehat/sync-me", json=payload, headers=AUTH_HEADER)

        assert res.status_code == 200
        # sync_patient wajib dipanggil dengan UID dari token ('test_petugas_uid_123'), BUKAN 'attacker_uid'!
        mock_sync.assert_called_once_with("test_petugas_uid_123")


# =====================================================================
# 19. OTORISASI ROLE: PENGGUNA BIASA MENERIMA HTTP 403
# =====================================================================

def test_regular_user_receives_403_on_patient_endpoints(flask_client):
    """19. Pengguna biasa (role 'user') menerima HTTP 403 Forbidden pada endpoint Patient."""
    with patch("auth.id_token.verify_firebase_token") as mock_verify:
        with patch("auth.get_firestore_client") as mock_fs:
            mock_verify.return_value = {"uid": "regular_user_uid", "aud": "b-care-test-project"}

            mock_db = MagicMock()
            mock_doc = MagicMock()
            mock_doc.exists = True
            mock_doc.to_dict.return_value = {"role": "user"}  # Regular user!
            mock_db.collection.return_value.document.return_value.get.return_value = mock_doc
            mock_fs.return_value = mock_db

            headers = {"Authorization": "Bearer regular_user_token"}

            # 1. GET /satusehat/patient?nik=...
            r1 = flask_client.get("/satusehat/patient?nik=3414121007331111", headers=headers)
            assert r1.status_code == 403
            assert "hanya dapat diakses oleh admin atau petugas" in r1.get_json()["message"]

            # 2. GET /satusehat/patient/<ihs>
            r2 = flask_client.get("/satusehat/patient/P12345678901", headers=headers)
            assert r2.status_code == 403

            # 3. POST /satusehat/patient
            r3 = flask_client.post("/satusehat/patient", json={
                "nik": "3414121007331111",
                "nama": "Test User",
                "tanggal_lahir": "1990-01-01",
                "jenis_kelamin": "female"
            }, headers=headers)
            assert r3.status_code == 403


# =====================================================================
# 20 - 22. ATURAN PENYIMPANAN FIREBASE — HANYA ihsNumber
# =====================================================================

def test_firebase_stores_only_ihs_number():
    """20. Memastikan HANYA field ihsNumber yang diperbarui ke dokumen Firestore."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_pure_ihs")
    user_doc._data = {
        "firstName": "Putri",
        "lastName": "Rahma",
        "nik": "3414121007330000",
        "tanggalLahir": "1996-12-12",
        "jenisKelamin": "female"
    }

    mock_client = MagicMock()
    mock_client.get_patient_by_nik.return_value = {
        "found": True,
        "ihs_number": "P77788899900",
        "nama": "Putri Rahma"
    }

    sync_patient("user_pure_ihs", firestore_db=db, satusehat_client_instance=mock_client)

    # Tepat 1 field yang di-update
    assert list(user_doc.updated_fields.keys()) == ["ihsNumber"]
    assert user_doc.updated_fields["ihsNumber"] == "P77788899900"


def test_no_satusehat_pasien_collection_or_subcollections_created():
    """21. Memastikan tidak ada koleksi satusehat_pasien atau subkoleksi sync baru yang dibuat."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_no_extra_col")
    user_doc._data = {
        "firstName": "Nadia",
        "lastName": "Syifa",
        "nik": "3414121007331122",
        "tanggalLahir": "1997-03-03",
        "jenisKelamin": "female"
    }

    mock_client = MagicMock()
    mock_client.get_patient_by_nik.return_value = {
        "found": True,
        "ihs_number": "P11122233344",
        "nama": "Nadia Syifa"
    }

    sync_patient("user_no_extra_col", firestore_db=db, satusehat_client_instance=mock_client)

    # Hanya koleksi 'users' yang disentuh
    assert list(db.collections.keys()) == ["users"]
    assert "satusehat_pasien" not in db.collections


def test_no_status_or_error_fields_saved_to_firebase():
    """22. Tidak ada status sinkronisasi, pesan error, waktu, atau percobaan yang disimpan ke Firebase."""
    db = MockFirestoreDb()
    user_doc = db.collection("users").document("user_clean_firebase")
    user_doc._data = {
        "firstName": "Citra",
        "lastName": "Lestari",
        "nik": "3414121007333344",
        "tanggalLahir": "1999-09-09",
        "jenisKelamin": "female"
    }

    mock_client = MagicMock()
    mock_client.get_patient_by_nik.return_value = {
        "found": True,
        "ihs_number": "P99900011122",
        "nama": "Citra Lestari"
    }

    sync_patient("user_clean_firebase", firestore_db=db, satusehat_client_instance=mock_client)

    forbidden_fields = [
        "satusehatStatus", "status", "error_ringkas", "synced_at",
        "percobaan", "last_error", "retry_count", "errorMessage"
    ]
    for field in forbidden_fields:
        assert field not in user_doc.updated_fields


# =====================================================================
# 23. ENDPOINT KNN LAMA TETAP BERFUNGSI (REGRESSION CHECK)
# =====================================================================

def test_existing_knn_endpoints_unaffected(flask_client):
    """23. Memastikan seluruh endpoint KNN lama tetap berfungsi tanpa terpengaruh."""
    # 1. GET /health
    res_health = flask_client.get("/health")
    assert res_health.status_code == 200
    assert res_health.get_json() == {"status": "ok"}

    # 2. GET /jumlah-data
    res_jumlah = flask_client.get("/jumlah-data")
    assert res_jumlah.status_code == 200
    assert res_jumlah.get_json()["jumlah_data"] >= 476

    # 3. POST /prediksi
    payload = {
        "imt": 22.0,
        "usia": 42,
        "riwayat_keluarga": "Tidak",
        "riwayat_payudara_sebelumnya": "Tidak",
        "nyeri_payudara": "Tidak",
        "benjolan_payudara": "Ya",
        "benjolan_ketiak": "Tidak",
        "perubahan_bentuk_ukuran": "Tidak",
        "cairan_puting": "Tidak",
        "perubahan_puting": "Tidak",
        "kelainan_kulit": "Tidak",
        "status_lokalis": "Unilateral",
        "ukuran_tumor": "<=2"
    }
    res_pred = flask_client.post("/prediksi", json=payload)
    assert res_pred.status_code == 200
    pred_data = res_pred.get_json()
    assert "hasil_kode" in pred_data
    assert "hasil" in pred_data

    # 4. POST /reset-dataset
    res_reset = flask_client.post("/reset-dataset")
    assert res_reset.status_code == 200
    assert res_reset.get_json()["status"] == "success"


# =====================================================================
# 24. SELURUH UNIT TEST LAMA TETAP LULUS
# =====================================================================

def test_token_caching_and_expiry():
    """Memastikan token di-cache di memori dan hanya di-request ulang saat mendekati masa habis."""
    test_client = SatuSehatClient()
    test_client.reset_token_cache()

    mock_resp = MagicMock()
    mock_resp.status_code = 200
    mock_resp.json.return_value = {
        "access_token": "token_mock_pertama",
        "token_type": "BearerToken",
        "expires_in": "1800"
    }

    with patch("satusehat_client.requests.post", return_value=mock_resp) as mock_post:
        tok1 = test_client.get_token()
        assert tok1 == "token_mock_pertama"
        assert mock_post.call_count == 1

        tok2 = test_client.get_token()
        assert tok2 == "token_mock_pertama"
        assert mock_post.call_count == 1

        test_client._token_cache["expires_at"] = time.time() + 30
        mock_resp_refreshed = MagicMock()
        mock_resp_refreshed.status_code = 200
        mock_resp_refreshed.json.return_value = {
            "access_token": "token_mock_baru_setelah_refresh",
            "token_type": "BearerToken",
            "expires_in": "1800"
        }
        mock_post.return_value = mock_resp_refreshed

        tok3 = test_client.get_token()
        assert tok3 == "token_mock_baru_setelah_refresh"
        assert mock_post.call_count == 2


def test_retry_on_401():
    """Memastikan request otomatis me-refresh token dan mengulangi request 1 kali saat menerima HTTP 401."""
    test_client = SatuSehatClient()
    test_client.reset_token_cache()
    test_client._token_cache = {
        "access_token": "token_usang",
        "expires_at": time.time() + 1000,
        "token_type": "BearerToken"
    }

    resp_401 = MagicMock()
    resp_401.status_code = 401
    resp_401.json.return_value = {"fault": {"faultstring": "Invalid access token"}}

    resp_200 = MagicMock()
    resp_200.status_code = 200
    resp_200.json.return_value = {"resourceType": "Patient", "id": "P12345"}

    resp_token_refresh = MagicMock()
    resp_token_refresh.status_code = 200
    resp_token_refresh.json.return_value = {
        "access_token": "token_segar_baru",
        "expires_in": 1800
    }

    with patch("satusehat_client.requests.request", side_effect=[resp_401, resp_200]) as mock_req:
        with patch("satusehat_client.requests.post", return_value=resp_token_refresh):
            final_resp = test_client.request("GET", "Patient/P12345")
            assert final_resp.status_code == 200
            assert final_resp.json()["id"] == "P12345"
            assert mock_req.call_count == 2


def test_sensitive_data_filter():
    """Memastikan filter SensitiveDataFilter menyamarkan NIK dari teks log."""
    raw = "Request ke /satusehat/patient?nik=3414121007331111 dengan Bearer secret_token_abc"
    clean = SensitiveDataFilter.sanitize(raw)
    assert "3414121007331111" not in clean
    assert "nik=****" in clean
    assert "Bearer ****" in clean


@pytest.mark.parametrize("invalid_nik", [
    "",                     # Kosong
    "12345",                # Kurang dari 16 digit
    "12345678901234567",    # Lebih dari 16 digit
    "341412100733ABCD",     # Mengandung huruf
    "3414-1210-0733-11",    # Mengandung karakter pemisah
])
def test_get_patient_invalid_nik_returns_422(flask_client, mock_firebase_auth, invalid_nik):
    """Memastikan GET /satusehat/patient menolak NIK yang bukan 16 digit angka dengan HTTP 422."""
    res = flask_client.get(f"/satusehat/patient?nik={invalid_nik}", headers=AUTH_HEADER)
    assert res.status_code == 422
    data = res.get_json()
    assert data["status"] == "error"
    assert "nik" in data["message"].lower()


@pytest.mark.parametrize("invalid_payload,expected_field", [
    ({"nik": "12345", "nama": "Dewi", "tanggal_lahir": "1990-01-01", "jenis_kelamin": "female"}, "nik"),
    ({"nik": "3414121007331111", "nama": "", "tanggal_lahir": "1990-01-01", "jenis_kelamin": "female"}, "nama"),
    ({"nik": "3414121007331111", "nama": "Dewi", "tanggal_lahir": "1990/01/01", "jenis_kelamin": "female"}, "tanggal_lahir"),
    ({"nik": "3414121007331111", "nama": "Dewi", "tanggal_lahir": "1990-01-01", "jenis_kelamin": "wanita"}, "jenis_kelamin"),
])
def test_post_patient_field_validation_returns_422(flask_client, mock_firebase_auth, invalid_payload, expected_field):
    """Memastikan POST /satusehat/patient memvalidasi seluruh field dengan HTTP 422."""
    res = flask_client.post("/satusehat/patient", json=invalid_payload, headers=AUTH_HEADER)
    assert res.status_code == 422
    data = res.get_json()
    assert data["status"] == "error"
    assert expected_field in data["message"].lower()


def test_satusehat_health_endpoint(flask_client, mock_firebase_auth):
    """GET /satusehat/health berhasil dan tidak menampilkan access token rahasia."""
    with patch.object(client, "get_token", return_value="super_secret_access_token_jwt"):
        res = flask_client.get("/satusehat/health", headers=AUTH_HEADER)
        assert res.status_code == 200
        data = res.get_json()
        assert data["status"] == "ok"
        assert data["env"] == "sandbox"
        raw_text = res.get_data(as_text=True)
        assert "super_secret_access_token_jwt" not in raw_text


def test_operation_outcome_summarizer():
    """Memastikan error FHIR OperationOutcome dirangkum menjadi pesan yang bersih dan informatif."""
    test_client = SatuSehatClient()
    mock_resp = MagicMock()
    mock_resp.json.return_value = {
        "resourceType": "OperationOutcome",
        "issue": [
            {
                "severity": "error",
                "code": "invalid",
                "diagnostics": "Identifier NIK tidak ditemukan di database Dukcapil",
                "details": {"text": "Data Kependudukan Tidak Valid"}
            }
        ]
    }

    summary = test_client.summarize_error(mock_resp)
    assert "Identifier NIK tidak ditemukan" in summary
    assert "Data Kependudukan Tidak Valid" in summary

