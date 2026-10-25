import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_avatar.dart';

/// Halaman untuk membuat postingan baru di B-Care Community
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _textController = TextEditingController();
  bool _isPostButtonEnabled = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = _textController.text.trim().isNotEmpty;
    if (hasText != _isPostButtonEnabled) {
      setState(() {
        _isPostButtonEnabled = hasText;
      });
    }
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submitPost() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final postProvider = context.read<PostProvider>();
      final modResult = await postProvider.addPost(text);

      if (!mounted) return;

      if (modResult.isBlocked) {
        // User melihat dialog peringatan ramah yang menjelaskan alasannya
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.info_outline_rounded, color: Color(0xFFD97706), size: 26),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Postingan Ditahan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              'Cerita yang Anda tulis mengandung ${modResult.category == 'promosi' ? 'promosi/kontak' : 'kata'} yang perlu ditinjau terlebih dahulu oleh tim admin demi kenyamanan bersama di komunitas B-Care.\n\nPostingan ini ditahan sementara dan akan tetap muncul di daftar cerita Anda dengan penanda menunggu tinjauan.',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF555555),
                height: 1.45,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Saya Mengerti',
                  style: TextStyle(
                    color: AppTheme.primaryPinkDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        );

        if (!mounted) return;
        Navigator.pop(context);
        return;
      }

      if (modResult.isReview) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Postinganmu tayang dan sedang ditinjau admin.'),
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF4B5563),
          ),
        );
        Navigator.pop(context);
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cerita Anda berhasil dibagikan! ❤️🎗️'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.primaryPinkDark,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memposting: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final currentUser = postProvider.currentUser;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Postingan Baru'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          tooltip: 'Kembali',
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Pengguna yang Sedang Login
              Row(
                children: [
                  AppAvatar(
                    user: currentUser,
                    radius: 24,
                    fontSize: 16,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentUser.name,
                        style: const TextStyle(
                          color: AppTheme.textDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: const [
                          Icon(
                            Icons.public_rounded,
                            size: 13,
                            color: AppTheme.textSecondary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Berbagi ke Komunitas B-Care',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 14),

              // Banner Tips Penyemangat
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.0,
                  vertical: 10.0,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.softPinkBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.primaryPink.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: const [
                    Text('🎗️', style: TextStyle(fontSize: 16)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Ruang aman untuk berbagi semangat, rasa syukur, dan saling menguatkan.',
                        style: TextStyle(
                          color: AppTheme.primaryPinkDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Multiline TextField Besar
              Expanded(
                child: TextField(
                  controller: _textController,
                  autofocus: true,
                  maxLines: null,
                  expands: true,
                  enabled: !_isSubmitting,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(
                    color: AppTheme.textDark,
                    fontSize: 15.5,
                    height: 1.5,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Apa yang sedang terjadi? Tulis ceritamu di sini...',
                    hintStyle: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 15,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),

              // Tombol Posting di Pojok Kanan Bawah
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
                  child: ElevatedButton(
                    onPressed: (_isPostButtonEnabled && !_isSubmitting)
                        ? _submitPost
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryPink,
                      disabledBackgroundColor:
                          AppTheme.primaryPink.withValues(alpha: 0.35),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28.0,
                        vertical: 12.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Posting',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 17,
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
    );
  }
}
