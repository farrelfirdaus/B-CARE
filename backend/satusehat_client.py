"""
satusehat_client.py
Klien integrasi SATUSEHAT Sandbox (Kemenkes RI) untuk B-CARE.

Fitur:
1. Otentikasi OAuth 2.0 (Client Credentials) dengan token caching di memori.
2. Thread-safe token refresh dengan batas buffer 60 detik sebelum kedaluwarsa.
3. Otomatis retry 1x saat menerima HTTP 401.
4. Parsing dan peringkasan error FHIR (OperationOutcome).
5. Interaksi resource FHIR Patient: pencarian via NIK, pencarian via IHS number, dan registrasi pasien baru.
6. Kepatuhan privasi data: Client Secret, Access Token, dan NIK TIDAK PERNAH dicetak ke log.
"""

import os
import time
import logging
import threading
from typing import Optional, Dict, Any
import requests
from dotenv import load_dotenv

# Konfigurasi Logger
logger = logging.getLogger(__name__)

# Lokasi file .env
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
ENV_PATH = os.path.join(BASE_DIR, ".env")
if os.path.exists(ENV_PATH):
    load_dotenv(ENV_PATH)
else:
    load_dotenv()

# Konstanta Default
DEFAULT_AUTH_URL = "https://api-satusehat-stg.dto.kemkes.go.id/oauth2/v1/accesstoken"
DEFAULT_BASE_URL = "https://api-satusehat-stg.dto.kemkes.go.id/fhir-r4/v1"
REQUEST_TIMEOUT = 15  # detik
BUFFER_SECONDS = 60   # detik sebelum token habis


class SatuSehatError(Exception):
    """Exception untuk kesalahan integrasi API SATUSEHAT."""
    def __init__(self, message: str, status_code: Optional[int] = None, details: Optional[Any] = None):
        super().__init__(message)
        self.message = message
        self.status_code = status_code
        self.details = details


class SatuSehatClient:
    """
    Klien API SATUSEHAT Sandbox dengan manajemen token otomatis dan penanganan error FHIR.
    """
    def __init__(self):
        self._token_lock = threading.Lock()
        self._token_cache: Dict[str, Any] = {
            "access_token": None,
            "expires_at": 0.0,
            "token_type": "BearerToken"
        }

    def _reload_env(self) -> None:
        """Memuat ulang file .env jika ada pembaruan variabel di runtime."""
        if os.path.exists(ENV_PATH):
            try:
                from dotenv import dotenv_values
                file_values = dotenv_values(ENV_PATH)
                for key, val in file_values.items():
                    if val is not None and val.strip() != "":
                        os.environ[key] = val.strip()
            except Exception as e:
                logger.debug("Gagal memuat ulang .env: %s", e)

    @property
    def client_id(self) -> str:
        self._reload_env()
        return os.getenv("SATUSEHAT_CLIENT_ID", "").strip()

    @property
    def client_secret(self) -> str:
        self._reload_env()
        return os.getenv("SATUSEHAT_CLIENT_SECRET", "").strip()

    @property
    def organization_id(self) -> str:
        self._reload_env()
        return os.getenv("SATUSEHAT_ORGANIZATION_ID", "").strip()

    @property
    def auth_url(self) -> str:
        self._reload_env()
        return os.getenv("SATUSEHAT_AUTH_URL", DEFAULT_AUTH_URL).strip() or DEFAULT_AUTH_URL

    @property
    def base_url(self) -> str:
        self._reload_env()
        url = os.getenv("SATUSEHAT_BASE_URL", DEFAULT_BASE_URL).strip() or DEFAULT_BASE_URL
        return url.rstrip("/")

    def reset_token_cache(self) -> None:
        """Mereset cache token (digunakan pada unit testing)."""
        with self._token_lock:
            self._token_cache = {
                "access_token": None,
                "expires_at": 0.0,
                "token_type": "BearerToken"
            }

    def get_token(self, force_refresh: bool = False) -> str:
        """
        Mengambil access token OAuth 2.0 SATUSEHAT dengan alur Client Credentials.
        Token disimpan di memori dan diperbarui 60 detik sebelum habis.
        Thread-safe menggunakan threading.Lock.
        """
        cid = self.client_id
        secret = self.client_secret

        if not cid or not secret:
            logger.warning("SATUSEHAT_CLIENT_ID atau SATUSEHAT_CLIENT_SECRET belum dikonfigurasi.")
            raise SatuSehatError(
                "SATUSEHAT_CLIENT_ID atau SATUSEHAT_CLIENT_SECRET belum dikonfigurasi di file .env",
                status_code=500
            )

        now = time.time()

        # Cek apakah token di cache masih berlaku
        with self._token_lock:
            cached_token = self._token_cache.get("access_token")
            expires_at = self._token_cache.get("expires_at", 0.0)

            if not force_refresh and cached_token and now < (expires_at - BUFFER_SECONDS):
                return cached_token

            # Ambil token baru dari endpoint OAuth2
            logger.info("Mengambil access token baru dari SATUSEHAT OAuth2...")
            token_endpoint = self.auth_url
            headers = {
                "Content-Type": "application/x-www-form-urlencoded"
            }
            form_data = {
                "client_id": cid,
                "client_secret": secret,
                "grant_type": "client_credentials"
            }
            params = {
                "grant_type": "client_credentials"
            }

            try:
                response = requests.post(
                    token_endpoint,
                    data=form_data,
                    params=params,
                    headers=headers,
                    timeout=REQUEST_TIMEOUT
                )
            except requests.exceptions.Timeout:
                logger.error("Permintaan token OAuth2 SATUSEHAT timeout (%s detik).", REQUEST_TIMEOUT)
                raise SatuSehatError(
                    f"Koneksi ke endpoint autentikasi SATUSEHAT timeout ({REQUEST_TIMEOUT} detik).",
                    status_code=504
                )
            except requests.exceptions.RequestException as e:
                logger.error("Kesalahan koneksi saat meminta token SATUSEHAT: %s", type(e).__name__)
                raise SatuSehatError(
                    f"Gagal terhubung ke endpoint autentikasi SATUSEHAT: {e}",
                    status_code=502
                )

            if response.status_code != 200:
                err_msg = self.summarize_error(response)
                logger.error("Gagal mendapatkan token SATUSEHAT: status %s - %s", response.status_code, err_msg)
                raise SatuSehatError(
                    f"Autentikasi SATUSEHAT gagal (HTTP {response.status_code}): {err_msg}",
                    status_code=response.status_code
                )

            try:
                data = response.json()
            except Exception:
                logger.error("Respons token SATUSEHAT bukan JSON valid.")
                raise SatuSehatError("Respons autentikasi SATUSEHAT tidak valid (bukan JSON).", status_code=502)

            new_token = data.get("access_token")
            if not new_token:
                raise SatuSehatError("Respons SATUSEHAT tidak memuat access_token.", status_code=502)

            try:
                expires_in = int(data.get("expires_in", 1799))
            except (ValueError, TypeError):
                expires_in = 1799

            self._token_cache = {
                "access_token": new_token,
                "expires_at": now + expires_in,
                "token_type": data.get("token_type", "BearerToken")
            }
            logger.info("Access token SATUSEHAT berhasil diperbarui (masa berlaku: %s detik).", expires_in)
            return new_token

    def summarize_error(self, response: requests.Response) -> str:
        """
        Meringkas error dari SATUSEHAT (termasuk FHIR OperationOutcome) menjadi pesan yang mudah dibaca.
        """
        try:
            data = response.json()
        except Exception:
            return response.text[:200] or f"HTTP {response.status_code}"

        # Cek jika format adalah FHIR OperationOutcome
        if isinstance(data, dict):
            if data.get("resourceType") == "OperationOutcome":
                issues = data.get("issue", [])
                if issues and isinstance(issues, list):
                    summaries = []
                    for iss in issues:
                        diag = iss.get("diagnostics")
                        details = iss.get("details", {})
                        detail_text = details.get("text") if isinstance(details, dict) else None
                        code = iss.get("code")
                        sev = iss.get("severity")

                        parts = []
                        if diag:
                            parts.append(diag)
                        if detail_text and detail_text != diag:
                            parts.append(detail_text)
                        if not parts and code:
                            parts.append(f"code: {code} ({sev})")

                        if parts:
                            summaries.append(" - ".join(parts))

                    if summaries:
                        return "; ".join(summaries)
                return "FHIR OperationOutcome error tanpa rincian issue."

            # Format Apigee OAuth atau error JSON lainnya
            if "fault" in data and isinstance(data["fault"], dict):
                return data["fault"].get("faultstring", str(data["fault"]))
            if "error_description" in data:
                return data["error_description"]
            if "message" in data:
                return data["message"]
            if "error" in data:
                return str(data["error"])

        return str(data)[:200]

    def request(self, method: str, path: str, **kwargs) -> requests.Response:
        """
        Melakukan HTTP request ke API FHIR SATUSEHAT.
        - Memasang header Authorization: Bearer <token>.
        - Timeout 15 detik.
        - Jika menerima 401, otomatis memperbarui token dan mengulangi request 1 kali.
        """
        token = self.get_token()
        url = f"{self.base_url}/{path.lstrip('/')}"

        headers = kwargs.pop("headers", {}) or {}
        headers["Authorization"] = f"Bearer {token}"
        if "Content-Type" not in headers:
            headers["Content-Type"] = "application/json"

        timeout = kwargs.pop("timeout", REQUEST_TIMEOUT)

        logger.debug("Mengirim request %s ke SATUSEHAT endpoint", method)

        try:
            response = requests.request(
                method=method,
                url=url,
                headers=headers,
                timeout=timeout,
                **kwargs
            )
        except requests.exceptions.Timeout:
            logger.error("Request ke SATUSEHAT timeout (%s detik).", timeout)
            raise SatuSehatError(f"Request ke SATUSEHAT timeout ({timeout} detik).", status_code=504)
        except requests.exceptions.RequestException as e:
            logger.error("Gagal terhubung ke endpoint SATUSEHAT: %s", type(e).__name__)
            raise SatuSehatError(f"Gagal terhubung ke SATUSEHAT: {e}", status_code=502)

        # Jika menerima 401 Unauthorized, perbarui token dan ulangi 1 kali
        if response.status_code == 401:
            logger.warning("Menerima HTTP 401 dari SATUSEHAT. Memperbarui token dan mencoba ulang...")
            new_token = self.get_token(force_refresh=True)
            headers["Authorization"] = f"Bearer {new_token}"

            try:
                response = requests.request(
                    method=method,
                    url=url,
                    headers=headers,
                    timeout=timeout,
                    **kwargs
                )
            except requests.exceptions.RequestException as e:
                logger.error("Gagal saat mengulangi request SATUSEHAT: %s", type(e).__name__)
                raise SatuSehatError(f"Gagal saat retry request ke SATUSEHAT: {e}", status_code=502)

        return response

    def get_patient_by_nik(self, nik: str) -> Dict[str, Any]:
        """
        Mencari pasien berdasarkan NIK di SATUSEHAT.
        Mendukung respons SATUSEHAT yang menyamarkan nilai NIK.
        """

        path = (
            "Patient?identifier="
            f"https://fhir.kemkes.go.id/id/nik|{nik}"
        )


        response = self.request("GET", path)
        # Menampilkan status HTTP GET Patient
        logger.info(
            "[SATUSEHAT GET Patient] HTTP Status: %s",
            response.status_code
        )
        if response.status_code != 200:
            err_msg = self.summarize_error(response)

            logger.error(
                "Gagal mencari data pasien: HTTP %s - %s",
                response.status_code,
                err_msg
            )

            raise SatuSehatError(
                f"Gagal mencari pasien: {err_msg}",
                status_code=response.status_code
            )

        try:
            bundle = response.json()
        except Exception:
            raise SatuSehatError(
                "Respons data pasien bukan JSON yang valid.",
                status_code=502
            )

        # Validasi FHIR Bundle
        if (
            not isinstance(bundle, dict)
            or bundle.get("resourceType") != "Bundle"
        ):
            raise SatuSehatError(
                "Respons pencarian pasien bukan FHIR Bundle yang valid.",
                status_code=502
            )

        total = bundle.get("total")
        entries = bundle.get("entry", [])

        if not isinstance(total, int) or total < 0:
            raise SatuSehatError(
                "Jumlah hasil pencarian SATUSEHAT tidak valid.",
                status_code=502
            )

        if not isinstance(entries, list):
            raise SatuSehatError(
                "Daftar hasil pencarian SATUSEHAT tidak valid.",
                status_code=502
            )

        # Pasien tidak ditemukan.
        # Hanya kondisi ini yang boleh menjadi dasar POST.
        if total == 0 and len(entries) == 0:
            return {
                "found": False,
                "ihs_number": None,
                "nama": None,
                "verification_required": False,
                "env": "sandbox"
            }

        # Hasil pencarian harus konsisten dan hanya satu.
        if total != 1 or len(entries) != 1:
            return {
                "found": False,
                "ihs_number": None,
                "nama": None,
                "verification_required": True,
                "env": "sandbox"
            }

        entry = entries[0]

        if not isinstance(entry, dict):
            return {
                "found": False,
                "ihs_number": None,
                "nama": None,
                "verification_required": True,
                "env": "sandbox"
            }

        patient = entry.get("resource")

        if (
            not isinstance(patient, dict)
            or patient.get("resourceType") != "Patient"
            or not patient.get("id")
        ):
            return {
                "found": False,
                "ihs_number": None,
                "nama": None,
                "verification_required": True,
                "env": "sandbox"
            }

        # Periksa identifier NIK.
        identifiers = patient.get("identifier", [])

        if not isinstance(identifiers, list):
            identifiers = []

        nik_identifiers = [
            item
            for item in identifiers
            if (
                isinstance(item, dict)
                and item.get("system")
                == "https://fhir.kemkes.go.id/id/nik"
            )
        ]

        if len(nik_identifiers) != 1:
            return {
                "found": False,
                "ihs_number": None,
                "nama": None,
                "verification_required": True,
                "env": "sandbox"
            }

        identifier_value = str(
            nik_identifiers[0].get("value", "")
        ).strip()

        clean_nik = str(nik).strip()

        # Periksa kecocokan NIK.
        exact_match = identifier_value == clean_nik

        masked_match = (
            len(identifier_value) > 0
            and set(identifier_value) == {"#"}
        )

        print(
            "[DIAGNOSTIK GET Patient] "
            f"total={total}, "
            f"entries={len(entries)}, "
            f"exact_match={exact_match}, "
            f"masked_match={masked_match}, "
            f"ihs_available={bool(patient.get('id'))}",
            flush=True
        )

        # Terima hasil jika NIK cocok persis
        # atau NIK tersamarkan pada hasil pencarian tunggal.
        if not (exact_match or masked_match):
            return {
                "found": False,
                "ihs_number": None,
                "nama": None,
                "verification_required": True,
                "env": "sandbox"
            }

        # Pasien ditemukan, ambil IHS Number.
        return {
            "found": True,
            "ihs_number": patient["id"],
            "nama": self._extract_patient_name(patient),
            "verification_required": False,
            "env": "sandbox"
        }

    def get_patient_by_id(self, ihs_number: str) -> Dict[str, Any]:
        """
        Mengambil ringkasan pasien berdasarkan IHS Number.
        GET /Patient/{ihs_number}
        """
        path = f"Patient/{ihs_number}"
        response = self.request("GET", path)

        if response.status_code == 404:
            return {
                "found": False,
                "ihs_number": None,
                "nama": None,
                "env": "sandbox"
            }

        if response.status_code != 200:
            err_msg = self.summarize_error(response)
            logger.error("Gagal mengambil pasien via IHS: HTTP %s - %s", response.status_code, err_msg)
            raise SatuSehatError(f"Gagal mengambil pasien: {err_msg}", status_code=response.status_code)

        try:
            resource = response.json()
        except Exception:
            raise SatuSehatError("Respons pasien bukan JSON yang valid", status_code=502)

        nama = self._extract_patient_name(resource)
        return {
            "found": True,
            "ihs_number": resource.get("id", ihs_number),
            "nama": nama,
            "env": "sandbox"
        }

    def create_patient(
        self,
        nik: str,
        nama: str,
        tanggal_lahir: str,
        jenis_kelamin: str,
        alamat_data: Dict[str, Any]
    ) -> Dict[str, Any]:
        """Mendaftarkan pasien baru dengan alamat hasil pemetaan wilayah."""

        required_fields = [
            "line",
            "city",
            "province_code",
            "city_code",
            "district_code",
            "village_code"
        ]

        if not isinstance(alamat_data, dict) or any(
            not alamat_data.get(field) for field in required_fields
        ):
            raise SatuSehatError(
                "Data alamat atau kode wilayah belum lengkap.",
                status_code=422
            )

        administrative_extensions = []

        for field, key in [
            ("province", "province_code"),
            ("city", "city_code"),
            ("district", "district_code"),
            ("village", "village_code"),
            ("rt", "rt"),
            ("rw", "rw")
        ]:
            value = alamat_data.get(key)
            if value is not None and str(value).strip():
                administrative_extensions.append({
                    "url": field,
                    "valueCode": str(value).strip()
                })

        address = {
            "use": "home",
            "type": "both",
            "line": [str(alamat_data["line"]).strip()],
            "city": str(alamat_data["city"]).strip(),
            "country": "ID",
            "extension": [
                {
                    "url": (
                        "https://fhir.kemkes.go.id/r4/"
                        "StructureDefinition/administrativeCode"
                    ),
                    "extension": administrative_extensions
                }
            ]
        }

        if alamat_data.get("postal_code"):
            address["postalCode"] = str(
                alamat_data["postal_code"]
            ).strip()

        payload = {
            "resourceType": "Patient",
            "meta": {
                "profile": [
                    "https://fhir.kemkes.go.id/r4/StructureDefinition/Patient"
                ]
            },
            "identifier": [
                {
                    "use": "official",
                    "system": "https://fhir.kemkes.go.id/id/nik",
                    "value": nik
                }
            ],
            "active": True,
            "name": [
                {
                    "use": "official",
                    "text": nama
                }
            ],
            "gender": jenis_kelamin,
            "birthDate": tanggal_lahir,
            "multipleBirthBoolean": False,
            "address": [address]
        }


        response = self.request("POST", "Patient", json=payload)

        # Menampilkan status HTTP POST Patient
        logger.info(
            "[SATUSEHAT POST Patient] HTTP Status: %s",
            response.status_code
        )

        if response.status_code not in (200, 201):
            logger.error(
                "Pendaftaran pasien ke SATUSEHAT gagal dengan HTTP %s.",
                response.status_code
            )
            raise SatuSehatError(
                f"Pendaftaran pasien ditolak SATUSEHAT (HTTP {response.status_code}).",
                status_code=response.status_code
            )

        try:
            created = response.json()
        except Exception:
            raise SatuSehatError(
                "Respons pembuatan pasien bukan JSON yang valid.",
                status_code=502
            )

        if (
            not isinstance(created, dict)
            or created.get("resourceType") != "Patient"
            or not created.get("id")
        ):
            raise SatuSehatError(
                "Respons SATUSEHAT tidak memuat Patient dan IHS Number yang valid.",
                status_code=502
            )

        return {
            "status": "success",
            "ihs_number": created["id"],
            "nama": self._extract_patient_name(created) or nama,
            "env": "sandbox"
        }

    @staticmethod
    def _extract_patient_name(resource: Dict[str, Any]) -> Optional[str]:
        """Mengekstrak nama pasien apa adanya dari resource FHIR Patient."""
        names = resource.get("name", [])
        if not names or not isinstance(names, list):
            return None

        # Prioritas 1: name.text
        first_name = names[0]
        if isinstance(first_name, dict):
            text = first_name.get("text")
            if text:
                return str(text).strip()

            # Prioritas 2: gabungan given + family
            given = first_name.get("given", [])
            family = first_name.get("family", "")
            parts = []
            if isinstance(given, list):
                parts.extend([str(g).strip() for g in given if g])
            elif given:
                parts.append(str(given).strip())
            if family:
                parts.append(str(family).strip())

            if parts:
                return " ".join(parts)

        return None


# Instance global default
client = SatuSehatClient()
