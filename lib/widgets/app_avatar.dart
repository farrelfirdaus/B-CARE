import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../theme/app_theme.dart';

/// Widget Avatar Pengguna B-Care yang aman:
/// - Jika avatarUrl ada dan valid, menampilkan gambar (NetworkImage atau AssetImage).
/// - Jika avatarUrl null / kosong atau gagal dimuat, menampilkan inisial nama di child.
/// - Menghindari assertion error CircleAvatar: 'backgroundImage != null || onBackgroundImageError == null'.
class AppAvatar extends StatefulWidget {
  final AppUser user;
  final double radius;
  final double? fontSize;
  final Color? backgroundColor;
  final Color? textColor;

  const AppAvatar({
    super.key,
    required this.user,
    this.radius = 20,
    this.fontSize,
    this.backgroundColor,
    this.textColor,
  });

  @override
  State<AppAvatar> createState() => _AppAvatarState();
}

class _AppAvatarState extends State<AppAvatar> {
  bool _hasError = false;

  @override
  void didUpdateWidget(covariant AppAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.avatarUrl != widget.user.avatarUrl) {
      _hasError = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final avatarUrl = widget.user.avatarUrl.trim();
    final hasValidAvatar = avatarUrl.isNotEmpty && !_hasError;
    final initials = widget.user.initials.isNotEmpty
        ? widget.user.initials
        : (widget.user.name.trim().isNotEmpty
            ? widget.user.name.trim()[0].toUpperCase()
            : 'U');

    ImageProvider? imageProvider;
    if (hasValidAvatar) {
      if (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://')) {
        imageProvider = NetworkImage(avatarUrl);
      } else {
        imageProvider = AssetImage(avatarUrl);
      }
    }

    return CircleAvatar(
      radius: widget.radius,
      backgroundColor: widget.backgroundColor ?? AppTheme.softPinkBg,
      backgroundImage: hasValidAvatar ? imageProvider : null,
      onBackgroundImageError: hasValidAvatar
          ? (_, _) {
              if (mounted) {
                setState(() {
                  _hasError = true;
                });
              }
            }
          : null,
      child: !hasValidAvatar
          ? Text(
              initials,
              style: TextStyle(
                color: widget.textColor ?? AppTheme.primaryPinkDark,
                fontWeight: FontWeight.bold,
                fontSize: widget.fontSize ?? (widget.radius * 0.7),
              ),
            )
          : null,
    );
  }
}
