import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'artikel_common.dart';

/// Menampilkan foto lampiran postingan dengan sudut membulat, tinggi dibatasi,
/// placeholder loading, error state, dan layar penuh (InteractiveViewer) saat ditekan.
class PostImageView extends StatelessWidget {
  final String imageUrl;
  final double maxHeight;
  final double borderRadius;

  const PostImageView({
    super.key,
    required this.imageUrl,
    this.maxHeight = 220,
    this.borderRadius = 14,
  });

  void _openFullscreen(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _FullscreenPostImagePage(imageUrl: imageUrl),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openFullscreen(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: maxHeight,
            minHeight: 120,
            minWidth: double.infinity,
          ),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            width: double.infinity,
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(
              height: maxHeight.clamp(120, 180),
              width: double.infinity,
              color: ArtikelColors.inputBg,
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ArtikelColors.primarySoft,
                ),
              ),
            ),
            errorWidget: (_, _, _) => Container(
              height: 120,
              width: double.infinity,
              color: ArtikelColors.tint.withValues(alpha: 0.45),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.broken_image_outlined,
                    color: ArtikelColors.primarySoft,
                    size: 28,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Foto tidak dapat dimuat',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: ArtikelColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FullscreenPostImagePage extends StatelessWidget {
  final String imageUrl;

  const _FullscreenPostImagePage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (_, _) => const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                  errorWidget: (_, _, _) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white70,
                        size: 40,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Foto tidak dapat dimuat',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Tutup',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
