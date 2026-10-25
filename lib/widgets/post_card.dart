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

/// Widget Card untuk menampilkan postingan komunitas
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
      // Fallback: salin ke clipboard
      await Clipboard.setData(ClipboardData(text: postUrl));
      if (context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'Link disalin ke clipboard',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppTheme.primaryPinkDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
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

    // Jika ini di halaman detail, kembali ke feed
    if (isDetail && context.mounted) {
      Navigator.pop(context);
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

    return Card(
      color: AppTheme.cardWhite,
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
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
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Post: Avatar + Nama Pengguna + Timestamp + Menu (jika milik sendiri)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  AppAvatar(
                    user: post.author,
                    radius: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.author.name,
                          style: const TextStyle(
                            color: AppTheme.textDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatTimeAgo(post.createdAt),
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Kanan atas: Badge Pita Peduli untuk semua post + Menu titik tiga (jika pemilik post)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Badge Pita Peduli (selalu tampil untuk semua post)
                      Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.softPinkBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '🎗️ B-Care',
                          style: TextStyle(
                            color: AppTheme.primaryPinkDark,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // Menu titik tiga jika milik user sendiri (di sebelah kanan label)
                      if (effectiveUserId.isNotEmpty &&
                          (post.author.id == effectiveUserId ||
                              (effectiveUserId == '5yFEr30QhLhmhYiAYg3ecJ5636J2' &&
                                  post.author.id == 'user_carmenita') ||
                              (effectiveUserId == 'user_carmenita' &&
                                  post.author.id == '5yFEr30QhLhmhYiAYg3ecJ5636J2'))) ...[
                        const SizedBox(width: 2),
                        PopupMenuButton<String>(
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            size: 20,
                            color: AppTheme.textSecondary,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onSelected: (value) {
                            if (value == 'delete') _deletePost(context);
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline_rounded,
                                      color: Colors.redAccent, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    'Hapus',
                                    style: TextStyle(color: Colors.redAccent),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Konten Teks Postingan
              Text(
                post.text,
                style: const TextStyle(
                  color: AppTheme.textDark,
                  fontSize: 14.5,
                  height: 1.45,
                ),
                maxLines: isDetail ? null : 5,
                overflow: isDetail ? null : TextOverflow.ellipsis,
              ),

              const SizedBox(height: 14),

              // Divider tipis
              const Divider(
                height: 1,
                thickness: 0.8,
                color: AppTheme.dividerColor,
              ),

              const SizedBox(height: 4),

              // Row Aksi: Like & Komentar & Share
              Row(
                children: [
                  // Tombol Love / Like dengan Animasi Bounce
                  BounceLikeButton(
                    isLiked: post.isLiked,
                    likeCount: post.likeCount,
                    onToggle: () {
                      postProvider.toggleLikePost(post.id);
                    },
                    iconSize: 20,
                    fontSize: 13,
                  ),

                  const SizedBox(width: 16),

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
                            size: 19,
                            color: AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${post.likeCount >= 0 ? post.commentCount : 0}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Icon Berbagi (Share Link) — Share Sheet native
                  IconButton(
                    icon: const Icon(
                      Icons.share_outlined,
                      size: 19,
                      color: AppTheme.textSecondary,
                    ),
                    onPressed: () => _sharePost(context),
                    splashRadius: 20,
                    tooltip: 'Bagikan Link',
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
