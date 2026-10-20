import 'package:flutter/material.dart';

/// Latar belakang dekoratif blob pink lembut di bagian atas dan bawah layar auth
/// Menggunakan aset bg_blob_pink.png dengan rotasi/skala/opacity.
/// Terbungkus IgnorePointer dan Stack agar tidak bergeser saat keyboard muncul dan
/// tidak menghalangi sentuhan.
class PinkBlobBackground extends StatelessWidget {
  final Widget child;
  final bool showTopBlob;
  final bool showBottomBlob;

  const PinkBlobBackground({
    super.key,
    required this.child,
    this.showTopBlob = true,
    this.showBottomBlob = true,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Stack(
      children: [
        // Background putih dasar
        const Positioned.fill(
          child: ColoredBox(color: Colors.white),
        ),

        // Blob atas (bergelombang ke bawah, tepi lurus tersembunyi di atas layar)
        if (showTopBlob)
          Positioned(
            top: -size.width * 0.28,
            left: -size.width * 0.18,
            child: IgnorePointer(
              child: Transform.flip(
                flipY: true,
                child: Opacity(
                  opacity: 0.85,
                  child: Image.asset(
                    'assets/images/bg_blob_pink.png',
                    width: size.width * 1.38,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),

        // Blob bawah (bergelombang ke atas, tepi lurus tersembunyi di bawah layar)
        if (showBottomBlob)
          Positioned(
            bottom: -size.width * 0.26,
            left: -size.width * 0.18,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.75,
                child: Image.asset(
                  'assets/images/bg_blob_pink.png',
                  width: size.width * 1.40,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),

        // Konten utama
        child,
      ],
    );
  }
}
