import 'package:flutter/material.dart';
import 'auth_back_button.dart';
import 'auth_styles.dart';

/// Tombol kembali berbentuk lingkaran soft pink diameter 30dp dengan ikon panah putih
/// Alias/kompatibilitas dengan [AuthBackButton]
class BackCircleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color iconColor;
  final double size;

  const BackCircleButton({
    super.key,
    this.onPressed,
    this.backgroundColor = AuthColors.backButtonBg,
    this.iconColor = Colors.white,
    this.size = 30.0,
  });

  @override
  Widget build(BuildContext context) {
    return AuthBackButton(onPressed: onPressed);
  }
}
