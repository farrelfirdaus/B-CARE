import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/post.dart';
import '../providers/post_provider.dart';
import '../screens/post_detail_screen.dart';
import '../services/deep_link_service.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_delete_dialog.dart';
import 'app_avatar.dart';
import 'bounce_like_button.dart';

/// Widget Card Postingan Komunitas — Redesign Modern B-Care
class PostCard extends StatelessWidget {
  final Post post;
  final bool isDetail;
  final String currentUserId;

  const PostCard({
    super.key,
    required this.post,
    this.isDetail = false,
    this.currentUserId = '',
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
        '${post.text}\n\nBaca lebih lanjut di B-Care Community:\n$postUrl',
        subject: 'Postingan B-Care Community',
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: postUrl));
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text(
                  'Link disalin ke clipboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.primaryPinkDark,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> _deletePost(BuildContext context) async {
    final confirmed = await ConfirmDeleteDialog.show(context, isComment: false);
    if (confirmed != true || !context.mounted) return;

    final postProvider = context.read<PostProvider>();

    try {
      await postProvider.softDeletePost(post.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
      return;
    }

    if (!context.mounted) return;

    final snackBar = SnackBar(
      content: const Text(
        'Pesan telah dihapus',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
      ),
      duration: const Duration(seconds: 6),
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF323232),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      action: SnackBarAction(
        label: 'Batalkan',
        textColor: AppTheme.headerPink,
        onPressed: () async {
          try {
            await postProvider.restorePost(post.id);
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Gagal memulihkan: $e'),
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

    if (isDetail && context.mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _reportPost(BuildContext context) async {
    final reasons = [
      {'category': 'promosi', 'label': 'Promosi atau penjualan'},
      {'category': 'kata_kasar', 'label': 'Kata kasar, SARA, atau ujaran kebencian'},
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
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 18.0),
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
              const Text(
                'Laporkan Postingan',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Pilih alasan yang paling sesuai:',
                style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 12),
              ...reasons.map(
                (r) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppTheme.softPinkBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.flag_rounded,
                      color: AppTheme.primaryPinkDark,
                      size: 14,
                    ),
                  ),
                  title: Text(
                    r['label']!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 13,
                    color: AppTheme.textSecondary,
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
        title: const Text(
          'Konfirmasi Laporan',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        content: Text(
          'Laporkan postingan ini dengan alasan "${selected['label']}"?',
          style: const TextStyle(fontSize: 14, color: Color(0xFF444444)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD97706),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Laporkan',
              style: TextStyle(fontWeight: FontWeight.bold),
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
            content: const Text('Laporan terkirim'),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            ),
            backgroundColor:
                isDuplicate ? const Color(0xFFD97706) : Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  bool get _isOwner =>
      currentUserId.isNotEmpty &&
      (post.author.id == currentUserId ||
          (currentUserId == '5yFEr30QhLhmhYiAYg3ecJ5636J2' &&
              post.author.id == 'user_carmenita'));

  @override
  Widget build(BuildContext context) {
    final postProvider = context.read<PostProvider>();
    final effectiveUserId =
        currentUserId.isNotEmpty ? currentUserId : postProvider.currentUser.id;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
          BoxShadow(
            color: AppTheme.primaryPink.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: isDetail
              ? null
              : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PostDetailScreen(postId: post.id),
                    ),
                  );
                },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ─── Header: Avatar + Nama + Waktu + Menu ───────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Avatar dengan border pink
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.headerPink,
                          width: 2,
                        ),
                      ),
                      child: AppAvatar(
                        user: post.author,
                        radius: 19,
                      ),
                    ),
                    const SizedBox(width: 10),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.author.name,
                            style: const TextStyle(
                              color: AppTheme.textDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 11,
                                color: AppTheme.textSecondary,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                _formatTimeAgo(post.createdAt),
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Kanan: Badge + Menu
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Badge B-Care
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.softPinkBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '🎗️ B-Care',
                            style: TextStyle(
                              color: AppTheme.primaryPinkDark,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        // Menu 3 titik
                        if (effectiveUserId.isNotEmpty) ...[
                          const SizedBox(width: 2),
                          PopupMenuButton<String>(
                            icon: const Icon(
                              Icons.more_vert_rounded,
                              size: 19,
                              color: AppTheme.textSecondary,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            onSelected: (value) {
                              if (value == 'delete') _deletePost(context);
                              if (value == 'report') _reportPost(context);
                            },
                            itemBuilder: (_) {
                              final isOwner = post.author.id == effectiveUserId ||
                                  (effectiveUserId ==
                                          '5yFEr30QhLhmhYiAYg3ecJ5636J2' &&
                                      post.author.id == 'user_carmenita') ||
                                  (effectiveUserId == 'user_carmenita' &&
                                      post.author.id ==
                                          '5yFEr30QhLhmhYiAYg3ecJ5636J2');
                              if (isOwner) {
                                return [
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete_outline_rounded,
                                            color: Colors.redAccent, size: 18),
                                        SizedBox(width: 8),
                                        Text(
                                          'Hapus Postingan',
                                          style: TextStyle(color: Colors.redAccent),
                                        ),
                                      ],
                                    ),
                                  ),
                                ];
                              } else {
                                return [
                                  const PopupMenuItem(
                                    value: 'report',
                                    child: Row(
                                      children: [
                                        Icon(Icons.flag_outlined,
                                            color: Color(0xFFD97706), size: 18),
                                        SizedBox(width: 8),
                                        Text(
                                          'Laporkan',
                                          style:
                                              TextStyle(color: AppTheme.textDark),
                                        ),
                                      ],
                                    ),
                                  ),
                                ];
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                  ],
                ),

                // ─── Badge Ditahan ───────────────────────────────────────
                if (post.isHeld) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.hourglass_top_rounded,
                            color: Color(0xFFD97706), size: 15),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Ditahan, menunggu tinjauan admin',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFB45309),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // ─── Konten Teks ─────────────────────────────────────────
                Text(
                  post.text,
                  style: const TextStyle(
                    color: AppTheme.textDark,
                    fontSize: 14.5,
                    height: 1.55,
                  ),
                  maxLines: isDetail ? null : 5,
                  overflow: isDetail ? null : TextOverflow.ellipsis,
                ),

                const SizedBox(height: 14),

                // ─── Divider Pink ─────────────────────────────────────────
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.dividerColor.withValues(alpha: 0),
                        AppTheme.dividerColor,
                        AppTheme.dividerColor.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // ─── Row Aksi: Like & Komentar & Share ───────────────────
                Row(
                  children: [
                    // Tombol Like dengan Animasi Bounce
                    BounceLikeButton(
                      isLiked: post.isLiked,
                      likeCount: post.likeCount,
                      onToggle: () {
                        postProvider.toggleLikePost(post.id);
                      },
                      iconSize: 19,
                      fontSize: 12.5,
                    ),

                    const SizedBox(width: 6),

                    // Tombol Komentar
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
                          horizontal: 8.0,
                          vertical: 6.0,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 18,
                              color: AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${post.commentCount >= 0 ? post.commentCount : 0}',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(),

                    // Tombol Share
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _sharePost(context),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 6.0,
                        ),
                        child: Icon(
                          Icons.share_outlined,
                          size: 18,
                          color: AppTheme.textSecondary,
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
