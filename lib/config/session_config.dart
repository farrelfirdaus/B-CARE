/// Konfigurasi durasi timeout sesi saat aplikasi berada di latar belakang.
/// Pengguna (admin maupun user) yang sedang login wajib login ulang jika aplikasi
/// berada di latar belakang lebih dari durasi ini.
const Duration kSessionTimeout = Duration(minutes: 5);
