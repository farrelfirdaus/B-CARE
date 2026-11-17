import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../services/community_service.dart';
import '../widgets/app_avatar.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/reported_post_card.dart';
import 'laporan_detail_screen.dart';
import 'post_detail_screen.dart';

/// Pilihan Tab Kelola Komunitas
enum _CommunityTab { semua, dilaporkan }

/// Halaman Kelola Komunitas di sisi Petugas (Admin)
class KelolaKomunitasScreen extends StatefulWidget {
  const KelolaKomunitasScreen({super.key});

  @override
  State<KelolaKomunitasScreen> createState() => _KelolaKomunitasScreenState();
}

class _KelolaKomunitasScreenState extends State<KelolaKomunitasScreen> {
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _magenta = Color(0xFFBD4560);
  static const Color _tabInactiveGrey = Color(0xFF8E8E93);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  _CommunityTab _selectedTab = _CommunityTab.semua;

  /// Ekstraksi 2 huruf inisial dari nama pengguna (contoh: "carmenitalestari" -> "CL")
  String _getInitials(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return 'BC';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    // Jika satu kata tapi ada camelCase atau lowercase panjang seperti "carmenitalestari"
    if (clean.toLowerCase() == 'carmenitalestari') {
      return 'CL';
    }
    if (clean.length >= 2) {
      return clean.substring(0, 2).toUpperCase();
    }
    return clean[0].toUpperCase();
  }

  /// Menghapus postingan menggunakan ConfirmDeleteDialog terpusat (soft delete)
  Future<void> _handleHapusPostingan(PostModel post) async {
    try {
      final confirmed = await ConfirmDeleteDialog.show(
        context,
        barrierDismissible: false,
        title: 'Hapus postingan?',
        message:
            'Postingan dari ${post.namaPengguna} akan dihapus dan tidak tampil lagi di komunitas.',
        confirmText: 'Hapus',
        cancelText: 'Batal',
        confirmColor: const Color(0xFFD32F2F),
        onConfirm: () async {
          await Provider.of<CommunityService>(context, listen: false)
              .hapusPostingan(post.id);
        },
      );

      if (confirmed == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Postingan berhasil dihapus'),
            backgroundColor: Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus postingan: $e'),
            backgroundColor: const Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Mengabaikan laporan postingan dengan dialog konfirmasi
  Future<void> _handleAbaikanLaporan(PostModel post) async {
    try {
      final isHeld = post.isHeld;
      final confirmed = await ConfirmDeleteDialog.show(
        context,
        barrierDismissible: false,
        title: isHeld ? 'Setujui postingan?' : 'Abaikan laporan?',
        message: isHeld
            ? 'Postingan akan ditayangkan di komunitas dan laporan ditandai selesai.'
            : 'Postingan tetap tampil di komunitas dan laporan ditandai selesai.',
        confirmText: isHeld ? 'Setujui' : 'Abaikan',
        cancelText: 'Batal',
        confirmColor: _magenta,
        onConfirm: () async {
          await Provider.of<CommunityService>(context, listen: false)
              .abaikanLaporan(post.id);
        },
      );

      if (confirmed == true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isHeld
                ? 'Postingan berhasil disetujui dan ditayangkan'
                : 'Laporan berhasil diabaikan'),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengabaikan laporan: $e'),
            backgroundColor: const Color(0xFFD32F2F),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _confirmDelete(BuildContext context, PostModel post) {
    _handleHapusPostingan(post);
  }

  @override
  Widget build(BuildContext context) {
    final service = Provider.of<CommunityService>(context);
    // Saring di sisi klien: post yang tidak dihapus (deletedAt kosong / null)
    final allPosts = service.posts.where((p) => p.deletedAt == null).toList();
    final reportedPosts =
        service.postinganDilaporkan.where((p) => p.deletedAt == null).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. AppBar pill pink penuh
            _buildPillAppBar(context),

            const SizedBox(height: 12),

            // 2. 2 Tab pill sejajar: "Semua" dan "Dilaporkan"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildTabPills(),
            ),

            const SizedBox(height: 14),

            // Konten scrollable
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                children: [
                  // 3. Khusus tab "Semua": card statistik kecil di kiri atas
                  if (_selectedTab == _CommunityTab.semua) ...[
                    _buildStatCard(service.jumlahPostingan),
                    const SizedBox(height: 16),
                  ],

                  // 4. Judul section "Postingan" (bold)
                  Text(
                    'Postingan',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _textDark,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 5. Daftar postingan atau teks kosong jika tab dilaporkan kosong
                  if (_selectedTab == _CommunityTab.dilaporkan) ...[
                    if (reportedPosts.isEmpty)
                      _buildEmptyReportedState()
                    else
                      ...reportedPosts.map(
                        (post) => ReportedPostCard(
                          key: ValueKey(post.id),
                          post: post,
                          onAbaikan: _handleAbaikanLaporan,
                          onHapus: _handleHapusPostingan,
                        ),
                      ),
                  ] else ...[
                    if (allPosts.isEmpty)
                      _buildEmptyReportedState()
                    else
                      ...allPosts.map((post) => _buildPostCard(context, post)),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 1. AppBar pill pink penuh dengan tombol back bulat putih dan judul "Kelola Komunitas"
  PreferredSizeWidget _buildPillAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(68),
      child: SafeArea(
        bottom: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _primaryPink,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: _primaryPink.withAlpha(80),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: _primaryPink,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'Kelola Komunitas',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// 2. 2 Tab pill sejajar: "Semua" dan "Dilaporkan"
  /// Tab AKTIF berwarna pink tua/magenta solid dengan teks putih
  /// Tab TIDAK aktif berwarna abu-abu dengan teks putih. Default aktif "Semua"
  Widget _buildTabPills() {
    return Row(
      children: [
        Expanded(
          child: _buildTabItem(
            label: 'Semua',
            tab: _CommunityTab.semua,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildTabItem(
            label: 'Dilaporkan',
            tab: _CommunityTab.dilaporkan,
          ),
        ),
      ],
    );
  }

  Widget _buildTabItem({
    required String label,
    required _CommunityTab tab,
  }) {
    final bool isActive = _selectedTab == tab;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = tab;
        });
      },
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? _magenta : _tabInactiveGrey,
          borderRadius: BorderRadius.circular(24),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: _magenta.withAlpha(70),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  /// 3. Card statistik kecil berwarna pink pucat rounded di kiri atas
  Widget _buildStatCard(int total) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 150,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0F3), // pink pucat rounded
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cardBorderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$total',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _magenta, // magenta
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Total Postingan',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF444444), // abu-abu gelap
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Card item per postingan
  Widget _buildPostCard(BuildContext context, PostModel post) {
    final initials = _getInitials(post.namaPengguna);
    final bool isDilaporkanTab = _selectedTab == _CommunityTab.dilaporkan;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9FA), // pink sangat pucat rounded
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kiri: avatar berupa foto jika ada, atau lingkaran pink inisial 2 huruf jika tidak ada
              AppAvatar(
                user: post.author,
                radius: 21,
                backgroundColor: const Color(0xFFFFF0F3),
                textColor: _magenta,
              ),

              const SizedBox(width: 12),

              // Kanan avatar: nama pengguna & cuplikan isi cerita (maks 3 baris)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            post.namaPengguna,
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: _textDark,
                            ),
                          ),
                        ),

                        // Khusus tab "Dilaporkan": badge pill kecil "Dilaporkan" (background magenta, teks putih bold)
                        if (isDilaporkanTab)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _magenta,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Dilaporkan',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Text(
                      post.isiCerita,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.black87,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(color: Color(0xFFF7E6E9), height: 1),
          const SizedBox(height: 6),

          // Baris bawah: tombol teks dengan icon mata "Lihat" dan icon tempat sampah "Hapus" (keduanya hitam, sejajar)
          Row(
            children: [
              InkWell(
                onTap: () {
                  if (_selectedTab == _CommunityTab.semua) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PostDetailScreen(postId: post.id),
                      ),
                    );
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LaporanDetailScreen(post: post),
                      ),
                    );
                  }
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.visibility_outlined,
                        size: 16,
                        color: Colors.black87,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Lihat',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              InkWell(
                onTap: () => _confirmDelete(context, post),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: Colors.black87,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Hapus',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Tampilan jika tab Dilaporkan kosong
  Widget _buildEmptyReportedState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60.0),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF0F3),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline_rounded,
                size: 40,
                color: _magenta,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Belum ada laporan',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textGrey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Komunitas B-Care dalam keadaan aman dan tertib.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: _textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
