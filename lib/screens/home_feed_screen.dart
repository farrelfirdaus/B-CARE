import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/post_provider.dart';
import '../widgets/app_avatar.dart';
import '../widgets/artikel_common.dart';
import '../widgets/post_card.dart';
import 'create_post_screen.dart';

/// Halaman Feed Komunitas B-Care — Redesign Selaras dengan Skrining & Artikel
class HomeFeedScreen extends StatefulWidget {
  final Widget? bottomNavigationBar;

  const HomeFeedScreen({
    super.key,
    this.bottomNavigationBar,
  });

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showFab = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  /// Menampilkan FAB hanya jika kartu composer sudah terlewat (scroll turun)
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final show = _scrollController.offset > 260;
    if (show != _showFab) {
      setState(() {
        _showFab = show;
      });
    }
  }

  void _navigateToCreatePost() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreatePostScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: widget.bottomNavigationBar ??
          const ArtikelBottomNavigationBar(activeIndex: 0),
      body: Stack(
        children: [
          // Latar dekoratif lingkaran gradien pink lembut di pojok kiri atas
          const ArtikelTopBlobDecoration(),

          SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await postProvider.refreshUser();
              },
              color: ArtikelColors.primary,
              backgroundColor: Colors.white,
              child: _buildFeedBody(context, postProvider, canPop),
            ),
          ),
        ],
      ),
      // FAB extended: hanya muncul saat kartu composer tidak terlihat (scroll ke bawah)
      floatingActionButton: _showFab
          ? AnimatedSlide(
              duration: const Duration(milliseconds: 250),
              offset: _showFab ? Offset.zero : const Offset(0, 2),
              child: FloatingActionButton.extended(
                onPressed: _navigateToCreatePost,
                backgroundColor: ArtikelColors.primary,
                foregroundColor: Colors.white,
                elevation: 6,
                icon: const Icon(Icons.edit_rounded, size: 20),
                label: Text(
                  'Buat Cerita',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildFeedBody(
    BuildContext context,
    PostProvider provider,
    bool canPop,
  ) {
    // 1. Loading state
    if (provider.isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 14),
          _buildHeader(context, provider, canPop),
          const SizedBox(height: 20),
          _buildBanner(),
          const SizedBox(height: 16),
          const _CommunitySkeletonLoading(),
        ],
      );
    }

    // 2. Error state
    if (provider.hasError) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 14),
          _buildHeader(context, provider, canPop),
          const SizedBox(height: 48),
          Center(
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
                      Icons.cloud_off_rounded,
                      size: 46,
                      color: ArtikelColors.primary,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Gagal memuat komunitas',
                    style: GoogleFonts.poppins(
                      color: ArtikelColors.textTitle,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.errorMessage,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: ArtikelColors.textMuted,
                      fontSize: 13,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => provider.refreshUser(),
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(
                      'Coba Lagi',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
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
        ],
      );
    }

    // 3. Filter post yang visible atau held milik sendiri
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

    return ListView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        const SizedBox(height: 14),

        // Header: Tombol back, sapaan & nama, tombol hati kanan
        _buildHeader(context, provider, canPop),

        const SizedBox(height: 18),

        // Banner "Kamu Tidak Sendirian"
        _buildBanner(),

        const SizedBox(height: 16),

        // Kartu Composer "Bagikan cerita atau pengalamanmu..."
        _buildComposerCard(provider),

        const SizedBox(height: 20),

        // Daftar Postingan atau Empty State
        if (posts.isEmpty) ...[
          _buildEmptyState(),
        ] else ...[
          ...posts.map(
            (post) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PostCard(
                post: post,
                currentUserId: currentUserId,
              ),
            ),
          ),
        ],

        // Padding bawah ekstra agar tidak tertutup FAB / Bottom Nav
        const SizedBox(height: 96),
      ],
    );
  }

  /// 1. Header baru Komunitas B-Care
  Widget _buildHeader(BuildContext context, PostProvider provider, bool canPop) {
    final firstName = provider.currentUser.name.trim().isNotEmpty
        ? provider.currentUser.name.trim().split(' ').first
        : 'Teman';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Tombol back bulat 40px #F0708F
            if (canPop)
              ArtikelBackButton(
                onPressed: () => Navigator.pop(context),
              )
            else
              const SizedBox(width: 40, height: 40),

            // Tombol bulat kecil ikon hati di pojok kanan atas
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: ArtikelColors.tint,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: ArtikelColors.primary.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.favorite_rounded,
                  color: ArtikelColors.primary,
                  size: 20,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Judul besar rata kiri "Komunitas B-Care" (Poppins Bold ~32, #B5405E)
        Text(
          'Komunitas B-Care',
          textAlign: TextAlign.left,
          style: GoogleFonts.poppins(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: ArtikelColors.primary,
            height: 1.15,
          ),
        ),

        const SizedBox(height: 8),

        // Subjudul "Hai, {nama}! Apa yang ingin kamu bagikan?"
        Text(
          'Hai, $firstName! Apa yang ingin kamu bagikan?',
          textAlign: TextAlign.left,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: ArtikelColors.textBody,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  /// 2. Banner "Kamu Tidak Sendirian"
  Widget _buildBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ArtikelColors.tint.withValues(alpha: 0.95),
            Colors.white,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ArtikelColors.border, width: 1.2),
        boxShadow: ArtikelColors.subtleCardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Gambar pita di kiri
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: ArtikelColors.primary.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/pita_pink.png',
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Center(
                child: Text('🎗️', style: TextStyle(fontSize: 26)),
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Teks Banner
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kamu Tidak Sendirian',
                  style: GoogleFonts.poppins(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: ArtikelColors.primary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Tempat berbagi cerita, pengalaman, dan saling menguatkan bersama keluarga B-CARE.',
                  style: GoogleFonts.poppins(
                    fontSize: 12.5,
                    height: 1.45,
                    color: ArtikelColors.textBody,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Kartu Composer
  Widget _buildComposerCard(PostProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ArtikelColors.border, width: 1.2),
        boxShadow: ArtikelColors.subtleCardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar bulat dengan border pink tipis
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ArtikelColors.accent.withValues(alpha: 0.6),
                    width: 1.5,
                  ),
                ),
                child: AppAvatar(
                  user: provider.currentUser,
                  radius: 20,
                  fontSize: 13,
                ),
              ),

              const SizedBox(width: 12),

              // Field "Bagikan cerita atau pengalamanmu..." berbentuk pill
              Expanded(
                child: InkWell(
                  onTap: _navigateToCreatePost,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 11,
                    ),
                    decoration: BoxDecoration(
                      color: ArtikelColors.inputBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: ArtikelColors.border,
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      'Bagikan cerita atau pengalamanmu...',
                      style: GoogleFonts.poppins(
                        color: ArtikelColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Garis pemisah tipis
          const Divider(height: 1, color: ArtikelColors.border),

          const SizedBox(height: 12),

          // Tombol pill lebar "Bagikan Cerita"
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: _navigateToCreatePost,
              icon: const Icon(
                Icons.favorite_rounded,
                size: 18,
                color: Colors.white,
              ),
              label: Text(
                'Bagikan Cerita',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ArtikelColors.primary,
                foregroundColor: Colors.white,
                elevation: 3,
                shadowColor: ArtikelColors.primary.withValues(alpha: 0.4),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// State Kosong Komunitas
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: ArtikelColors.tint,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      'assets/images/pita_pink.png',
                      width: 32,
                      height: 32,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Text(
                        '🎗️',
                        style: TextStyle(fontSize: 26),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Belum ada cerita.',
              style: GoogleFonts.poppins(
                color: ArtikelColors.textTitle,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Jadilah yang pertama berbagi!',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: ArtikelColors.textMuted,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _navigateToCreatePost,
              icon: const Icon(Icons.edit_rounded, size: 16),
              label: Text(
                'Tulis Cerita Pertama',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ArtikelColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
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
}

/// Shimmer Skeleton loading untuk Feed Komunitas
class _CommunitySkeletonLoading extends StatefulWidget {
  const _CommunitySkeletonLoading();

  @override
  State<_CommunitySkeletonLoading> createState() =>
      _CommunitySkeletonLoadingState();
}

class _CommunitySkeletonLoadingState extends State<_CommunitySkeletonLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.35, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final opacity = _animation.value;
        return Column(
          children: [
            // Skeleton Composer
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: ArtikelColors.tint.withValues(alpha: opacity),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            const SizedBox(height: 16),

            // Skeleton 3 Post Cards
            for (int i = 0; i < 3; i++) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: ArtikelColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color:
                                ArtikelColors.tint.withValues(alpha: opacity),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 120,
                              height: 14,
                              decoration: BoxDecoration(
                                color: ArtikelColors.tint
                                    .withValues(alpha: opacity),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: 70,
                              height: 10,
                              decoration: BoxDecoration(
                                color: ArtikelColors.tint
                                    .withValues(alpha: opacity),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      height: 14,
                      decoration: BoxDecoration(
                        color: ArtikelColors.tint.withValues(alpha: opacity),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 200,
                      height: 14,
                      decoration: BoxDecoration(
                        color: ArtikelColors.tint.withValues(alpha: opacity),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
