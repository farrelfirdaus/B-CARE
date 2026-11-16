import 'package:flutter/material.dart';
import 'skrining_button_constants.dart';

/// Widget tombol kembali bundar bersama untuk alur skrining (Halaman Pembuka & Halaman Persetujuan).
/// - Ukuran: diameter 38 dp (sama persis dengan tombol kembali di halaman pertanyaan).
/// - Ikon: chevron kiri `Icons.chevron_left_rounded` ukuran 26 dp, warna putih.
/// - Warna: lingkaran raspberry (#B8455F).
/// - Bayangan halus dan area sentuh InkWell melingkar.
class SkriningRoundBackButton extends StatelessWidget {
  final VoidCallback? onTap;

  const SkriningRoundBackButton({
    super.key,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () => Navigator.maybePop(context),
      borderRadius: BorderRadius.circular(
        SkriningButtonConstants.backButtonDiameter / 2,
      ),
      child: Container(
        width: SkriningButtonConstants.backButtonDiameter,
        height: SkriningButtonConstants.backButtonDiameter,
        decoration: BoxDecoration(
          color: SkriningButtonConstants.backButtonRaspberry,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            Icons.chevron_left_rounded,
            size: SkriningButtonConstants.backButtonIconSize,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
