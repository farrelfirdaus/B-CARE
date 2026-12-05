import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/community_report.dart';
import '../models/post.dart';
import '../providers/post_provider.dart';
import '../widgets/app_avatar.dart';
import '../widgets/artikel_common.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/post_image_view.dart';
import 'post_detail_screen.dart';

/// Halaman Daftar Konten yang Dilaporkan (Sisi Admin)
class LaporanKomunitasScreen extends StatefulWidget {
  const LaporanKomunitasScreen({super.key});

  @override
  State<LaporanKomunitasScreen> createState() => _LaporanKomunitasScreenState();
}

class _LaporanKomunitasScreenState extends State<LaporanKomunitasScreen> {
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _crimson = Color(0xFFD32F2F);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);
  static const Color _cardBg = Color(0xFFFFF9FA);
  static const Color _tintBg = Color(0xFFFFF0F3);

  String _formatWibTime(DateTime dt) {
    final wib = dt.toUtc().add(const Duration(hours: 7));
    final day = wib.day.toString().padLeft(2, '0');
    final month = wib.month.toString().padLeft(2, '0');
    final year = wib.year;
    final hour = wib.hour.toString().padLeft(2, '0');
    final minute = wib.minute.toString().padLeft(2, '0');

    final diff = DateTime.now().difference(dt);
    String relative;
    if (diff.inMinutes < 1) {
      relative = 'Baru saja';
    } else if (diff.inMinutes < 60) {
      relative = '${diff.inMinutes} mnt lalu';
    } else if (diff.inHours < 24) {
      relative = '${diff.inHours} jam lalu';
    } else {
      relative = '${diff.inDays} hari lalu';
    }

    return '$relative • $hour:$minute WIB, $day-$month-$year';
  }

  Future<void> _handleAbaikanLaporan(String postId, bool isHeld) async {
    try {
      final confirmed = await ConfirmDeleteDialog.show(
        context,
        barrierDismissible: false,
        title: isHeld ? 'Setujui postingan?' : 'Tandai selesai laporan?',
        message: isHeld
            ? 'Postingan akan ditayangkan di komunitas dan laporan ditandai selesai.'
            : 'Laporan akan ditandai selesai dan postingan tetap tampil di komunitas.',
        confirmText: isHeld ? 'Setujui' : 'Tandai Selesai',
        cancelText: 'Batal',
        confirmColor: const Color(0xFF2E7D32),
        onConfirm: () async {
          await Provider.of<PostProvider>(context, listen: false)
              .abaikanLaporan(postId);
        },
      );

      if (confirmed == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isHeld
                  ? 'Postingan disetujui dan laporan diselesaikan'
                  : 'Laporan berhasil ditandai selesai',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal memproses laporan: $e',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: _crimson,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _handleHapusPostingan(String postId, String authorName) async {
    try {
      final confirmed = await ConfirmDeleteDialog.show(
        context,
        barrierDismissible: false,
        title: 'Hapus postingan?',
        message:
            'Postingan dari $authorName akan dihapus dan tidak tampil lagi di komunitas.',
        confirmText: 'Hapus',
        cancelText: 'Batal',
        confirmColor: _crimson,
        onConfirm: () async {
          await Provider.of<PostProvider>(context, listen: false)
              .hapusPostingan(postId);
        },
      );

      if (confirmed == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Postingan dan data terkait berhasil dihapus',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: _crimson,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menghapus postingan: $e',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            backgroundColor: _crimson,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PostProvider>();
    final reports = provider.pendingReports;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const ArtikelTopBlobDecoration(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 14),
                _buildHeader(context, reports.length),
                const SizedBox(height: 16),
                Expanded(
                  child: reports.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          itemCount: reports.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 14),
                          itemBuilder: (ctx, index) {
                            final report = reports[index];
                            final post = provider.getPostById(report.postId);
                            return _buildReportItem(context, report, post);
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          ArtikelBackButton(
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Konten Dilaporkan',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: ArtikelColors.textTitle,
                      ),
                    ),
                    if (count > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _crimson,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$count',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  'Tinjau dan kelola laporan dari pengguna',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: ArtikelColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                size: 40,
                color: Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Belum ada laporan',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ArtikelColors.textTitle,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Semua postingan di komunitas aman dan belum ada laporan yang perlu ditinjau.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: ArtikelColors.textMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportItem(
    BuildContext context,
    CommunityReport report,
    Post? post,
  ) {
    final isPostDeleted = post == null || post.isDeleted;
    final isHeld = post?.isHeld ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isHeld ? const Color(0xFFFDE68A) : _cardBorderColor,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Status & Waktu WIB
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF0F3),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: _cardBorderColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.flag_rounded,
                          size: 13,
                          color: _crimson,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          report.status == 'pending' ? 'Tertunda' : report.status,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: _crimson,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isHeld) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.pause_circle_outline_rounded,
                            size: 13,
                            color: Color(0xFFD97706),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Ditahan',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFFB45309),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (isPostDeleted) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        'Post Terhapus',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Waktu relatif & WIB
          Row(
            children: [
              const Icon(
                Icons.access_time_rounded,
                size: 12,
                color: ArtikelColors.textMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  _formatWibTime(report.createdAt),
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: ArtikelColors.textMuted,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Alasan laporan dalam kotak terpadu
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _tintBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _cardBorderColor, width: 0.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Alasan Laporan:',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  report.reason.isNotEmpty ? report.reason : report.category,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: ArtikelColors.textTitle,
                  ),
                ),
                if (report.source == 'user' && report.reportedBy.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Pelapor: ${report.reportedBy}',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: ArtikelColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Preview Postingan
          if (!isPostDeleted && post != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ArtikelColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppAvatar(
                        user: post.author,
                        radius: 14,
                        fontSize: 11,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          post.author.name,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: ArtikelColors.textTitle,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    post.text,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: ArtikelColors.textBody,
                      height: 1.35,
                    ),
                  ),
                  if (post.imageUrl != null && post.imageUrl!.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    PostImageView(
                      imageUrl: post.imageUrl!,
                      maxHeight: 160,
                      borderRadius: 10,
                    ),
                  ],
                ],
              ),
            ),
          ] else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Postingan ini telah dihapus dari komunitas.',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Tombol-tombol Aksi
          Row(
            children: [
              // 1. Tombol Lihat Postingan (hanya jika post belum terhapus)
              if (!isPostDeleted && post != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PostDetailScreen(
                            postId: post.id,
                            isAdmin: true,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.visibility_outlined, size: 16),
                    label: Text(
                      'Lihat',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ArtikelColors.primary,
                      side: const BorderSide(color: ArtikelColors.accent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // 2. Tombol Abaikan / Tandai Selesai
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _handleAbaikanLaporan(
                    report.postId,
                    isHeld,
                  ),
                  icon: Icon(
                    isHeld ? Icons.check_circle_outline : Icons.done_all_rounded,
                    size: 16,
                  ),
                  label: Text(
                    isHeld ? 'Setujui' : 'Selesai',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2E7D32),
                    side: const BorderSide(color: Color(0xFF81C784)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                  ),
                ),
              ),

              // 3. Tombol Hapus Postingan (hanya jika post belum terhapus)
              if (!isPostDeleted && post != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _handleHapusPostingan(
                      post.id,
                      post.author.name,
                    ),
                    icon: const Icon(Icons.delete_outline_rounded, size: 16),
                    label: Text(
                      'Hapus',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _crimson,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 9),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
