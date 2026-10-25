import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../services/community_service.dart';
import '../widgets/app_avatar.dart';
import '../widgets/confirm_delete_dialog.dart';

/// Halaman Detail Postingan Laporan di sisi Petugas (Admin)
class LaporanDetailScreen extends StatelessWidget {
  final PostModel post;

  const LaporanDetailScreen({
    super.key,
    required this.post,
  });

  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _magenta = Color(0xFFBD4560);
  static const Color _pinkPucatButton = Color(0xFFE89BA8);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  /// Ekstraksi 2 huruf inisial dari nama pengguna
  String _getInitials(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return 'BC';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    if (clean.length >= 2) {
      return clean.substring(0, 2).toUpperCase();
    }
    return clean[0].toUpperCase();
  }

  Future<void> _confirmDelete(BuildContext context) async {
    try {
      final confirmed = await ConfirmDeleteDialog.show(
        context,
        barrierDismissible: false,
        title: 'Hapus postingan?',
        message:
            'Postingan dari ${post.namaPengguna} akan dihapus dan tidak tampil lagi di komunitas.',
        confirmText: 'Hapus',
        cancelText: 'Batal',
        confirmColor: const Color(0xFFD32F2F),
        onConfirm: () async {
          await Provider.of<CommunityService>(context, listen: false)
              .hapusPostingan(post.id);
        },
      );

      if (confirmed == true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Postingan berhasil dihapus'),
            backgroundColor: Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus postingan: $e'),
            backgroundColor: const Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _confirmAbaikan(BuildContext context) async {
    try {
      final isHeld = post.isHeld;
      final confirmed = await ConfirmDeleteDialog.show(
        context,
        barrierDismissible: false,
        title: isHeld ? 'Setujui postingan?' : 'Abaikan laporan?',
        message: isHeld
            ? 'Postingan akan ditayangkan di komunitas dan laporan ditandai selesai.'
            : 'Postingan tetap tampil di komunitas dan laporan ditandai selesai.',
        confirmText: isHeld ? 'Setujui' : 'Abaikan',
        cancelText: 'Batal',
        confirmColor: _magenta,
        onConfirm: () async {
          await Provider.of<CommunityService>(context, listen: false)
              .abaikanLaporan(post.id);
        },
      );

      if (confirmed == true && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isHeld
                ? 'Postingan berhasil disetujui dan ditayangkan'
                : 'Laporan berhasil diabaikan'),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengabaikan laporan: $e'),
            backgroundColor: const Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final initials = _getInitials(post.namaPengguna);
    final count = post.jumlahLaporan;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildPillAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Teks merah bold "Dilaporkan X kali"
            Text(
              'Dilaporkan $count kali',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFFD32F2F),
              ),
            ),

            const SizedBox(height: 14),

            // 2. Card postingan: border pink tipis, rounded, berisi avatar inisial, nama pengguna, dan isi cerita
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF9FA),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _cardBorderColor, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: _primaryPink.withAlpha(12),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Avatar: foto jika ada, atau lingkaran pink inisial 2 huruf jika tidak ada
                      AppAvatar(
                        user: post.author,
                        radius: 22,
                        backgroundColor: const Color(0xFFFFF0F3),
                        textColor: _magenta,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          post.namaPengguna,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _textDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: Color(0xFFF3CBD4), height: 1),
                  const SizedBox(height: 12),
                  Text(
                    post.isiCerita,
                    textAlign: TextAlign.justify,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      color: const Color(0xFF333333),
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 3. Kotak pink pucat rounded berisi label "Alasan laporan" dan teks alasan
            ...post.alasanLaporan.map(
              (alasan) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _cardBorderColor, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Alasan laporan',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      alasan,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _magenta,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 4. Dua tombol sejajar: "Abaikan Laporan" dan "Hapus Postingan"
            Row(
              children: [
                // Tombol "Abaikan Laporan" (pink pucat, teks putih bold, rounded)
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _confirmAbaikan(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _pinkPucatButton,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        'Abaikan Laporan',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Tombol "Hapus Postingan" (magenta solid, teks putih bold, rounded)
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => _confirmDelete(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _magenta,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        'Hapus Postingan',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// AppBar pill pink dengan tombol back dan judul "Detail Postingan"
  PreferredSizeWidget _buildPillAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(68),
      child: SafeArea(
        bottom: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _primaryPink,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: _primaryPink.withAlpha(80),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: _primaryPink,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'Detail Postingan',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 32),
            ],
          ),
        ),
      ),
    );
  }
}
