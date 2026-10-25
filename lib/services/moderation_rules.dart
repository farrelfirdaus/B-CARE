/// Model hasil pemeriksaan moderasi otomatis konten
class ModerationResult {
  final bool isFlagged;
  final String? category;
  final String? severity; // "blocked" atau "review"
  final String? reason; // Teks yang tampil di admin

  const ModerationResult({
    required this.isFlagged,
    this.category,
    this.severity,
    this.reason,
  });

  bool get isBlocked => isFlagged && severity == 'blocked';
  bool get isReview => isFlagged && severity == 'review';
  bool get isSafe => !isFlagged;

  static const safe = ModerationResult(isFlagged: false);
}

/// Aturan pemeriksaan moderasi otomatis untuk konten postingan komunitas.
/// Menggunakan pencocokan kata utuh (\b), case-insensitive, dan mencegah salah tangkap
/// pada konten positif/edukasi seperti anjuran periksa ke dokter atau SADARI.
class ModerationRules {
  ModerationRules._();

  // ─── 1. Promosi / Penjualan (Severity: "blocked") ─────────────────────────
  static final RegExp _urlRegex = RegExp(
    r'(?:https?://|www\.)[^\s]+|\b(?:wa\.me|bit\.ly|t\.me|linktr\.ee)/[^\s]+',
    caseSensitive: false,
  );

  static final RegExp _phoneRegex = RegExp(
    r'\b(?:(?:\+?62)|0)8[0-9\-\s]{7,13}[0-9]\b',
    caseSensitive: false,
  );

  static final RegExp _promoKeywordsRegex = RegExp(
    r'\b(?:jual\s+obat|jual|beli|hubungi|promo|diskon|order|whatsapp|kontak)\b',
    caseSensitive: false,
  );

  // ─── 2. Kata Kasar / SARA / Ujaran Kebencian (Severity: "blocked") ─────────
  static final RegExp _hateSpeechRegex = RegExp(
    r'\b(?:anjing|babi|bangsat|kontol|memek|bajingan|tolol|goblok|bego|tai|idiot|kampret|brengsek)\b',
    caseSensitive: false,
  );

  // ─── 3. Klaim Medis Menyesatkan (Severity: "review") ──────────────────────
  // Dicocokkan frasa utuh agar anjuran "periksa ke dokter" atau "SADARI" tetap aman lolos.
  static final RegExp _medicalClaimRegex = RegExp(
    r'\b(?:pasti\s+sembuh|tanpa\s+dokter|tidak\s+perlu\s+kemoterapi|tanpa\s+kemoterapi|obat\s+herbal\s+menyembuhkan\s+kanker|tidak\s+perlu\s+operasi|tanpa\s+operasi|tidak\s+perlu\s+dokter|100%\s*sembuh|dijamin\s+sembuh|ramuan\s+ajaib)\b',
    caseSensitive: false,
  );

  /// Memeriksa teks postingan dan mengembalikan [ModerationResult].
  static ModerationResult checkContent(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return ModerationResult.safe;

    // 1. Cek promosi / penjualan -> blocked
    if (_urlRegex.hasMatch(clean) ||
        _phoneRegex.hasMatch(clean) ||
        _promoKeywordsRegex.hasMatch(clean)) {
      return const ModerationResult(
        isFlagged: true,
        category: 'promosi',
        severity: 'blocked',
        reason: 'Terdeteksi promosi/penjualan (kontak/tautan/penawaran produk)',
      );
    }

    // 2. Cek kata kasar / SARA / ujaran kebencian -> blocked
    if (_hateSpeechRegex.hasMatch(clean)) {
      return const ModerationResult(
        isFlagged: true,
        category: 'kata_kasar',
        severity: 'blocked',
        reason: 'Terdeteksi kata kasar, SARA, atau ujaran kebencian',
      );
    }

    // 3. Cek klaim medis menyesatkan -> review
    if (_medicalClaimRegex.hasMatch(clean)) {
      return const ModerationResult(
        isFlagged: true,
        category: 'klaim_medis',
        severity: 'review',
        reason: 'Klaim medis berpotensi menyesatkan atau tanpa pengawasan dokter',
      );
    }

    return ModerationResult.safe;
  }
}
