import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/comment.dart';
import '../widgets/artikel_common.dart';
import 'app_avatar.dart';

/// Widget untuk menampilkan baris komentar dan balasan (reply) berdesain selaras
class CommentTile extends StatelessWidget {
  final Comment comment;
  final String currentUserId;
  final VoidCallback? onReplyTap;
  final VoidCallback? onDeleteTap;

  const CommentTile({
    super.key,
    required this.comment,
    this.currentUserId = '',
    this.onReplyTap,
    this.onDeleteTap,
  });

  String _formatTimeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} mnt';
    if (diff.inHours < 24) return '${diff.inHours} jam';
    if (diff.inDays == 1) return 'Kemarin';
    return '${diff.inDays} hari';
  }

  @override
  Widget build(BuildContext context) {
    final isReply = comment.isReply;
    final isOwner = currentUserId.isNotEmpty &&
        (comment.author.id == currentUserId ||
            (currentUserId == '5yFEr30QhLhmhYiAYg3ecJ5636J2' &&
                comment.author.id == 'user_carmenita') ||
            (currentUserId == 'user_carmenita' &&
                comment.author.id == '5yFEr30QhLhmhYiAYg3ecJ5636J2'));

    return Padding(
      padding: EdgeInsets.only(
        left: isReply ? 46.0 : 18.0,
        right: 18.0,
        top: 6.0,
        bottom: 6.0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar kecil 36px (radius 18)
          Container(
            padding: const EdgeInsets.all(1.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: ArtikelColors.border,
                width: 1.2,
              ),
            ),
            child: AppAvatar(
              user: comment.author,
              radius: isReply ? 15 : 18,
              fontSize: isReply ? 11 : 12,
            ),
          ),

          const SizedBox(width: 10),

          // Bubble Komentar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14.0,
                    vertical: 10.0,
                  ),
                  decoration: BoxDecoration(
                    color: ArtikelColors.disclaimerBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: ArtikelColors.border,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Nama Penulis, Badge "Kamu" (jika pemilik), dan Waktu
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    comment.author.name,
                                    style: GoogleFonts.poppins(
                                      color: ArtikelColors.textTitle,
                                      fontWeight: FontWeight.w600,
                                      fontSize: isReply ? 12.5 : 13,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isOwner) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ArtikelColors.tint,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Kamu',
                                      style: GoogleFonts.poppins(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        color: ArtikelColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),

                          // Waktu komentar
                          Text(
                            _formatTimeAgo(comment.createdAt),
                            style: GoogleFonts.poppins(
                              color: ArtikelColors.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      // Isi Teks Komentar
                      Text(
                        comment.text,
                        textAlign: TextAlign.left,
                        style: GoogleFonts.poppins(
                          color: ArtikelColors.textBody,
                          fontSize: 13.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Baris Aksi Komentar: Balas dan Hapus
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 4),
                  child: Row(
                    children: [
                      if (onReplyTap != null)
                        InkWell(
                          onTap: onReplyTap,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              'Balas',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: ArtikelColors.primary,
                              ),
                            ),
                          ),
                        ),
                      if (isOwner && onDeleteTap != null) ...[
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: onDeleteTap,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            child: Text(
                              'Hapus',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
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
