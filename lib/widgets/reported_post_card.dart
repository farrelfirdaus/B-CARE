import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../screens/post_detail_screen.dart';
import '../services/community_service.dart';
import 'app_avatar.dart';
import 'post_image_view.dart';

/// Card untuk menampilkan postingan yang dilaporkan pada tab "Dilaporkan"
class ReportedPostCard extends StatefulWidget {
  final PostModel post;
  final Future<void> Function(PostModel post) onAbaikan;
  final Future<void> Function(PostModel post) onHapus;

  const ReportedPostCard({
    super.key,
    required this.post,
    required this.onAbaikan,
    required this.onHapus,
  });

  @override
  State<ReportedPostCard> createState() => _ReportedPostCardState();
}

class _ReportedPostCardState extends State<ReportedPostCard> {
  bool _isAbaikanLoading = false;

  static const Color _crimson = Color(0xFFD32F2F);
  static const Color _magenta = Color(0xFFBD4560);
  static const Color _cardBg = Color(0xFFFFF9FA);
  static const Color _tintedBoxBg = Color(0xFFFFF0F3);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);
  static const Color _buttonBorderColor = Color(0xFFE89BA8);
  static const Color _textDark = Color(0xFF222222);

  /// Ekstraksi 2 huruf inisial dari nama pengguna
  String _getInitials(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return 'BC';
    final parts = clean.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    if (clean.toLowerCase() == 'carmenitalestari') {
      return 'CL';
    }
    if (clean.length >= 2) {
      return clean.substring(0, 2).toUpperCase();
    }
    return clean[0].toUpperCase();
  }

  /// Format alasan laporan:
  /// Menampilkan alasan paling banyak dilaporkan, dan jika ada variasi lain ditambahkan "+N alasan lainnya"
  String _formatReportReason(List<String> reasons) {
    if (reasons.isEmpty) return '-';

    final Map<String, int> freq = {};
    for (final r in reasons) {
      freq[r] = (freq[r] ?? 0) + 1;
    }

    String mostFrequent = reasons.first;
    int maxCount = 0;
    for (final entry in freq.entries) {
      if (entry.value > maxCount) {
        maxCount = entry.value;
        mostFrequent = entry.key;
      }
    }

    final otherReasonsCount = freq.keys.length - 1;
    if (otherReasonsCount > 0) {
      return '$mostFrequent +$otherReasonsCount alasan lainnya';
    }
    return mostFrequent;
  }

  Future<void> _handleAbaikanTap() async {
    if (_isAbaikanLoading) return;
    setState(() => _isAbaikanLoading = true);
    try {
      await widget.onAbaikan(widget.post);
    } finally {
      if (mounted) {
        setState(() => _isAbaikanLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    int count = post.jumlahLaporan;
    List<String> reasons = post.alasanLaporan;
    try {
      final service = Provider.of<CommunityService>(context, listen: false);
      count = service.getReportCountForPost(post);
      reasons = service.getReportReasonsForPost(post);
    } catch (_) {}
    final displayReason = _formatReportReason(reasons);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Di atas card: heading merah tebal "Dilaporkan N kali" + badge "Ditahan" jika post held
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Row(
            children: [
              Text(
                'Dilaporkan $count kali',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _crimson,
                ),
              ),
              if (post.isHeld) ...[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.pause_circle_outline_rounded,
                          size: 13, color: Color(0xFFD97706)),
                      const SizedBox(width: 4),
                      Text(
                        'Ditahan',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),

        // 2. Card: avatar inisial, username, post text truncated (~3 baris "..."), dan kotak alasan laporan
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PostDetailScreen(postId: post.id),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _cardBorderColor, width: 1.1),
                boxShadow: [
                  BoxShadow(
                    color: _magenta.withAlpha(10),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Avatar: foto jika ada, atau inisial 2 huruf jika tidak ada
                      AppAvatar(
                        user: post.author,
                        radius: 21,
                        backgroundColor: _tintedBoxBg,
                        textColor: _magenta,
                      ),

                      const SizedBox(width: 12),

                      // Nama pengguna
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
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Isi postingan dipotong ~3 baris dengan "..."
                  Text(
                    post.isiCerita,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      color: const Color(0xFF333333),
                      height: 1.4,
                    ),
                  ),

                  if (post.imageUrl != null && post.imageUrl!.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    PostImageView(
                      imageUrl: post.imageUrl!,
                      maxHeight: 180,
                      borderRadius: 12,
                    ),
                  ],

                  const SizedBox(height: 10),

                  // 3. Kotak rounded tinted dengan label "Alasan laporan" dan teks alasan berwarna accent
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: _tintedBoxBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _cardBorderColor, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alasan laporan',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _textDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          displayReason,
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: _magenta,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        // 4. Di bawah card: dua tombol dengan lebar sama (equal-width)
        Row(
          children: [
            // "Abaikan Laporan": muted/faded pink, outlined style
            Expanded(
              child: SizedBox(
                height: 42,
                child: OutlinedButton(
                  onPressed: _isAbaikanLoading ? null : _handleAbaikanTap,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _buttonBorderColor, width: 1.2),
                    backgroundColor: _tintedBoxBg,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: _isAbaikanLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: _magenta,
                          ),
                        )
                      : Text(
                          'Abaikan Laporan',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _magenta,
                          ),
                        ),
                ),
              ),
            ),

            const SizedBox(width: 10),

            // "Hapus Postingan": solid crimson, teks putih bold
            Expanded(
              child: SizedBox(
                height: 42,
                child: ElevatedButton(
                  onPressed: () => widget.onHapus(post),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _crimson,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    'Hapus Postingan',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),
      ],
    );
  }
}
