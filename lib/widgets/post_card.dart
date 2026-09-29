import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/post.dart';
import '../providers/post_provider.dart';
import '../screens/post_detail_screen.dart';
import '../services/deep_link_service.dart';
import '../theme/app_theme.dart';
import 'bounce_like_button.dart';

/// Widget Card untuk menampilkan postingan komunitas
class PostCard extends StatelessWidget {
  final Post post;
  final bool isDetail;

  const PostCard({
    super.key,
    required this.post,
    this.isDetail = false,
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

  void _sharePost(BuildContext context) async {
    final postUrl = DeepLinkHelper.buildPostUrl(post.id);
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
                'Link disalin',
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

  @override
  Widget build(BuildContext context) {
    final postProvider = context.read<PostProvider>();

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
              // Header Post: Avatar + Nama Pengguna + Timestamp
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppTheme.softPinkBg,
                    backgroundImage: post.author.avatarUrl.isNotEmpty
                        ? AssetImage(post.author.avatarUrl)
                        : null,
                    onBackgroundImageError: (_, _) {},
                    child: post.author.avatarUrl.isEmpty
                        ? Text(
                            post.author.initials,
                            style: const TextStyle(
                              color: AppTheme.primaryPinkDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          )
                        : null,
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
                  // Badge Pita Peduli
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                            '${post.commentCount}',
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

                  // Icon Berbagi (Share Link)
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
