# B-Care Backend (Flask API)

Backend API berbasis Flask untuk aplikasi **B-Care** (Deteksi Dini & Skrining Kanker Payudara). Menggunakan model machine learning K-Nearest Neighbors (KNN, k=3) dan MinMaxScaler yang dilatih langsung dari `dataset_master.csv`.

---

## 📋 Fitur Utama
1. **Model Aktif Dinamis**: Dibangun langsung dari `dataset_master.csv` di memori saat aplikasi dijalankan (tanpa bergantung pada `.pkl`).
2. **Auto Backup Dataset**: Otomatis mencadangkan 476 data asli ke `dataset_master_original.csv` saat pertama kali server dijalankan.
3. **Penyimpanan Terenkoding & Continuous Learning**: Setiap request prediksi yang berhasil akan menambahkan 13 fitur terenkoding + hasil prediksi ke `dataset_master.csv`, kemudian model langsung dilatih ulang secara otomatis.
4. **Keamanan & Privasi Data**: Tidak menyimpan data identitas pengguna (nama, nomor HP, email).
5. **Thread-Safe**: Menggunakan `threading.Lock()` untuk mencegah korupsi data saat menangani request bersamaan.
6. **Akses Jaringan**: Dijalankan pada `0.0.0.0:8000` sehingga dapat diakses oleh perangkat seluler (Flutter) dalam jaringan Wi-Fi yang sama.

---

## 🛠️ Persyaratan Sistem
- Python 3.14+ (atau 3.10+)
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

---

## 🚀 Cara Menjalankan Server
Jalankan perintah berikut di folder `backend`:

```powershell
python app.py
```

Server akan aktif di:
- Localhost: `http://127.0.0.1:8000`
- Jaringan Wi-Fi/LAN: `http://<IP-KOMPUTER-ANDA>:8000`

---

## 📡 Daftar Endpoint API

### 1. `GET /health`
Mengecek status kesehatan server.
- **Response**: `{"status": "ok"}`

### 2. `GET /jumlah-data`
Menampilkan jumlah total baris data pada `dataset_master.csv`.
- **Response**: `{"jumlah_data": 476}`

### 3. `POST /prediksi`
Melakukan prediksi skrining kanker payudara.
- **Headers**: `Content-Type: application/json`
- **Request Body (JSON)**:
```json
{
  "imt": 20.2,
  "usia": 45,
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
```
- **Response 200 OK**:
```json
{
  "hasil_kode": 0,
  "hasil": "Stadium Awal"
}
```
- **Response 422 Unprocessable Entity**: Jika ada field yang kurang atau nilai tidak dikenali.

### 4. `POST /reset-dataset`
Mengembalikan `dataset_master.csv` ke isi file cadangan `dataset_master_original.csv` (476 data) dan melatih ulang model aktif.
- **Response 200 OK**:
```json
{
  "status": "success",
  "message": "Dataset berhasil dikembalikan ke dataset_master_original.csv dan model telah diperbarui.",
  "jumlah_data": 476
}
```

---

## 🧪 Contoh Pengujian dengan PowerShell

```powershell
# 1. Cek jumlah data awal (476)
Invoke-RestMethod -Uri "http://127.0.0.1:8000/jumlah-data" -Method Get

# 2. Kirim request prediksi contoh
$body = @{
    imt = 20.2
    usia = 45
    riwayat_keluarga = "Tidak"
    riwayat_payudara_sebelumnya = "Tidak"
    nyeri_payudara = "Tidak"
    benjolan_payudara = "Ya"
    benjolan_ketiak = "Tidak"
    perubahan_bentuk_ukuran = "Tidak"
    cairan_puting = "Tidak"
    perubahan_puting = "Tidak"
    kelainan_kulit = "Tidak"
    status_lokalis = "Unilateral"
    ukuran_tumor = "<=2"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://127.0.0.1:8000/prediksi" -Method Post -ContentType "application/json" -Body $body

# 3. Cek jumlah data setelah prediksi (477)
Invoke-RestMethod -Uri "http://127.0.0.1:8000/jumlah-data" -Method Get

# 4. Reset dataset kembali ke data master awal (476)
Invoke-RestMethod -Uri "http://127.0.0.1:8000/reset-dataset" -Method Post
```
