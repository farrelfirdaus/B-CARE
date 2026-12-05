import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/post.dart';
import '../providers/post_provider.dart';
import '../screens/post_detail_screen.dart';
import '../services/deep_link_service.dart';
import '../widgets/artikel_common.dart';
import '../widgets/confirm_delete_dialog.dart';
import 'app_avatar.dart';
import 'bounce_like_button.dart';
import 'post_image_view.dart';

/// Widget Card Postingan Komunitas B-CARE — Redesign Selaras dengan Skrining & Artikel
class PostCard extends StatelessWidget {
  final Post post;
  final bool isDetail;
  final String currentUserId;
  final bool isAdmin;
  final Future<void> Function(Post post)? onDelete;

  const PostCard({
    super.key,
    required this.post,
    this.isDetail = false,
    this.currentUserId = '',
    this.isAdmin = false,
    this.onDelete,
  });

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return 'Kemarin';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  Future<void> _sharePost(BuildContext context) async {
    final postUrl = DeepLinkHelper.buildPostUrl(post.id);
    try {
      await Share.share(
        '${post.text}\n\nBaca lebih lanjut di Komunitas B-Care:\n$postUrl',
        subject: 'Postingan Komunitas B-Care',
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: postUrl));
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Tautan disalin ke papan klip',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            backgroundColor: ArtikelColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  Future<void> _deletePost(BuildContext context) async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      isComment: false,
      title: isAdmin ? 'Hapus postingan?' : null,
      message: isAdmin
          ? 'Postingan dari ${post.author.name} akan dihapus dan tidak tampil lagi di komunitas.'
          : null,
    );
    if (confirmed != true || !context.mounted) return;

    if (onDelete != null) {
      await onDelete!(post);
      if (isDetail && context.mounted) {
        Navigator.pop(context);
      }
      return;
    }

    final postProvider = context.read<PostProvider>();

    try {
      if (isAdmin) {
        await postProvider.hapusPostingan(post.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Postingan berhasil dihapus',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              backgroundColor: const Color(0xFFD32F2F),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      } else {
        await postProvider.softDeletePost(post.id);
        if (!context.mounted) return;

        final snackBar = SnackBar(
          content: Text(
            'Pesan telah dihapus',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          duration: const Duration(seconds: 6),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF323232),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          action: SnackBarAction(
            label: 'Batalkan',
            textColor: ArtikelColors.primarySoft,
            onPressed: () async {
              try {
                await postProvider.restorePost(post.id);
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Gagal memulihkan: $e',
                        style: GoogleFonts.poppins(),
                      ),
                      backgroundColor: Colors.redAccent,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                }
              }
            },
          ),
        );

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(snackBar);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal menghapus: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
      return;
    }

    if (isDetail && context.mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _reportPost(BuildContext context) async {
    final reasons = [
      {'category': 'promosi', 'label': 'Promosi atau penjualan'},
      {
        'category': 'kata_kasar',
        'label': 'Kata kasar, SARA, atau ujaran kebencian',
      },
      {'category': 'klaim_medis', 'label': 'Informasi medis menyesatkan'},
      {'category': 'lainnya', 'label': 'Lainnya'},
    ];

    final selected = await showModalBottomSheet<Map<String, String>>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Laporkan Postingan',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ArtikelColors.textTitle,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pilih alasan yang paling sesuai:',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: ArtikelColors.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              ...reasons.map(
                (r) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: ArtikelColors.tint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.flag_rounded,
                      color: ArtikelColors.primary,
                      size: 16,
                    ),
                  ),
                  title: Text(
                    r['label']!,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: ArtikelColors.textTitle,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: ArtikelColors.textMuted,
                  ),
                  onTap: () => Navigator.pop(ctx, r),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Konfirmasi Laporan',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        content: Text(
          'Laporkan postingan ini dengan alasan "${selected['label']}"?',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: ArtikelColors.textBody,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ArtikelColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Laporkan',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final postProvider = context.read<PostProvider>();
    try {
      await postProvider.reportPostAsUser(
        postId: post.id,
        category: selected['category']!,
        reason: selected['label']!,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Laporan berhasil dikirim. Terima kasih.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        final isDuplicate = e.toString().contains('sudah pernah');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isDuplicate
                  ? 'Anda sudah melaporkan postingan ini sebelumnya'
                  : 'Gagal mengirim laporan: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor:
                isDuplicate ? const Color(0xFFD97706) : Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  bool get _isOwner =>
      currentUserId.isNotEmpty &&
      (post.author.id == currentUserId ||
          (currentUserId == '5yFEr30QhLhmhYiAYg3ecJ5636J2' &&
              post.author.id == 'user_carmenita') ||
          (currentUserId == 'user_carmenita' &&
              post.author.id == '5yFEr30QhLhmhYiAYg3ecJ5636J2'));

  @override
  Widget build(BuildContext context) {
    final postProvider = context.read<PostProvider>();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ArtikelColors.border, width: 1.2),
        boxShadow: ArtikelColors.subtleCardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          splashColor: ArtikelColors.tint.withValues(alpha: 0.5),
          highlightColor: ArtikelColors.tint.withValues(alpha: 0.25),
          onTap: isDetail
              ? null
              : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PostDetailScreen(
                        postId: post.id,
                        isAdmin: isAdmin,
                      ),
                    ),
                  );
                },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Baris Header: Avatar, Nama, Waktu, Badge B-Care, Menu Titik Tiga
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Avatar bulat dengan border pink tipis
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: ArtikelColors.accent.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                      ),
                      child: AppAvatar(
                        user: post.author,
                        radius: 20,
                        fontSize: 13.5,
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Nama & Waktu
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  post.author.name,
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: ArtikelColors.textTitle,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Badge "B-Care" pill pink muda dengan ikon pita
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: ArtikelColors.tint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      'assets/images/pita_pink.png',
                                      width: 11,
                                      height: 11,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) => const Text(
                                        '🎗️',
                                        style: TextStyle(fontSize: 10),
                                      ),
                                    ),
                                    const SizedBox(width: 3.5),
                                    Text(
                                      'B-Care',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: ArtikelColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),

                          // Waktu dengan ikon jam
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 12,
                                color: ArtikelColors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _formatTimeAgo(post.createdAt),
                                style: GoogleFonts.poppins(
                                  fontSize: 11.5,
                                  color: ArtikelColors.textMuted,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Menu Titik Tiga
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_horiz_rounded,
                        color: ArtikelColors.textMuted,
                        size: 22,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      onSelected: (val) {
                        if (val == 'delete') {
                          _deletePost(context);
                        } else if (val == 'report') {
                          _reportPost(context);
                        }
                      },
                      itemBuilder: (ctx) => [
                        if (isAdmin || _isOwner)
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.redAccent,
                                  size: 19,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Hapus Postingan',
                                  style: GoogleFonts.poppins(
                                    color: Colors.redAccent,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (!isAdmin && !_isOwner)
                          PopupMenuItem(
                            value: 'report',
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.flag_outlined,
                                  color: ArtikelColors.textTitle,
                                  size: 19,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Laporkan',
                                  style: GoogleFonts.poppins(
                                    color: ArtikelColors.textTitle,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // 2. Isi Cerita (Poppins 14.5, line-height 1.6, rata kiri)
                Text(
                  post.text,
                  textAlign: TextAlign.left,
                  maxLines: isDetail ? null : 6,
                  overflow: isDetail ? null : TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    height: 1.6,
                    color: ArtikelColors.textBody,
                  ),
                ),

                if (post.imageUrl != null && post.imageUrl!.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  PostImageView(
                    imageUrl: post.imageUrl!,
                    maxHeight: isDetail ? 340 : 220,
                  ),
                ],

                const SizedBox(height: 14),

                // 3. Garis pemisah tipis
                const Divider(height: 1, color: ArtikelColors.border),

                const SizedBox(height: 8),

                // 4. Baris Aksi: Suka (BounceLikeButton), Komentar, Bagikan
                Row(
                  children: [
                    // Aksi Suka
                    BounceLikeButton(
                      isLiked: post.isLiked,
                      likeCount: post.likeCount,
                      activeColor: ArtikelColors.primarySoft,
                      inactiveColor: ArtikelColors.textMuted,
                      onToggle: () => postProvider.toggleLikePost(post.id),
                    ),

                    const SizedBox(width: 18),

                    // Aksi Komentar
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: isDetail
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      PostDetailScreen(postId: post.id),
                                ),
                              );
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6.0,
                          vertical: 4.0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 19,
                              color: ArtikelColors.textMuted,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${post.commentCount}',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: ArtikelColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Aksi Bagikan
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _sharePost(context),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 4.0,
                        ),
                        child: Icon(
                          Icons.share_outlined,
                          size: 19,
                          color: ArtikelColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
