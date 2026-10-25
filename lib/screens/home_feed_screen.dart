import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/post_card.dart';
import 'create_post_screen.dart';

/// Halaman Beranda Komunitas B-Care (HomeFeedScreen)
class HomeFeedScreen extends StatelessWidget {
  const HomeFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('B-Care Community'),
        leading: canPop
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => Navigator.pop(context),
                tooltip: 'Kembali',
              )
            : null,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreatePostScreen(),
            ),
          );
        },
        tooltip: 'Tulis Cerita Baru',
        backgroundColor: AppTheme.primaryPink,
        child: const Icon(
          Icons.edit_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
      body: SafeArea(
        child: _buildBody(context, postProvider),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PostProvider provider) {
    // Loading state
    if (provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              color: AppTheme.primaryPink,
              strokeWidth: 2.5,
            ),
            SizedBox(height: 16),
            Text(
              'Memuat komunitas...',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      );
    }

    // Error state
    if (provider.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 52,
                color: AppTheme.headerPink,
              ),
              const SizedBox(height: 16),
              const Text(
                'Gagal memuat komunitas',
                style: TextStyle(
                  color: AppTheme.textDark,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                provider.errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12.5,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => provider.refreshUser(),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryPink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Feed: hanya tampilkan post yang visible, atau post held milik penulis sendiri
    final currentUserId = provider.currentUser.id;
    final posts = provider.posts.where((p) {
      if (p.isDeleted) return false;
      if (p.isVisible) return true;
      final isOwner = p.author.id == currentUserId ||
          (currentUserId == '5yFEr30QhLhmhYiAYg3ecJ5636J2' &&
              p.author.id == 'user_carmenita') ||
          (currentUserId == 'user_carmenita' &&
              p.author.id == '5yFEr30QhLhmhYiAYg3ecJ5636J2');
      return isOwner;
    }).toList();
    return RefreshIndicator(
      color: AppTheme.primaryPink,
      onRefresh: () async {
        await provider.refreshUser();
      },
      child: ListView.builder(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: const EdgeInsets.only(
          left: 16.0,
          right: 16.0,
          top: 16.0,
          bottom: 84.0,
        ),
        itemCount: posts.length + 1, // +1 untuk Header Sambutan
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildWelcomeBanner(context);
          }

          final post = posts[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 14.0),
            child: PostCard(post: post),
          );
        },
      ),
    );
  }

  /// Banner Sambutan Hangat di Puncak Feed (Bukan Sticky, Ikut Ter-scroll)
  Widget _buildWelcomeBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18.0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFEFF2),
            Color(0xFFFBE0E5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.headerPink.withValues(alpha: 0.5),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPink.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pita Kesadaran Kanker Payudara
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryPink.withValues(alpha: 0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                '🎗️',
                style: TextStyle(fontSize: 24),
              ),
            ),
            const SizedBox(width: 14),
            // Teks Sambutan
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Selamat Datang di B-Care Community',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Temukan teman bercerita, saling menguatkan, dan tumbuh bersama komunitas yang peduli.',
                    style: TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF666666),
                      height: 1.4,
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
