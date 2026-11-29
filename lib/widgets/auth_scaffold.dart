import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'auth_back_button.dart';
import 'auth_styles.dart';
import 'pink_blob_background.dart';

/// Header standar untuk layar autentikasi (Judul besar Inter 32sp + Subjudul Inter 14sp)
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isKeyboardOpen;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.isKeyboardOpen = false,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final hScale = (screenHeight / 800.0).clamp(0.9, 1.15);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: isKeyboardOpen ? 100.0 : 194.0 * hScale,
        ),
        Text(
          title,
          style: AuthStyles.titleStyle,
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: AuthStyles.subtitleStyle,
        ),
      ],
    );
  }
}

/// Scaffold bersama untuk halaman autentikasi B-Care (Masuk Akun, Daftar Akun).
///
/// Fitur:
/// - `resizeToAvoidBottomInset: false` sehingga background blob pink dan dekorasi hati
///   tetap diam di tempatnya saat keyboard muncul.
/// - Background blob atas, blob bawah, dan dekorasi hati diletakkan di Stack paling bawah
///   di luar [SingleChildScrollView].
/// - Konten form berada di [SingleChildScrollView] dengan padding bawah
///   `MediaQuery.of(context).viewInsets.bottom + 84 + 16` sehingga field paling bawah tetap bisa
///   dijangkau saat keyboard terbuka di atas pinned button bar.
/// - Menambahkan `physics: const ClampingScrollPhysics()` dan `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag`.
class AuthScaffold extends StatelessWidget {
  final Widget child;
  final bool showBackButton;
  final VoidCallback? onBack;
  final bool showHeartDecoration;
  final EdgeInsetsGeometry padding;
  final Widget? pinnedBottomBar;

  const AuthScaffold({
    super.key,
    required this.child,
    this.showBackButton = true,
    this.onBack,
    this.showHeartDecoration = true,
    this.padding = const EdgeInsets.symmetric(horizontal: 28.0),
    this.pinnedBottomBar,
  });

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;
    final hScale = (screenHeight / 800.0).clamp(0.9, 1.15);
    final viewInsetsBottom = mediaQuery.viewInsets.bottom;
    final isKeyboardOpen = viewInsetsBottom > 0;

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 0. Base background putih
            const Positioned.fill(
              child: ColoredBox(color: Colors.white),
            ),

            // 1. Blob Atas: 17% tinggi layar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: buildSoftBlobWidget(
                width: screenWidth,
                height: screenHeight * 0.17,
                painter: const AuthTopBlobPainter(),
              ),
            ),

            // 2. Blob Bawah: 18% tinggi layar
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: buildSoftBlobWidget(
                width: screenWidth,
                height: screenHeight * 0.18,
                painter: const AuthBottomBlobPainter(),
              ),
            ),

            // 3. Dekorasi Hati dan Garis (top 90dp * hScale, kanan 0, lebar 160dp)
            if (showHeartDecoration)
              Positioned(
                top: 90 * hScale,
                right: 0,
                width: 160,
                child: IgnorePointer(
                  child: Image.asset(
                    'assets/images/dekor_hati_garis.png',
                    width: 160,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerRight,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/dekor_hati_garis.png.png',
                      width: 160,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerRight,
                      errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),

            // 4. Konten Form Scrollable dengan bottom padding viewInsets untuk keyboard
            Positioned.fill(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.only(
                  bottom: isKeyboardOpen ? (viewInsetsBottom + 84 + 16) : 24,
                ),
                child: Padding(
                  padding: padding,
                  child: child,
                ),
              ),
            ),

            // 5. Tombol Kembali: pusat (33 dp kiri, 92 dp * hScale atas), area sentuh 48 dp
            if (showBackButton)
              Positioned(
                left: 33 - 24,
                top: 92 * hScale - 24,
                width: 48,
                height: 48,
                child: AuthBackButton(onPressed: onBack),
              ),

            // 6. Tombol utama saat keyboard tampil menempel tepat di atas keyboard
            if (isKeyboardOpen && pinnedBottomBar != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: viewInsetsBottom,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        offset: const Offset(0, -3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    bottom: false,
                    child: pinnedBottomBar!,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
