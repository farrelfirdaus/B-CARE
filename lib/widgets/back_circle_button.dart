import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Tombol kembali berbentuk lingkaran soft pink (48dp) dengan chevron panah putih
class BackCircleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color iconColor;
  final double size;

  const BackCircleButton({
    super.key,
    this.onPressed,
    this.backgroundColor = AppColors.softPinkCircle,
    this.iconColor = Colors.white,
    this.size = 48.0,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      elevation: 1.5,
      shadowColor: backgroundColor.withAlpha(50),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Icon(
              Icons.chevron_left_rounded,
              size: 28,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}
