import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

/// Tombol utama berbentuk pill solid rose-crimson dengan teks putih tebal
class PrimaryPillButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double height;
  final Color backgroundColor;
  final Color textColor;
  final Widget? icon;

  const PrimaryPillButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.height = 50.0,
    this.backgroundColor = AppColors.primaryRose,
    this.textColor = Colors.white,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          disabledBackgroundColor: const Color(0xFFE5E5E8),
          disabledForegroundColor: const Color(0xFF9E9E9E),
          elevation: (onPressed == null || isLoading) ? 0 : 2,
          shadowColor: AppColors.pinkCardShadow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    icon!,
                    const SizedBox(width: 8),
                  ],
                  Text(
                    text,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                      color: textColor,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Tombol sekunder berbentuk pill outlined
class OutlinedPillButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double height;
  final Color borderColor;
  final Color textColor;
  final Color backgroundColor;
  final Widget? leading;

  const OutlinedPillButton({
    super.key,
    required this.text,
    this.onPressed,
    this.height = 50.0,
    this.borderColor = AppColors.primaryRose,
    this.textColor = AppColors.primaryRose,
    this.backgroundColor = Colors.white,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          side: BorderSide(color: borderColor, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 10),
            ],
            Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
