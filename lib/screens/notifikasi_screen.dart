import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/community_notification.dart';
import '../services/community_notification_firestore_service.dart';
import 'artikel_screen.dart';
import 'edukasi_screen.dart';
import 'home_feed_screen.dart';
import 'jadwal_kemo_screen.dart';
import 'post_detail_screen.dart';
import 'riwayat_skrining_screen.dart';

/// Jenis kategori notifikasi B-Care (untuk item lama / lokal).
enum NotificationType { skrining, jadwalKemo, artikel, edukasi, forum, komunitas }

/// Model data item notifikasi lokal (tipe lama / notifikasi terjadwal/kemo).
/// Notifikasi komunitas menggunakan [CommunityNotification] dari Firestore.
class BcareNotificationItem {
  final String id;
  final NotificationType type;
  final String title;
  final String description;
  final String time;
  final IconData icon;
  bool isRead;

  BcareNotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    this.isRead = false,
  });
}

/// Halaman Notifikasi B-Care — menggabungkan notifikasi lokal (lama) dan
/// notifikasi komunitas dari Firestore.
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  // Palet Warna B-Care
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _palePinkBg = Color(0xFFFFECEF);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  // Filter: 0 = Semua, 1 = Belum Dibaca
  int _selectedFilterIndex = 0;

  // Notifikasi lokal (lama — kemoterapi, artikel, dll)
  late final List<BcareNotificationItem> _localNotifications;

  // Notifikasi komunitas dari Firestore
  List<CommunityNotification> _communityNotifications = [];
  StreamSubscription<List<CommunityNotification>>? _communityNotifSub;

  @override
  void initState() {
    super.initState();
    _localNotifications = [
      BcareNotificationItem(
        id: '1',
        type: NotificationType.skrining,
        title: 'Hasil Skrining Sudah Tersedia',
        description: 'Hasil skrining payudaramu sudah dapat dilihat.',
        time: 'Hari ini, 09.30',
        icon: Icons.assignment_turned_in_rounded,
        isRead: false,
      ),
      BcareNotificationItem(
        id: '2',
        type: NotificationType.jadwalKemo,
        title: 'Jadwal Kemoterapi',
        description: 'Kamu memiliki jadwal kemoterapi yang akan datang.',
        time: 'Kemarin, 15.20',
        icon: Icons.calendar_month_rounded,
        isRead: false,
      ),
      BcareNotificationItem(
        id: '3',
        type: NotificationType.artikel,
        title: 'Artikel Baru untukmu',
        description: 'Yuk baca informasi terbaru seputar kesehatan payudara.',
        time: '2 hari lalu',
        icon: Icons.article_rounded,
        isRead: false,
      ),
      BcareNotificationItem(
        id: '4',
        type: NotificationType.edukasi,
        title: 'Materi Edukasi Baru',
        description: 'Ada materi edukasi baru yang bisa kamu pelajari.',
        time: '3 hari lalu',
        icon: Icons.school_rounded,
        isRead: true,
      ),
      BcareNotificationItem(
        id: '5',
        type: NotificationType.forum,
        title: 'Aktivitas Forum',
        description: 'Ada aktivitas baru di Forum B-Care.',
        time: '5 hari lalu',
        icon: Icons.forum_rounded,
        isRead: true,
      ),
    ];

    _startCommunityStream();
  }

  void _startCommunityStream() {
    _communityNotifSub = CommunityNotificationFirestoreService
        .notificationsStream()
        .listen(
      (notifs) {
        if (mounted) {
          setState(() {
            _communityNotifications = notifs;
          });
        }
      },
      onError: (e) {
        // Stream error tidak perlu ditampilkan ke pengguna
      },
    );
  }

  @override
  void dispose() {
    _communityNotifSub?.cancel();
    super.dispose();
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────

  /// Jumlah total belum dibaca dari kedua sumber
  int get _totalUnreadCount {
    final localUnread = _localNotifications.where((n) => !n.isRead).length;
    final communityUnread = _communityNotifications.where((n) => !n.isRead).length;
    return localUnread + communityUnread;
  }

  /// Total semua notifikasi
  int get _totalCount =>
      _localNotifications.length + _communityNotifications.length;

  /// Menandai semua notifikasi menjadi sudah dibaca
  void _markAllAsRead() {
    setState(() {
      for (var n in _localNotifications) {
        n.isRead = true;
      }
    });
    // Tandai notifikasi komunitas di Firestore
    CommunityNotificationFirestoreService.markAllAsRead();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Semua notifikasi telah ditandai sebagai dibaca',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
        ),
        backgroundColor: _primaryPink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1500),
      ),
    );
  }

  /// Menangani ketukan pada kartu notifikasi lokal (lama)
  void _onLocalNotificationTapped(BcareNotificationItem item) {
    setState(() {
      item.isRead = true;
    });

    switch (item.type) {
      case NotificationType.skrining:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RiwayatSkriningScreen()),
        );
        break;
      case NotificationType.jadwalKemo:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const JadwalKemoScreen()),
        );
        break;
      case NotificationType.artikel:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ArtikelScreen()),
        );
        break;
      case NotificationType.edukasi:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const EdukasiScreen()),
        );
        break;
      case NotificationType.forum:
      case NotificationType.komunitas:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const HomeFeedScreen()),
        );
        break;
    }
  }

  /// Menangani ketukan pada kartu notifikasi komunitas (Firestore)
  Future<void> _onCommunityNotificationTapped(CommunityNotification notif) async {
    // Tandai terbaca di Firestore
    if (!notif.isRead) {
      await CommunityNotificationFirestoreService.markAsRead(notif.id);
    }

    if (!mounted) return;

    if (notif.type == 'post_removed') {
      // Post sudah dihapus — buka komunitas dengan pesan
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const HomeFeedScreen()),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Postingan ini tidak lagi tersedia di komunitas.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
          ),
          backgroundColor: _primaryPink,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    } else {
      // post_held, post_under_review, post_approved, report_ignored → buka detail post
      if (notif.postId.isNotEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PostDetailScreen(postId: notif.postId),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Bangun daftar campuran berdasarkan filter
    // Notifikasi komunitas ditampilkan pertama (terbaru), lalu lokal
    final filteredCommunity = _selectedFilterIndex == 1
        ? _communityNotifications.where((n) => !n.isRead).toList()
        : _communityNotifications;

    final filteredLocal = _selectedFilterIndex == 1
        ? _localNotifications.where((n) => !n.isRead).toList()
        : _localNotifications;

    final isEmpty = filteredCommunity.isEmpty && filteredLocal.isEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildHeader(),
      body: Column(
        children: [
          // 2. Baris Filter: "Semua" | "Belum Dibaca"
          _buildFilterBar(),

          const Divider(color: Color(0xFFF2F2F2), thickness: 1, height: 1),

          // 3 & 5. Daftar Notifikasi atau Empty State
          Expanded(
            child: isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    itemCount: filteredCommunity.length + filteredLocal.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index < filteredCommunity.length) {
                        return _buildCommunityNotificationCard(
                          filteredCommunity[index],
                        );
                      }
                      final localIndex = index - filteredCommunity.length;
                      return _buildLocalNotificationCard(filteredLocal[localIndex]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildHeader() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      leadingWidth: 56,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12.0),
        child: Center(
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFEEEEEE), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: _textDark,
                size: 18,
              ),
            ),
          ),
        ),
      ),
      title: Text(
        'Notifikasi',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: _textDark,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Center(
            child: InkWell(
              onTap: _markAllAsRead,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Text(
                  'Tandai semua dibaca',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _primaryPink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ─── Filter Bar ───────────────────────────────────────────────────────────

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          _buildFilterChip(
            label: 'Semua',
            count: _totalCount,
            isSelected: _selectedFilterIndex == 0,
            onTap: () => setState(() => _selectedFilterIndex = 0),
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            label: 'Belum Dibaca',
            count: _totalUnreadCount,
            isSelected: _selectedFilterIndex == 1,
            onTap: () => setState(() => _selectedFilterIndex = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? _primaryPink : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? _primaryPink : const Color(0xFFE5E5E5),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _primaryPink.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.white : _textGrey,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.25)
                      : const Color(0xFFF0F0F0),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? Colors.white : _textGrey,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ─── Kartu Notifikasi Komunitas (Firestore) ───────────────────────────────

  /// Mengembalikan ikon konsisten sesuai tipe notifikasi komunitas.
  IconData _communityIcon(String type) {
    switch (type) {
      case 'post_held':
        return Icons.pause_circle_outline_rounded;
      case 'post_under_review':
        return Icons.manage_search_rounded;
      case 'post_approved':
        return Icons.check_circle_outline_rounded;
      case 'report_ignored':
        return Icons.thumb_up_alt_outlined;
      case 'post_removed':
        return Icons.delete_outline_rounded;
      default:
        return Icons.groups_rounded;
    }
  }

  /// Format [DateTime] ke teks waktu relatif sederhana.
  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
    if (diff.inDays < 1) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return 'Kemarin';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  Widget _buildCommunityNotificationCard(CommunityNotification notif) {
    return InkWell(
      onTap: () => _onCommunityNotificationTapped(notif),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notif.isRead ? Colors.white : const Color(0xFFFFF9FA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: notif.isRead ? const Color(0xFFEEEEEE) : _cardBorderColor,
            width: notif.isRead ? 1 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: notif.isRead
                  ? Colors.black.withValues(alpha: 0.02)
                  : _primaryPink.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ikon komunitas
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: notif.isRead ? const Color(0xFFF7F7F7) : _palePinkBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _communityIcon(notif.type),
                size: 22,
                color: notif.isRead ? const Color(0xFF9E9E9E) : _primaryPink,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: notif.isRead
                                ? FontWeight.w600
                                : FontWeight.bold,
                            color: _textDark,
                          ),
                        ),
                      ),
                      if (!notif.isRead) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: _primaryPink,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 4),

                  Text(
                    notif.message,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: const Color(0xFF666666),
                      height: 1.35,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: Color(0xFF9E9E9E),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTime(notif.createdAt),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFF9E9E9E),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Badge sumber: "Komunitas"
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: _palePinkBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Komunitas',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _primaryPink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Kartu Notifikasi Lokal (lama) ────────────────────────────────────────

  Widget _buildLocalNotificationCard(BcareNotificationItem item) {
    return InkWell(
      onTap: () => _onLocalNotificationTapped(item),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: item.isRead ? Colors.white : const Color(0xFFFFF9FA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: item.isRead ? const Color(0xFFEEEEEE) : _cardBorderColor,
            width: item.isRead ? 1 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: item.isRead
                  ? Colors.black.withValues(alpha: 0.02)
                  : _primaryPink.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: item.isRead ? const Color(0xFFF7F7F7) : _palePinkBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.icon,
                size: 22,
                color: item.isRead ? const Color(0xFF9E9E9E) : _primaryPink,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight: item.isRead
                                ? FontWeight.w600
                                : FontWeight.bold,
                            color: _textDark,
                          ),
                        ),
                      ),
                      if (!item.isRead) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: _primaryPink,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 4),

                  Text(
                    item.description,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: const Color(0xFF666666),
                      height: 1.35,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 12,
                        color: Color(0xFF9E9E9E),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        item.time,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Empty State ──────────────────────────────────────────────────────────

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                color: _palePinkBg,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _primaryPink.withValues(alpha: 0.1),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.notifications_off_outlined,
                size: 46,
                color: Color(0xFFDCA4AD),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Belum ada notifikasi',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Notifikasi baru akan muncul di sini.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.normal,
                color: _textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
