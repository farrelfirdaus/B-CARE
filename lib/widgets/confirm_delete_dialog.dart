import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Dialog konfirmasi hapus postingan atau komentar sesuai desain Figma
class ConfirmDeleteDialog extends StatefulWidget {
  final Future<void> Function()? onConfirm;
  final bool isComment;
  final String? title;
  final String? message;
  final String confirmText;
  final String cancelText;
  final Color? confirmColor;

  const ConfirmDeleteDialog({
    super.key,
    this.onConfirm,
    this.isComment = false,
    this.title,
    this.message,
    this.confirmText = 'Hapus',
    this.cancelText = 'Batal',
    this.confirmColor,
  });

  /// Helper statis untuk menampilkan ConfirmDeleteDialog
  /// [isComment] = true untuk komentar, false untuk postingan
  /// Mengembalikan `true` jika penghapusan berhasil dikonfirmasi
  static Future<bool?> show(
    BuildContext context, {
    Future<void> Function()? onConfirm,
    bool isComment = false,
    String? title,
    String? message,
    String confirmText = 'Hapus',
    String cancelText = 'Batal',
    Color? confirmColor,
    bool barrierDismissible = true,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => ConfirmDeleteDialog(
        onConfirm: onConfirm,
        isComment: isComment,
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmColor: confirmColor,
      ),
    );
  }

  @override
  State<ConfirmDeleteDialog> createState() => _ConfirmDeleteDialogState();
}

class _ConfirmDeleteDialogState extends State<ConfirmDeleteDialog> {
  bool _isDeleting = false;

  static const Color _crimson = Color(0xFFD32F2F);
  static const Color _magenta = Color(0xFFBD4560);
  static const Color _softPink = Color(0xFFFFF0F3);
  static const Color _borderPink = Color(0xFFE89BA8);
  static const Color _titleDark = Color(0xFF222222);

  Future<void> _handleDelete() async {
    if (_isDeleting) return;

    if (widget.onConfirm != null) {
      setState(() => _isDeleting = true);
      try {
        await widget.onConfirm!();
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isDeleting = false);
        }
        rethrow;
      }
    } else {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isDeleting,
      child: Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Lingkaran pink lembut berisi icon tanda seru merah/crimson
              Container(
                width: 62,
                height: 62,
                decoration: const BoxDecoration(
                  color: _softPink,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.priority_high_rounded,
                    size: 32,
                    color: widget.confirmColor ?? _crimson,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 2. Judul di tengah persis
              Text(
                widget.title ??
                    (widget.isComment
                        ? 'Yakin menghapus komentar ini?'
                        : 'Yakin menghapus postingan ini?'),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _titleDark,
                  height: 1.35,
                ),
              ),

              if (widget.message != null && widget.message!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  widget.message!,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: const Color(0xFF666666),
                    height: 1.4,
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // 3. Dua tombol dengan lebar sama (equal-width)
              Row(
                children: [
                  // Tombol Cancel (Batal)
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: _isDeleting
                            ? null
                            : () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: _borderPink, width: 1.2),
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          widget.cancelText,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: _magenta,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Tombol Confirm (Hapus / Abaikan)
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _isDeleting ? null : _handleDelete,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.confirmColor ?? _crimson,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor:
                              (widget.confirmColor ?? _crimson).withAlpha(160),
                          disabledForegroundColor: Colors.white70,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: _isDeleting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.confirmText,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
