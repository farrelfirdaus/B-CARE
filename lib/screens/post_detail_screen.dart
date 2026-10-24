import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/comment.dart';
import '../models/post.dart';
import '../providers/post_provider.dart';
import '../services/community_service.dart';
import '../theme/app_theme.dart';
import '../widgets/comment_tile.dart';
import '../widgets/confirm_delete_dialog.dart';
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

  // Stream comments dari Firestore
  List<Comment> _comments = [];
  bool _commentsLoading = true;
  String? _commentsError;

  // Snackbar undo tracking
  String? _pendingDeleteCommentId;

  @override
  void initState() {
    super.initState();
    _listenComments();
  }

  void _listenComments() {
    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    if (!hasFirebase) {
      final post = context.read<PostProvider>().getPostById(widget.postId);
      if (post != null) {
        _comments = List.from(post.comments);
      }
      _commentsLoading = false;
      return;
    }

    CommunityFirestoreService.commentsStream(widget.postId).listen(
      (comments) {
        if (mounted) {
          setState(() {
            _comments = comments;
            _commentsLoading = false;
            _commentsError = null;
          });
        }
      },
      onError: (e) {
        if (mounted) {
          setState(() {
            _commentsError = e.toString();
            _commentsLoading = false;
          });
        }
      },
    );
  }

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

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final postProvider = context.read<PostProvider>();
    final parentId = _replyingToComment != null
        ? (_replyingToComment!.parentCommentId ?? _replyingToComment!.id)
        : null;

    _commentController.clear();
    setState(() {
      _replyingToComment = null;
    });

    try {
      await postProvider.addComment(
        widget.postId,
        text,
        parentCommentId: parentId,
      );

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
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim komentar: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Soft delete komentar dengan snackbar "Batalkan"
  Future<void> _deleteComment(Comment comment) async {
    final confirmed = await ConfirmDeleteDialog.show(
      context,
      isComment: true,
    );
    if (confirmed != true || !mounted) return;

    final postProvider = context.read<PostProvider>();
    _pendingDeleteCommentId = comment.id;

    try {
      await postProvider.softDeleteComment(widget.postId, comment.id);
    } catch (e) {
      if (mounted) {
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

    if (!mounted) return;

    final snackBar = SnackBar(
      content: const Text(
        'Komentar telah dihapus',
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
          if (_pendingDeleteCommentId == null) return;
          final commentId = _pendingDeleteCommentId!;
          _pendingDeleteCommentId = null;
          try {
            await postProvider.restoreComment(widget.postId, commentId);
          } catch (e) {
            if (mounted) {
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
  }

  List<Comment> get _rootComments =>
      _comments.where((c) => c.parentCommentId == null || c.parentCommentId!.isEmpty).toList();

  List<Comment> _repliesFor(String parentId) =>
      _comments.where((c) => c.parentCommentId == parentId).toList();

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();

    bool hasFirebase = false;
    try {
      hasFirebase = Firebase.apps.isNotEmpty;
    } catch (_) {}

    if (!hasFirebase) {
      final post = postProvider.getPostById(widget.postId);
      if (post != null) {
        _comments = post.comments;
        _commentsLoading = false;
      }
    }

    return FutureBuilder<Post?>(
      // Cek dulu di cache lokal, lalu fallback ke Firestore
      future: _resolvePost(postProvider),
      builder: (context, snapshot) {
        final post = snapshot.data ?? postProvider.getPostById(widget.postId);

        if (snapshot.connectionState == ConnectionState.waiting && post == null) {
          return _buildLoadingScaffold();
        }

        if (post == null || post.isDeleted) {
          return _buildNotFoundScaffold();
        }

        return _buildMainScaffold(post);
      },
    );
  }

  Future<Post?> _resolvePost(PostProvider provider) async {
    final cached = provider.getPostById(widget.postId);
    if (cached != null) return cached;
    return CommunityFirestoreService.getPostById(widget.postId);
  }

  Widget _buildLoadingScaffold() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('B-Care Community'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: const Center(child: CircularProgressIndicator(color: AppTheme.primaryPink)),
    );
  }

  Widget _buildNotFoundScaffold() {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('B-Care Community'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.broken_image_outlined,
                  size: 52, color: AppTheme.headerPink),
              const SizedBox(height: 16),
              const Text(
                'Postingan tidak tersedia',
                style: TextStyle(
                  color: AppTheme.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Postingan ini mungkin sudah dihapus atau tidak dapat ditemukan.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Kembali ke Komunitas'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryPink,
                  side: const BorderSide(color: AppTheme.primaryPink),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainScaffold(Post post) {
    final currentUserId = CommunityFirestoreService.currentUserId;
    final totalComments = _comments.length;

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
                padding: const EdgeInsets.only(top: 14.0, bottom: 24.0),
                children: [
                  // Kartu Postingan Lengkap di Bagian Atas
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: PostCard(
                      post: post,
                      isDetail: true,
                      currentUserId: currentUserId,
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Section Header "X Komentar"
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0),
                    child: Row(
                      children: [
                        Text(
                          '$totalComments Komentar',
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
                  if (_commentsLoading) ...[
                    const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryPink,
                          strokeWidth: 2,
                        ),
                      ),
                    ),
                  ] else if (_commentsError != null) ...[
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Center(
                        child: Text(
                          'Gagal memuat komentar',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    ),
                  ] else if (_comments.isEmpty) ...[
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
                    for (final root in _rootComments) ...[
                      // Komentar Induk (Root)
                      CommentTile(
                        comment: root,
                        currentUserId: currentUserId,
                        onReplyTap: () => _startReply(root),
                        onDeleteTap: currentUserId == root.author.id
                            ? () => _deleteComment(root)
                            : null,
                      ),

                      // Daftar Balasan (Nested Replies)
                      for (final reply in _repliesFor(root.id)) ...[
                        CommentTile(
                          comment: reply,
                          currentUserId: currentUserId,
                          onReplyTap: () => _startReply(reply),
                          onDeleteTap: currentUserId == reply.author.id
                              ? () => _deleteComment(reply)
                              : null,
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
