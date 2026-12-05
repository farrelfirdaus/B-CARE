import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/auth_service.dart';
import 'artikel_screen.dart';
import 'edukasi_screen.dart';
import 'home_feed_screen.dart';
import 'jadwal_kemo_screen.dart';
import 'post_detail_screen.dart';
import 'riwayat_skrining_screen.dart';
import 'sadari_screen.dart';

/// Halaman Notifikasi B-Care — membaca notifikasi secara realtime dari
/// koleksi `users/{uid}/notifications` menggunakan StreamBuilder.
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

  String get _uid {
    final fbUid = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (fbUid.isNotEmpty) return fbUid;
    return AuthService.currentUserId;
  }

  CollectionReference<Map<String, dynamic>>? get _notificationsRef {
    final uid = _uid;
    if (uid.isEmpty) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('notifications');
  }

  DateTime _parseCreatedAt(Map<String, dynamic> data) {
    final raw = data['createdAt'] ?? data['timestamp'];
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) {
      return DateTime.tryParse(raw) ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  bool _isNotificationRead(Map<String, dynamic> data) {
    if (data['read'] is bool) return data['read'] as bool;
    if (data['isRead'] is bool) return data['isRead'] as bool;
    return false;
  }

  /// Menandai semua notifikasi di `users/{uid}/notifications` menjadi `read: true`
  Future<void> _markAllAsRead() async {
    final ref = _notificationsRef;
    if (ref == null) return;

    try {
      final snapshot = await ref.get();
      final unreadDocs =
          snapshot.docs.where((doc) => !_isNotificationRead(doc.data())).toList();
      if (unreadDocs.isNotEmpty) {
        final batch = FirebaseFirestore.instance.batch();
        for (final doc in unreadDocs) {
          batch.update(doc.reference, {'read': true});
        }
        await batch.commit();
      }
    } catch (_) {}

    if (!mounted) return;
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

  /// Menangani ketukan pada kartu notifikasi: tandai `read: true` lalu arahkan sesuai tipe
  Future<void> _onNotificationTapped(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) async {
    final data = doc.data();
    final isRead = _isNotificationRead(data);
    if (!isRead) {
      try {
        await doc.reference.update({'read': true});
      } catch (_) {}
    }

    if (!mounted) return;

    final type = (data['type'] as String?) ?? '';
    final postId = (data['postId'] as String?) ?? '';

    if (type == 'post_removed') {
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
    } else if (postId.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PostDetailScreen(postId: postId),
        ),
      );
    } else {
      switch (type) {
        case 'skrining':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RiwayatSkriningScreen()),
          );
          break;
        case 'sadari':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SadariScreen()),
          );
          break;
        case 'jadwalKemo':
        case 'jadwal_kemo':
        case 'kemo':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const JadwalKemoScreen()),
          );
          break;
        case 'artikel':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ArtikelScreen()),
          );
          break;
        case 'edukasi':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EdukasiScreen()),
          );
          break;
        case 'forum':
        case 'komunitas':
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HomeFeedScreen()),
          );
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ref = _notificationsRef;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildHeader(),
      body: ref == null
          ? Column(
              children: [
                _buildFilterBar(totalCount: 0, unreadCount: 0),
                const Divider(color: Color(0xFFF2F2F2), thickness: 1, height: 1),
                Expanded(child: _buildEmptyState()),
              ],
            )
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: ref.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return Column(
                    children: [
                      _buildFilterBar(totalCount: 0, unreadCount: 0),
                      const Divider(
                        color: Color(0xFFF2F2F2),
                        thickness: 1,
                        height: 1,
                      ),
                      const Expanded(
                        child: Center(
                          child: CircularProgressIndicator(
                            color: _primaryPink,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                final docs = List<QueryDocumentSnapshot<Map<String, dynamic>>>.from(
                  snapshot.data?.docs ?? const [],
                );

                // Urutkan terbaru di atas
                docs.sort(
                  (a, b) => _parseCreatedAt(b.data())
                      .compareTo(_parseCreatedAt(a.data())),
                );

                final totalCount = docs.length;
                final unreadCount =
                    docs.where((d) => !_isNotificationRead(d.data())).length;

                final filteredDocs = _selectedFilterIndex == 1
                    ? docs.where((d) => !_isNotificationRead(d.data())).toList()
                    : docs;

                return Column(
                  children: [
                    // Baris Filter: "Semua" | "Belum Dibaca"
                    _buildFilterBar(
                      totalCount: totalCount,
                      unreadCount: unreadCount,
                    ),

                    const Divider(
                      color: Color(0xFFF2F2F2),
                      thickness: 1,
                      height: 1,
                    ),

                    // Daftar Notifikasi atau Empty State
                    Expanded(
                      child: filteredDocs.isEmpty
                          ? _buildEmptyState()
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                              itemCount: filteredDocs.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                return _buildNotificationCard(
                                  filteredDocs[index],
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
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

  Widget _buildFilterBar({
    required int totalCount,
    required int unreadCount,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        children: [
          _buildFilterChip(
            label: 'Semua',
            count: totalCount,
            isSelected: _selectedFilterIndex == 0,
            onTap: () => setState(() => _selectedFilterIndex = 0),
          ),
          const SizedBox(width: 10),
          _buildFilterChip(
            label: 'Belum Dibaca',
            count: unreadCount,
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

  // ─── Kartu Notifikasi Firestore (`users/{uid}/notifications`) ────────────

  /// Mengembalikan ikon konsisten sesuai tipe notifikasi.
  IconData _notificationIcon(String type) {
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
      case 'skrining':
        return Icons.assignment_turned_in_rounded;
      case 'sadari':
        return Icons.favorite_rounded;
      case 'jadwalKemo':
      case 'jadwal_kemo':
      case 'kemo':
        return Icons.calendar_month_rounded;
      case 'artikel':
        return Icons.article_rounded;
      case 'edukasi':
        return Icons.school_rounded;
      case 'forum':
      case 'komunitas':
        return Icons.forum_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  /// Format [DateTime] ke teks waktu relatif sederhana.
  String _formatTime(DateTime dt) {
    if (dt.millisecondsSinceEpoch == 0) return 'Baru saja';
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes} menit lalu';
    if (diff.inDays < 1) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return 'Kemarin';
    if (diff.inDays < 7) return '${diff.inDays} hari lalu';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  Widget _buildNotificationCard(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final isRead = _isNotificationRead(data);
    final title = (data['title'] as String?) ?? 'Notifikasi';
    final message = (data['message'] as String?) ??
        (data['body'] as String?) ??
        (data['description'] as String?) ??
        '';
    final type = (data['type'] as String?) ?? '';
    final createdAt = _parseCreatedAt(data);

    return InkWell(
      onTap: () => _onNotificationTapped(doc),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isRead ? Colors.white : const Color(0xFFFFF9FA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isRead ? const Color(0xFFEEEEEE) : _cardBorderColor,
            width: isRead ? 1 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isRead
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
            // Ikon notifikasi
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isRead ? const Color(0xFFF7F7F7) : _palePinkBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _notificationIcon(type),
                size: 22,
                color: isRead ? const Color(0xFF9E9E9E) : _primaryPink,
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
                          title,
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            fontWeight:
                                isRead ? FontWeight.w600 : FontWeight.bold,
                            color: _textDark,
                          ),
                        ),
                      ),
                      if (!isRead) ...[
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

                  if (message.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: const Color(0xFF666666),
                        height: 1.35,
                      ),
                    ),
                  ],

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
                        _formatTime(createdAt),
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
