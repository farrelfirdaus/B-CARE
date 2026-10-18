// ============================================================================
// HAPUS SEBELUM PRODUKSI / REMOVE BEFORE PRODUCTION
// ============================================================================
// File ini HANYA digunakan untuk keperluan pengujian sementara selama tahap
// pengembangan (development) sebelum Firebase Authentication dan Cloud Firestore
// diintegrasikan. Jangan pernah menyertakan file atau kredensial ini dalam build
// produksi rilis.
// ============================================================================

class AdminDevConstants {
  AdminDevConstants._();

  /// Email akun admin development mock (HAPUS SEBELUM PRODUKSI)
  static const String devAdminEmail = 'admin12345@gmail.com';

  /// Password akun admin development mock (HAPUS SEBELUM PRODUKSI)
  static const String devAdminPassword = 'admin12345';
}
