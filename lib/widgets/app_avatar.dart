import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/preference_service.dart';
import '../theme/app_theme.dart';

/// Widget Avatar Pengguna B-Care yang aman:
/// - Jika avatarUrl ada dan valid, menampilkan gambar (NetworkImage atau AssetImage).
/// - Jika avatarUrl null / kosong atau gagal dimuat, menampilkan inisial nama di child.
/// - Terhubung secara realtime dengan PreferenceService.userNotifier untuk akun aktif.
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
  String? _lastTrackedUrl;

  @override
  void initState() {
    super.initState();
    PreferenceService.instance.userNotifier.addListener(_onUserChanged);
  }

  @override
  void dispose() {
    PreferenceService.instance.userNotifier.removeListener(_onUserChanged);
    super.dispose();
  }

  void _onUserChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant AppAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.avatarUrl != widget.user.avatarUrl) {
      _hasError = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    User? fbUser;
    try {
      fbUser = FirebaseAuth.instance.currentUser;
    } catch (_) {}

    final currentUser = PreferenceService.instance.currentUser;

    // Cek apakah avatar ini milik akun yang sedang login
    final bool isCurrentUser = (fbUser != null && widget.user.id == fbUser.uid) ||
        widget.user.id == 'guest' ||
        widget.user.id == 'current_user' ||
        (widget.user.name.trim().isNotEmpty &&
            currentUser.fullName.trim().isNotEmpty &&
            widget.user.name.trim().toLowerCase() ==
                currentUser.fullName.trim().toLowerCase());

    // Ambil URL avatar: jika akun aktif, gunakan currentUser.photoUrl secara realtime
    final String rawUrl = isCurrentUser
        ? (currentUser.photoUrl?.trim() ?? '')
        : widget.user.avatarUrl.trim();

    // Abaikan gambar dummy lama 'carmenita_lestari.png' agar fallback ke inisial
    final String avatarUrl = rawUrl.contains('carmenita_lestari') ? '' : rawUrl;

    if (_lastTrackedUrl != avatarUrl) {
      _lastTrackedUrl = avatarUrl;
      _hasError = false;
    }

    final hasValidAvatar = avatarUrl.isNotEmpty && !_hasError;

    // Ambil inisial nama
    final initials = isCurrentUser
        ? currentUser.initials
        : (widget.user.initials.isNotEmpty
            ? widget.user.initials
            : (widget.user.name.trim().isNotEmpty
                ? widget.user.name.trim()[0].toUpperCase()
                : 'U'));

    ImageProvider? imageProvider;
    if (hasValidAvatar) {
      if (avatarUrl.startsWith('http://') || avatarUrl.startsWith('https://')) {
        imageProvider = NetworkImage(avatarUrl);
      } else if (avatarUrl.startsWith('assets/')) {
        imageProvider = AssetImage(avatarUrl);
      } else {
        final file = File(avatarUrl);
        if (file.existsSync()) {
          imageProvider = FileImage(file);
        } else {
          imageProvider = AssetImage(avatarUrl);
        }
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
