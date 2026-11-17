import 'package:flutter/material.dart';

/// Konstanta warna, gaya, dan dekorasi khusus modul Admin B-CARE
class AdminColors {
  AdminColors._();

  // Warna Utama (Brand Identity B-CARE)
  static const Color primary = Color(0xFFB5405E);
  static const Color primarySoft = Color(0xFFF0708F);
  static const Color primaryDark = Color(0xFF9E314D);
  static const Color secondaryPink = Color(0xFFE89BA8);
  static const Color accent = Color(0xFFE9A3AE);
  static const Color tint = Color(0xFFFFE3EA);
  static const Color disclaimerBg = Color(0xFFFFF1F4);

  // Border & Dividers
  static const Color border = Color(0xFFF0D9DE);
  static const Color borderLight = Color(0xFFF8E7EB);
  static const Color cardBorder = Color(0xFFF0D9DE);

  // Backgrounds & Surface
  static const Color surface = Colors.white;
  static const Color background = Color(0xFFFDFBFB);
  static const Color cardBgLight = Color(0xFFFAF7F8);
  static const Color cardGradientStart = Color(0xFFFEFAFB);
  static const Color cardGradientEnd = Color(0xFFFFE1E7);

  // Teks
  static const Color textDark = Color(0xFF222222);
  static const Color textTitle = Color(0xFF3A3A3A);
  static const Color textBody = Color(0xFF4A4A4A);
  static const Color textMuted = Color(0xFF8A8A8A);
  static const Color textSubtle = Color(0xFF9E9E9E);

  // Status & Indikator
  static const Color statusGreen = Color(0xFF2E7D32);
  static const Color statusGreenBg = Color(0xFFE8F5E9);
  static const Color statusGreenBorder = Color(0xFFC8E6C9);

  static const Color statusRed = Color(0xFFD32F2F);
  static const Color statusRedBg = Color(0xFFFFEBEE);
  static const Color statusRedBorder = Color(0xFFFFCDD2);

  static const Color statusAmber = Color(0xFFED6C02);
  static const Color statusAmberBg = Color(0xFFFFF4E5);
  static const Color statusAmberBorder = Color(0xFFFFE0B2);

  static const Color statusBlue = Color(0xFF1976D2);
  static const Color statusBlueBg = Color(0xFFE3F2FD);
  static const Color statusBlueBorder = Color(0xFFBBDEFB);

  static const Color statusPurple = Color(0xFF7B1FA2);
  static const Color statusPurpleBg = Color(0xFFF3E5F5);
}

/// Gradasi standar UI Admin B-CARE
class AdminGradients {
  AdminGradients._();

  static const LinearGradient header = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFE89BA8), // pink muda
      Color(0xFFB5405E), // dusty rose/maroon khas B-CARE
    ],
  );

  static const LinearGradient heroCard = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFFEFAFB),
      Color(0xFFFFE1E7),
    ],
  );

  static const LinearGradient buttonPrimary = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFFF0708F),
      Color(0xFFB5405E),
    ],
  );

  static const LinearGradient statCardGreen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFF1F8F3),
      Color(0xFFE3F2E7),
    ],
  );

  static const LinearGradient statCardRed = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFDF2F3),
      Color(0xFFFFE6E8),
    ],
  );
}

/// Nilai Radius standar
class AdminRadius {
  AdminRadius._();

  static const double card = 20.0;
  static const double cardSmall = 16.0;
  static const double pill = 999.0;
  static const double button = 14.0;
  static const double sheet = 30.0;
}

/// Shadow halus untuk kartu admin
class AdminShadows {
  AdminShadows._();

  static List<BoxShadow> get card => [
        BoxShadow(
          color: AdminColors.primary.withValues(alpha: 0.12),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ];

  static List<BoxShadow> get subtle => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get popover => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.10),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}

/// Kelas untuk backward-compatibility jika ada file yang mengimpor AdminDevConstants
class AdminDevConstants {
  AdminDevConstants._();
}
