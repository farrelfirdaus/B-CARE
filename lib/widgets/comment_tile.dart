import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/comment.dart';
import '../providers/post_provider.dart';
import '../theme/app_theme.dart';
import 'bounce_like_button.dart';

/// Widget untuk menampilkan baris komentar dan balasan (reply)
class CommentTile extends StatelessWidget {
  final Comment comment;
  final String currentUserId;
  final VoidCallback? onReplyTap;
  final VoidCallback? onDeleteTap;

  const CommentTile({
    super.key,
    required this.comment,
    this.currentUserId = '',
    this.onReplyTap,
    this.onDeleteTap,
  });

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt';
    if (diff.inHours < 24) return '${diff.inHours} jam';
    if (diff.inDays == 1) return 'Kemarin';
    return '${diff.inDays} hari';
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = context.read<PostProvider>();
    final isReply = comment.isReply;
    final isOwner = currentUserId.isNotEmpty &&
        comment.author.id == currentUserId &&
        onDeleteTap != null;

    return Padding(
      padding: EdgeInsets.only(
        left: isReply ? 36.0 : 16.0,
        right: 16.0,
        top: 6.0,
        bottom: 6.0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // CircleAvatar Penulis Komentar
          CircleAvatar(
            radius: isReply ? 15 : 18,
            backgroundColor: AppTheme.softPinkBg,
            backgroundImage: comment.author.avatarUrl.isNotEmpty
                ? (comment.author.avatarUrl.startsWith('http')
                    ? NetworkImage(comment.author.avatarUrl)
                    : AssetImage(comment.author.avatarUrl) as ImageProvider)
                : null,
            onBackgroundImageError: (_, _) {},
            child: comment.author.avatarUrl.isEmpty
                ? Text(
                    comment.author.initials,
                    style: TextStyle(
                      color: AppTheme.primaryPinkDark,
                      fontWeight: FontWeight.bold,
                      fontSize: isReply ? 11 : 12,
                    ),
                  )
                : null,
          ),

          const SizedBox(width: 10),

          // Bubble Isi Komentar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 10.0,
                  ),
                  decoration: BoxDecoration(
                    color: isReply
                        ? AppTheme.softPinkBg
                        : const Color(0xFFF7F7F8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isReply
                          ? AppTheme.primaryPink.withValues(alpha: 0.15)
                          : const Color(0xFFEEEEEE),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nama Penulis & Timestamp & Menu Hapus
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              comment.author.name,
                              style: TextStyle(
                                color: AppTheme.textDark,
                                fontWeight: FontWeight.bold,
                                fontSize: isReply ? 13 : 13.5,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatTimeAgo(comment.createdAt),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          // Menu hapus (hanya jika milik user sendiri)
                          if (isOwner) ...[
                            const SizedBox(width: 2),
                            GestureDetector(
                              onTap: onDeleteTap,
                              child: const Icon(
                                Icons.delete_outline_rounded,
                                size: 15,
                                color: Colors.redAccent,
                              ),
                            ),
                          ],
                        ],
                      ),

                      const SizedBox(height: 5),

                      // Teks Komentar
                      Text(
                        comment.text,
                        style: TextStyle(
                          color: AppTheme.textDark,
                          fontSize: isReply ? 13 : 13.5,
                          height: 1.38,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                // Row Aksi Komentar: Like count & Tombol Reply
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Row(
                    children: [
                      // Tombol Like Komentar dengan Animasi Bounce
                      BounceLikeButton(
                        isLiked: comment.isLiked,
                        likeCount: comment.likeCount,
                        onToggle: () {
                          postProvider.toggleLikeComment(
                            comment.postId,
                            comment.id,
                          );
                        },
                        iconSize: 15,
                        fontSize: 11.5,
                        showZeroCount: false,
                      ),

                      const SizedBox(width: 14),

                      // Tombol Reply ("Balas")
                      InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: onReplyTap,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.0,
                            vertical: 3.0,
                          ),
                          child: Text(
                            'Balas',
                            style: TextStyle(
                              color: AppTheme.primaryPinkDark,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
