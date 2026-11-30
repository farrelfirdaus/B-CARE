# B-Care Backend (Flask API)

Backend API berbasis Flask untuk aplikasi **B-Care** (Deteksi Dini & Skrining Kanker Payudara). Menggunakan model machine learning K-Nearest Neighbors (KNN, k=3) dan MinMaxScaler yang dilatih langsung dari `dataset_master.csv`, serta integrasi otomatisasi identitas pasien dengan **SATUSEHAT Sandbox (Kemenkes RI)** dan **Firebase Admin SDK**.

---

## 📋 Fitur Utama
1. **Model Aktif Dinamis**: Dibangun langsung dari `dataset_master.csv` di memori saat aplikasi dijalankan (tanpa bergantung pada `.pkl`).
2. **Auto Backup Dataset**: Otomatis mencadangkan 476 data asli ke `dataset_master_original.csv` saat pertama kali server dijalankan.
3. **Penyimpanan Terenkoding & Continuous Learning**: Setiap request prediksi yang berhasil akan menambahkan 13 fitur terenkoding + hasil prediksi ke `dataset_master.csv`, kemudian model langsung dilatih ulang secara otomatis.
4. **Integrasi SATUSEHAT Sandbox (Kemenkes RI)**:
   - Otentikasi OAuth 2.0 (Client Credentials) dengan token caching di memori dan thread-safe lock.
   - Pencarian pasien terdaftar via NIK (`GET Patient?identifier=...`).
   - Pendaftaran pasien baru via FHIR Patient minimal (`POST Patient`).
   - Sifat **idempotent**: selalu melakukan GET sebelum POST agar tidak membuat duplikasi resource di SATUSEHAT.
5. **Pemantau Otomatis (Watcher) Background**:
   - Mendengarkan penambahan/perubahan pengguna baru di Firestore secara real-time (`on_snapshot`).
   - Menyaring hanya role `user` yang dibuat sejak `SATUSEHAT_AUTO_SINCE` dan belum memiliki `ihsNumber`.
   - Debounce 5 detik sebelum memproses sinkronisasi.
   - Mode **Dry-Run** untuk memverifikasi deteksi akun tanpa memanggil SATUSEHAT atau menulis ke Firestore.
   - Antrean retry di memori backend (maksimal 5 kali, jeda minimal 60 detik) untuk menangani gangguan jaringan sementara.
6. **Ketentuan Ketat Penyimpanan Firebase**:
   - **HANYA** satu field yang disimpan/diperbarui ke dokumen `users/{uid}`: `ihsNumber`.
   - Tidak ada status sinkronisasi, pesan error, waktu sinkronisasi, atau retry count yang disimpan ke Firestore. Seluruh status proses dikembalikan melalui respons API dan log PowerShell.
7. **Keamanan & Privasi Data**:
   - Filter logging sensitif otomatis menyamarkan NIK (`nik=****`), Client Secret, dan Bearer token.
   - Pembatasan hak akses: Endpoint pencarian dan registrasi Patient langsung hanya dapat diakses oleh role `admin` atau `petugas`. Pengguna biasa menggunakan endpoint `POST /satusehat/sync-me`.
   - Thread-safe: Menggunakan `threading.Lock()` per UID untuk mencegah dua proses sinkronisasi bersamaan.
8. **Akses Jaringan**: Dijalankan pada `0.0.0.0:8000` sehingga dapat diakses oleh perangkat seluler (Flutter) dalam jaringan Wi-Fi yang sama.

---

## 🛠️ Persyaratan Sistem
- Python 3.10+ (atau Python 3.14+)
- Pip package manager

---

## 📦 Cara Memasang Dependensi
Buka terminal / PowerShell di folder `C:\B-CARE\backend`, lalu jalankan:

```powershell
pip install -r requirements.txt
```

Isi `requirements.txt`:
- `flask`
- `flask-cors`
- `pandas`
- `scikit-learn==1.8.0`
- `requests`
- `python-dotenv`
- `google-auth`
- `firebase-admin`
- `pytest`

---

## ⚙️ Konfigurasi Environment (.env)

Aplikasi menggunakan `python-dotenv` untuk membaca variabel konfigurasi dari file `.env`. Template telah disediakan di file `.env.example`.

### 1. Menyiapkan Firebase Service Account
1. Buka [Firebase Console](https://console.firebase.google.com/) pada proyek B-Care Anda.
2. Masuk ke **Project Settings** > tab **Service accounts**.
3. Klik tombol **Generate new private key** dan unduh file JSON kredensial.
4. Simpan file tersebut di folder `C:\B-CARE\backend\` (misalnya diberi nama `service_account.json`).
5. Pastikan nama file tersebut telah terdaftar di `.gitignore` agar tidak ter-commit ke Git repository.

### 2. Mengisi File `.env`
Salin template `.env.example` menjadi `.env`:

```powershell
Copy-Item .env.example .env
```

Buka file `backend/.env` dan sesuaikan nilainya:

```env
# -------------------------------------------------------------
# 1. Kredensial SATUSEHAT Sandbox (Kemenkes DTO)
# -------------------------------------------------------------
SATUSEHAT_CLIENT_ID=your_client_id_here
SATUSEHAT_CLIENT_SECRET=your_client_secret_here
SATUSEHAT_ORGANIZATION_ID=your_organization_id_here
SATUSEHAT_AUTH_URL=https://api-satusehat-stg.dto.kemkes.go.id/oauth2/v1/accesstoken
SATUSEHAT_BASE_URL=https://api-satusehat-stg.dto.kemkes.go.id/fhir-r4/v1

# -------------------------------------------------------------
# 2. Konfigurasi Firebase
# -------------------------------------------------------------
FIREBASE_PROJECT_ID=b-care-4c41d
FIREBASE_SERVICE_ACCOUNT_PATH=service_account.json

# -------------------------------------------------------------
# 3. Otomatisasi Pemantau SATUSEHAT (Watcher)
# -------------------------------------------------------------
# Aktifkan fitur otomatis (true / false)
SATUSEHAT_AUTO_ENABLED=false

# Batas waktu pendaftaran akun yang diproses (ISO 8601 UTC)
SATUSEHAT_AUTO_SINCE=2026-11-28T00:00:00Z

# Mode uji coba tanpa eksekusi nyata (true / false)
SATUSEHAT_AUTO_DRYRUN=true
```

> ⚠️ **CATATAN PENTING KEAMANAN**:
> - File `.env` dan file kunci JSON Service Account telah diabaikan oleh `.gitignore`.
> - **JANGAN PERNAH** membagikan atau mengunggah nilai Client Secret, Access Token, NIK, atau Service Account ke repository publik.

---

## 🚀 Cara Menjalankan Server

Jalankan perintah berikut di folder `C:\B-CARE\backend`:

```powershell
python app.py
```

Server akan aktif di:
- Localhost: `http://127.0.0.1:8000`
- Jaringan Wi-Fi/LAN: `http://<IP-KOMPUTER-ANDA>:8000`

> ⚠️ **CATATAN SINGLE INSTANCE**: Hanya **SATU** instance backend yang boleh menjalankan watcher aktif (`SATUSEHAT_AUTO_ENABLED=true`) untuk mencegah pemrosesan ganda pada database yang sama.

---

## 🧪 Cara Menjalankan Unit Test (pytest)

Seluruh logika autentikasi, sinkronisasi, validasi, otorisasi, idempotensi, dan KNN diuji menggunakan mock HTTP & mock Firestore tanpa memanggil server eksternal:

```powershell
pytest backend/test_satusehat.py -v
```

Pengujian unit test mencakup 24 skenario wajib:
1. Pasien sudah ditemukan via GET → tidak melakukan POST → IHS tersimpan → HTTP 200.
2. Pasien belum ditemukan via GET → POST berhasil → IHS tersimpan → HTTP 201.
3. GET timeout → tidak melakukan POST.
4. GET HTTP error → tidak menganggap pasien tidak ditemukan.
5. POST gagal → IHS lama tidak berubah.
6. Penyimpanan Firebase gagal → status parsial (`partial_success`, HTTP 500).
7. Data pasien belum lengkap → tidak memanggil SATUSEHAT (`data_belum_lengkap`, HTTP 422).
8. Gender `perempuan` / `female` dipetakan menjadi `female`.
9. Gender `laki-laki` / `male` dipetakan menjadi `male`.
10. Konversi tanggal lahir Timestamp / datetime ke zona waktu Asia/Jakarta (UTC+7) tanpa bergeser hari.
11. Akun lama sebelum `SATUSEHAT_AUTO_SINCE` diabaikan oleh pemantau.
12. Role `admin` dan `petugas` tidak diproses oleh pemantau otomatis.
13. Mode Dry-run tidak memanggil SATUSEHAT dan tidak menulis ke Firestore.
14. Idempotensi berdasarkan keberadaan `ihsNumber` berjalan benar.
15. Kunci per UID mencegah dua proses sinkronisasi bersamaan pada pasien yang sama.
16. Retry pada antrean pemantau otomatis dibatasi maksimal 5 kali.
17. Endpoint `POST /satusehat/sync-me` memerlukan Firebase ID Token.
18. Endpoint `POST /satusehat/sync-me` mengambil UID dari token, bukan body request.
19. Pengguna biasa menerima HTTP 403 pada endpoint pencarian Patient.
20. HANYA field `ihsNumber` yang diperbarui di Firestore.
21. Tidak ada koleksi `satusehat_pasien` atau subkoleksi baru yang dibuat.
22. Tidak ada field status, error, waktu sync, atau retry yang ditulis ke Firebase.
23. Endpoint KNN lama tetap berfungsi normal.
24. Token caching, auto-refresh 60 detik sebelum kedaluwarsa, dan retry 1x saat 401.

---

## 🔍 Pengujian Mode Dry-Run

Untuk menguji deteksi akun tanpa memanggil API SATUSEHAT nyata dan tanpa menulis ke Firestore:
1. Atur pada `.env`:
   ```env
   SATUSEHAT_AUTO_ENABLED=true
   SATUSEHAT_AUTO_SINCE=2026-11-01T00:00:00Z
   SATUSEHAT_AUTO_DRYRUN=true
   ```
2. Jalankan backend: `python app.py`.
3. Tambahkan pengguna baru atau perbarui profil di aplikasi B-Care.
4. Periksa log terminal: backend akan menampilkan:
   ```text
   [DRY-RUN] Akun memenuhi syarat sinkronisasi otomatis: uid=<uid_pengguna> (tanpa panggilan API atau penulisan Firestore).
   ```

---

## 🔁 Mekanisme Retry di Memori Backend

Karena Firebase **HANYA** diizinkan menyimpan field `ihsNumber`, seluruh antrean percobaan ulang (retry) jika terjadi kegagalan jaringan sementara dikelola secara sementara di memori RAM backend (`satusehat_watcher.py`):
- Maksimal retry: **5 kali**.
- Jeda antar percobaan: minimal **60 detik**.
- Pemeriksaan ulang periodik: setiap **10 menit**.
- Kesalahan permanen (seperti data identitas belum lengkap atau NIK salah format) tidak diulang secara otomatis.
- **Dampak Restart Backend**: Jika server backend dimatikan atau di-restart, informasi antrean retry di memori akan tereset. Namun, saat akun diproses kembali, sistem selalu melakukan `GET by NIK` terlebih dahulu sehingga proses tetap aman, idempotent, dan tidak menimbulkan duplikasi data.

---

## 📡 Daftar Endpoint API

### A. Endpoint SATUSEHAT Sandbox

#### 1. `POST /satusehat/sync-me` (Untuk Pengguna yang Sedang Login)
- **Otorisasi**: Wajib header `Authorization: Bearer <Firebase_ID_Token>`.
- **Fungsi**: Mensinkronkan data profil pengguna yang sedang login ke SATUSEHAT secara aman. UID diambil langsung dari token terverifikasi.
- **Rate Limit**: Minimal 60 detik per UID (mengembalikan HTTP 429 jika dipanggil terlalu cepat).
- **Status Kode Respons**:
  - `200 OK`: Pasien sudah memiliki IHS Number di Firebase atau ditemukan via GET di SATUSEHAT.
  - `201 Created`: Pasien baru berhasil didaftarkan via POST ke SATUSEHAT.
  - `422 Unprocessable Entity`: Data identitas (NIK, tanggal lahir, nama, jenis kelamin) belum lengkap.
  - `429 Too Many Requests`: Terkena batas rate limit 60 detik.
  - `500 / 502 / 504`: Gangguan koneksi atau API SATUSEHAT.

#### 2. `GET /satusehat/health`
- **Otorisasi**: Wajib header `Authorization: Bearer <Firebase_ID_Token>`.
- **Fungsi**: Memeriksa koneksi OAuth 2.0 ke SATUSEHAT Sandbox. Tidak pernah menampilkan token.

#### 3. `GET /satusehat/patient?nik=<16_digit_nik>` (Admin & Petugas Saja)
- **Otorisasi**: Wajib token Firebase dengan role `admin` atau `petugas`.
- **Fungsi**: Mencari data pasien di SATUSEHAT berdasarkan 16 digit NIK.

#### 4. `GET /satusehat/patient/<ihs_number>` (Admin & Petugas Saja)
- **Otorisasi**: Wajib token Firebase dengan role `admin` atau `petugas`.
- **Fungsi**: Mengambil profil pasien berdasarkan IHS Number.

#### 5. `POST /satusehat/patient` (Admin & Petugas Saja)
- **Otorisasi**: Wajib token Firebase dengan role `admin` atau `petugas`.
- **Fungsi**: Mendaftarkan pasien secara manual (idempotent via GET by NIK).

---

### B. Endpoint KNN Deteksi Dini Kanker Payudara (Publik / Tanpa Token)
- `GET /health` : Cek status kesehatan server (`{"status": "ok"}`).
- `GET /jumlah-data` : Jumlah dataset aktif saat ini.
- `POST /prediksi` : Melakukan prediksi stadium kanker payudara (13 fitur klinis).
- `POST /reset-dataset` : Mengembalikan dataset ke master original (476 data).

---

## 🧪 Skrip Pengujian PowerShell dengan Format Hasil Rapi

Berikut adalah skrip pengujian PowerShell untuk menguji endpoint `sync-me` dan menampilkan format hasil yang rapi:

```powershell
# =============================================================
# PENGUJIAN SINKRONISASI SATUSEHAT VIA POWERSHELL
# =============================================================

# 1. Masukkan Firebase ID Token Anda
$idToken = "PASTE_FIREBASE_ID_TOKEN_DI_SINI"

$headers = @{
    "Authorization" = "Bearer $idToken"
    "Content-Type"  = "application/json"
}

try {
    # Panggil endpoint sync-me
    $response = Invoke-RestMethod -Uri "http://127.0.0.1:8000/satusehat/sync-me" -Method Post -Headers $headers

    Write-Host "====================================" -ForegroundColor Cyan
    Write-Host "     HASIL SINKRONISASI SATUSEHAT   " -ForegroundColor Cyan
    Write-Host "====================================" -ForegroundColor Cyan

    if ($response.source -eq "GET" -or $response.source -eq "CACHE") {
        Write-Host "Status       : 200 OK" -ForegroundColor Green
        Write-Host "Keterangan   : $($response.message)" -ForegroundColor Green
        Write-Host "IHS Number   : $($response.ihs_number)" -ForegroundColor Yellow
        Write-Host "Sumber       : $($response.source) SATUSEHAT" -ForegroundColor Gray
        Write-Host "POST         : Tidak dilakukan" -ForegroundColor Gray
    }
    elseif ($response.source -eq "POST") {
        Write-Host "Status       : 201 Created" -ForegroundColor Green
        Write-Host "Keterangan   : $($response.message)" -ForegroundColor Green
        Write-Host "IHS Number   : $($response.ihs_number)" -ForegroundColor Yellow
        Write-Host "Sumber       : POST SATUSEHAT" -ForegroundColor Gray
    }
    else {
        Write-Host "Status       : Sukses" -ForegroundColor Green
        Write-Host "Keterangan   : $($response.message)" -ForegroundColor Green
        Write-Host "IHS Number   : $($response.ihs_number)" -ForegroundColor Yellow
    }

    Write-Host "====================================" -ForegroundColor Cyan
}
catch {
    $statusCode = $_.Exception.Response.StatusCode.value__
    $errorJson = $_.ErrorDetails.Message | ConvertFrom-Json -ErrorAction SilentlyContinue

    Write-Host "====================================" -ForegroundColor Red
    Write-Host "     HASIL SINKRONISASI SATUSEHAT   " -ForegroundColor Red
    Write-Host "====================================" -ForegroundColor Red
    Write-Host "Status       : ERROR (HTTP $statusCode)" -ForegroundColor Red
    if ($errorJson) {
        Write-Host "Keterangan   : $($errorJson.message)" -ForegroundColor Red
    } else {
        Write-Host "Keterangan   : $($_.Exception.Message)" -ForegroundColor Red
    }
    Write-Host "====================================" -ForegroundColor Red
}
```

---

## ⚡ Langkah Mengaktifkan Sinkronisasi Otomatis Nyata

Setelah pengujian unit test dan dry-run selesai serta disetujui:
1. Pastikan file `service_account.json` sudah berada di folder `backend/`.
2. Buka file `backend/.env` dan ubah konfigurasi:
   ```env
   SATUSEHAT_AUTO_ENABLED=true
   SATUSEHAT_AUTO_DRYRUN=false
   SATUSEHAT_AUTO_SINCE=2026-11-28T00:00:00Z
   ```
3. Restart backend Flask: `python app.py`.
4. Backend akan secara otomatis memantau pendaftaran pengguna baru, melakukan debounce 5 detik, memeriksa kelengkapan identitas, memanggil `GET by NIK` ke SATUSEHAT, mendaftarkan via `POST` jika belum ada, dan menyimpan **HANYA** `ihsNumber` ke dokumen `users/{uid}` di Firestore.
