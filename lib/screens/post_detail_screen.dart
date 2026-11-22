import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/comment.dart';
import '../models/post.dart';
import '../services/community_service.dart';
import '../widgets/artikel_common.dart';
import '../widgets/comment_tile.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/post_card.dart';

/// Halaman Detail Postingan Komunitas B-Care — Redesign Selaras dengan Skrining & Artikel
class PostDetailScreen extends StatefulWidget {
  final String postId;
  final bool isAdmin;

  const PostDetailScreen({
    super.key,
    required this.postId,
    this.isAdmin = false,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  Comment? _replyingToComment;
  bool _isSubmitting = false;

  // Stream comments dari Firestore
  List<Comment> _comments = [];
  bool _commentsLoading = true;
  String? _commentsError;

  // Snackbar undo tracking
  String? _pendingDeleteCommentId;

  @override
  void initState() {
    super.initState();
    _commentController.addListener(_onTextChanged);
    _listenComments();
  }

  void _onTextChanged() {
    setState(() {});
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
    _commentController.removeListener(_onTextChanged);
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
    if (text.isEmpty || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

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
            _scrollController.position.maxScrollExtent + 90,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal mengirim komentar: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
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
            content: Text(
              'Gagal menghapus: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    if (!mounted) return;

    final snackBar = SnackBar(
      content: Text(
        'Komentar telah dihapus',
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
          if (_pendingDeleteCommentId == null) return;
          final commentId = _pendingDeleteCommentId!;
          _pendingDeleteCommentId = null;
          try {
            await postProvider.restoreComment(widget.postId, commentId);
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Gagal memulihkan: $e',
                    style: GoogleFonts.poppins(),
                  ),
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

  List<Comment> get _rootComments => _comments
      .where((c) => c.parentCommentId == null || c.parentCommentId!.isEmpty)
      .toList();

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

        if (snapshot.connectionState == ConnectionState.waiting &&
            post == null) {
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
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const ArtikelTopBlobDecoration(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),
                  ArtikelBackButton(onPressed: () => Navigator.pop(context)),
                  const SizedBox(height: 20),
                  Text(
                    'Cerita',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.primary,
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: ArtikelColors.primary,
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotFoundScaffold() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const ArtikelTopBlobDecoration(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),
                  ArtikelBackButton(onPressed: () => Navigator.pop(context)),
                  const SizedBox(height: 20),
                  Text(
                    'Cerita',
                    style: GoogleFonts.poppins(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.primary,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: const BoxDecoration(
                                color: ArtikelColors.tint,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.broken_image_outlined,
                                size: 48,
                                color: ArtikelColors.primarySoft,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Postingan tidak tersedia',
                              style: GoogleFonts.poppins(
                                color: ArtikelColors.textTitle,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Postingan ini mungkin sudah dihapus atau tidak dapat ditemukan.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: ArtikelColors.textMuted,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back_rounded,
                                  size: 18),
                              label: Text(
                                'Kembali ke Komunitas',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ArtikelColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainScaffold(Post post) {
    final currentUserId = CommunityFirestoreService.currentUserId;
    final totalComments = _comments.length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Latar dekoratif lingkaran pink lembut di pojok kiri atas
          const ArtikelTopBlobDecoration(),

          SafeArea(
            child: Column(
              children: [
                // 1. Header: Tombol back bulat 40px & Judul "Cerita"
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ArtikelBackButton(
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Cerita',
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: ArtikelColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Konten Scrollable: Kartu Postingan Lengkap & Komentar
                Expanded(
                  child: ListView(
                    controller: _scrollController,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 24.0),
                    children: [
                      // Kartu Postingan Lengkap di Bagian Atas
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: PostCard(
                          post: post,
                          isDetail: true,
                          currentUserId: currentUserId,
                          isAdmin: widget.isAdmin,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // 3. Section Header "{n} Komentar" dengan garis tipis pink memanjang
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          children: [
                            Text(
                              '$totalComments Komentar',
                              style: GoogleFonts.poppins(
                                color: ArtikelColors.textTitle,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Divider(
                                color: ArtikelColors.border,
                                thickness: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 4. Daftar Komentar (Root + Nested Replies)
                      if (_commentsLoading) ...[
                        const Padding(
                          padding: EdgeInsets.all(28.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: ArtikelColors.primary,
                              strokeWidth: 2.2,
                            ),
                          ),
                        ),
                      ] else if (_commentsError != null) ...[
                        Padding(
                          padding: const EdgeInsets.all(28.0),
                          child: Center(
                            child: Text(
                              'Gagal memuat komentar',
                              style: GoogleFonts.poppins(
                                color: ArtikelColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ] else if (_comments.isEmpty) ...[
                        // 5. State Kosong Komentar
                        _buildEmptyCommentsState(),
                      ] else ...[
                        for (final root in _rootComments) ...[
                          // Komentar Induk (Root)
                          CommentTile(
                            comment: root,
                            currentUserId: currentUserId,
                            onReplyTap: () => _startReply(root),
                            onDeleteTap: (currentUserId == root.author.id || widget.isAdmin)
                                ? () => _deleteComment(root)
                                : null,
                          ),

                          // Daftar Balasan (Nested Replies)
                          for (final reply in _repliesFor(root.id)) ...[
                            CommentTile(
                              comment: reply,
                              currentUserId: currentUserId,
                              onReplyTap: () => _startReply(reply),
                              onDeleteTap: (currentUserId == reply.author.id || widget.isAdmin)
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

                // 6. Sticky Kolom Komentar di Bagian Bawah (tidak tertutup keyboard)
                _buildStickyCommentInput(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// State kosong komentar: ikon bubble chat besar di dalam lingkaran tint
  Widget _buildEmptyCommentsState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 36.0),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                color: ArtikelColors.tint,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 38,
                  color: ArtikelColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Belum ada komentar.\nJadilah yang pertama memberi semangat! 🌸',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: ArtikelColors.textMuted,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Sticky input field di bawah layar dengan mode reply
  Widget _buildStickyCommentInput() {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final hasText = _commentController.text.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: ArtikelColors.primary.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Banner Status Reply jika sedang membalas komentar tertentu
            if (_replyingToComment != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18.0,
                  vertical: 7.0,
                ),
                color: ArtikelColors.tint,
                child: Row(
                  children: [
                    const Icon(
                      Icons.reply_rounded,
                      size: 16,
                      color: ArtikelColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Membalas @${_replyingToComment!.author.name}',
                        style: GoogleFonts.poppins(
                          color: ArtikelColors.primary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    InkWell(
                      onTap: _cancelReply,
                      borderRadius: BorderRadius.circular(12),
                      child: const Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: ArtikelColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Baris Input Teks pill dan Tombol Kirim bulat #B5405E
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 10.0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: ArtikelColors.inputBg,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: ArtikelColors.border,
                          width: 1.2,
                        ),
                      ),
                      child: TextField(
                        controller: _commentController,
                        focusNode: _focusNode,
                        maxLines: 4,
                        minLines: 1,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submitComment(),
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: ArtikelColors.textTitle,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Tulis komentar...',
                          hintStyle: GoogleFonts.poppins(
                            color: ArtikelColors.textMuted,
                            fontSize: 13.5,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 10.0,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Tombol Kirim bulat #B5405E
                  GestureDetector(
                    onTap: hasText && !_isSubmitting ? _submitComment : null,
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: hasText && !_isSubmitting
                            ? ArtikelColors.primary
                            : ArtikelColors.primary.withValues(alpha: 0.35),
                        shape: BoxShape.circle,
                        boxShadow: hasText && !_isSubmitting
                            ? [
                                BoxShadow(
                                  color: ArtikelColors.primary
                                      .withValues(alpha: 0.35),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.arrow_upward_rounded,
                                color: Colors.white,
                                size: 22,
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
    );
  }
}
