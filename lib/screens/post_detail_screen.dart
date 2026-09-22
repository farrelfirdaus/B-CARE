import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/comment.dart';
import '../providers/post_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/comment_tile.dart';
import '../widgets/post_card.dart';

/// Halaman Detail Postingan dengan Thread Komentar Bertingkat (Nested)
class PostDetailScreen extends StatefulWidget {
  final String postId;

  const PostDetailScreen({
    super.key,
    required this.postId,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  Comment? _replyingToComment;

  @override
  void dispose() {
    _commentController.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _startReply(Comment comment) {
    setState(() {
      _replyingToComment = comment;
    });
    _focusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingToComment = null;
    });
  }

  void _submitComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final postProvider = context.read<PostProvider>();
    final parentId = _replyingToComment != null
        ? (_replyingToComment!.parentCommentId ?? _replyingToComment!.id)
        : null;

    postProvider.addComment(
      widget.postId,
      text,
      parentCommentId: parentId,
    );

    _commentController.clear();
    setState(() {
      _replyingToComment = null;
    });

    // Auto-scroll ke bawah agar komentar baru terlihat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final post = postProvider.getPostById(widget.postId);

    if (post == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('B-Care Community'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: const Center(
          child: Text(
            'Postingan tidak ditemukan.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    // Mengambil root comments dan merangkai struktur tampilan bertingkat
    final rootComments = postProvider.getRootComments(post.id);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('B-Care Community'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Kembali',
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Daftar Postingan Lengkap & Komentar
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.only(
                  top: 14.0,
                  bottom: 24.0,
                ),
                children: [
                  // Kartu Postingan Lengkap di Bagian Atas
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: PostCard(
                      post: post,
                      isDetail: true,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Section Header "X Komentar"
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Row(
                      children: [
                        Text(
                          '${post.commentCount} Komentar',
                          style: const TextStyle(
                            color: AppTheme.textDark,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Divider(
                            color: AppTheme.dividerColor,
                            thickness: 1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Komentar Bertingkat (Root + Nested Replies)
                  if (post.comments.isEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Center(
                        child: Column(
                          children: const [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 44,
                              color: AppTheme.headerPink,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Belum ada komentar.\nJadilah yang pertama memberi semangat! 🌸',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    for (final root in rootComments) ...[
                      // Komentar Induk (Root)
                      CommentTile(
                        comment: root,
                        onReplyTap: () => _startReply(root),
                      ),

                      // Daftar Balasan (Nested Replies)
                      for (final reply in postProvider.getRepliesForComment(
                        post.id,
                        root.id,
                      )) ...[
                        CommentTile(
                          comment: reply,
                          onReplyTap: () => _startReply(reply),
                        ),
                      ],

                      const SizedBox(height: 4),
                    ],
                  ],
                ],
              ),
            ),

            // Sticky Komentar Bar di Bagian Bawah
            _buildStickyCommentInput(),
          ],
        ),
      ),
    );
  }

  /// Sticky input field di bawah layar dengan mode reply
  Widget _buildStickyCommentInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Banner Status Reply jika sedang membalas komentar tertentu
          if (_replyingToComment != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 6.0,
              ),
              color: AppTheme.softPinkBg,
              child: Row(
                children: [
                  const Icon(
                    Icons.reply_rounded,
                    size: 16,
                    color: AppTheme.primaryPinkDark,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Membalas @${_replyingToComment!.author.name}',
                      style: const TextStyle(
                        color: AppTheme.primaryPinkDark,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: AppTheme.primaryPinkDark,
                    ),
                    onPressed: _cancelReply,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    splashRadius: 16,
                    tooltip: 'Batal membalas',
                  ),
                ],
              ),
            ),
          ],

          // Baris Input Teks dan Tombol Kirim
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F7F8),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFE8E8E8),
                        width: 1,
                      ),
                    ),
                    child: TextField(
                      controller: _commentController,
                      focusNode: _focusNode,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submitComment(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textDark,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Tulis komentar...',
                        hintStyle: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 13.5,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 10.0,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.primaryPink,
                  child: IconButton(
                    icon: const Icon(
                      Icons.arrow_upward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: _submitComment,
                    tooltip: 'Kirim Komentar',
                    padding: EdgeInsets.zero,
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
