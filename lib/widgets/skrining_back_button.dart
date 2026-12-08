import 'package:flutter/material.dart';

/// Tombol Panah Kembali bersama yang disalin persis dari [SkriningRiwayatScreen].
/// - Ukuran lingkaran: 38 x 38
/// - Warna latar: putih (Colors.white)
/// - Bayangan: black alpha 0.08, blurRadius 6, offset (0, 2)
/// - Ikon: Icons.chevron_left_rounded, ukuran 26, warna #BD4560
/// - Area sentuh: InkWell dengan borderRadius 20
class SkriningBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color iconColor;

  const SkriningBackButton({
    super.key,
    this.onPressed,
    this.backgroundColor = Colors.white,
    this.iconColor = const Color(0xFFBD4560),
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed ?? () => Navigator.maybePop(context),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.chevron_left_rounded,
          color: iconColor,
          size: 26,
        ),
      ),
    );
  }
}
