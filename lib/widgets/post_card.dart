import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post.dart';
import '../providers/post_provider.dart';
import '../screens/post_detail_screen.dart';
import '../theme/app_theme.dart';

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

              // Row Aksi: Like & Komentar
              Row(
                children: [
                  // Tombol Love / Like
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      postProvider.toggleLikePost(post.id);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 6.0,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            post.isLiked
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 20,
                            color: post.isLiked
                                ? AppTheme.likeActiveColor
                                : AppTheme.textSecondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${post.likeCount}',
                            style: TextStyle(
                              color: post.isLiked
                                  ? AppTheme.likeActiveColor
                                  : AppTheme.textSecondary,
                              fontWeight: post.isLiked
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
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

                  // Icon Berbagi (Aksen Tambahan)
                  IconButton(
                    icon: const Icon(
                      Icons.share_outlined,
                      size: 19,
                      color: AppTheme.textSecondary,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tautan postingan disalin ❤️'),
                          duration: Duration(seconds: 1),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: AppTheme.primaryPink,
                        ),
                      );
                    },
                    splashRadius: 20,
                    tooltip: 'Bagikan',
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
