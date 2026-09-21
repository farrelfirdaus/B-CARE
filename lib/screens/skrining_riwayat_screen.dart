import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/skrining_model.dart';
import '../services/skrining_service.dart';
import '../theme/app_colors.dart';
import 'skrining_hasil_screen.dart';

/// Halaman Riwayat Skrining Kesehatan & Kanker Payudara
class SkriningRiwayatScreen extends StatelessWidget {
  const SkriningRiwayatScreen({super.key});

  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _buttonPinkTua = Color(0xFFBD4560);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Background motif daun transparan
          Positioned.fill(
            child: Opacity(
              opacity: 0.35,
              child: Image.asset(
                'assets/images/bg_leaf_pattern.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/images/bg_leaf_pattern.jpeg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),

          // 2. Konten ListView Daftar Riwayat (Diambil lewat Provider)
          SafeArea(
            child: Consumer<SkriningService>(
              builder: (context, service, child) {
                final list = service.daftarRiwayat;

                if (list.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history_rounded,
                            size: 64,
                            color: Color(0xFFDCA4AD),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Belum ada riwayat skrining',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF757575),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 20),
                  itemCount: list.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    return _buildRiwayatCard(context, item);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFE5A4A6),
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      flexibleSpace: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: 0.22,
            child: Image.asset(
              'assets/images/bg_leaf_pattern.png',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Image.asset(
                'assets/images/bg_leaf_pattern.jpeg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
      leading: Center(
        child: Padding(
          padding: const EdgeInsets.only(left: 14.0),
          child: InkWell(
            onTap: () => Navigator.maybePop(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: Color(0xFFBD4560),
                size: 26,
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Riwayat Skrining',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.2,
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
    );
  }

  /// Card Item Riwayat Skrining (Putih/Krem Rounded)
  Widget _buildRiwayatCard(BuildContext context, SkriningRiwayat item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFF3CBD4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row Atas: Icon Pita Pink + Judul & Hasil
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon pita pink kanker payudara
              const _PinkRibbonIcon(),
              const SizedBox(width: 14),

              // Judul & Teks Hasil Skrining
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Skrining Kanker Payudara',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF222222),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hasil skrining : ${item.statusText}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: item.berisiko
                            ? const Color(0xFFC62828)
                            : const Color(0xFF757575),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Garis putus-putus (Dashed Divider)
          const _DashedDivider(
            color: Color(0xFFE2D6D8),
            dashWidth: 4.5,
          ),

          const SizedBox(height: 12),

          // Row Bawah: Icon Jam + Tanggal di Kiri, Tombol "Lihat Detail" di Kanan
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon jam kecil + tanggal (dd-MM-yyyy)
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 15,
                    color: Color(0xFF888888),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    item.tanggalFormatted,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF757575),
                    ),
                  ),
                ],
              ),

              // Tombol Kecil "Lihat Detail" (Pill Rounded Pink Tua, Teks Putih)
              SizedBox(
                height: 32,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SkriningHasilScreen(
                          berisiko: item.berisiko,
                          tanggal: item.tanggal,
                          nama: item.nama,
                          isReadOnly: true,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _buttonPinkTua,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Lihat Detail',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Widget Garis Putus-putus (Dashed Divider)
class _DashedDivider extends StatelessWidget {
  final Color color;
  final double dashWidth;

  const _DashedDivider({
    this.color = const Color(0xFFDCDCE0),
    this.dashWidth = 5,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color),
              ),
            );
          }),
        );
      },
    );
  }
}

/// Widget Lingkaran dengan Lukisan Pita Pink Kanker Payudara
class _PinkRibbonIcon extends StatelessWidget {
  const _PinkRibbonIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.lightPinkCard.withValues(alpha: 0.65),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(20, 24),
          painter: _RibbonPainter(),
        ),
      ),
    );
  }
}

/// CustomPainter untuk pita pink kesadaran kanker payudara
class _RibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = const Color(0xFFBD4560)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Kaki kiri menyilang ke atas melengkung ke kanan dan turun ke kaki kanan
    final path = Path();
    // Kaki kiri bawah menyilang ke kanan atas loop
    path.moveTo(w * 0.18, h * 0.95);
    path.cubicTo(w * 0.35, h * 0.60, w * 0.15, h * 0.12, w * 0.50, h * 0.08);
    // Lengkungan atas loop ke kanan dan turun ke kaki kanan bawah
    path.cubicTo(w * 0.85, h * 0.12, w * 0.65, h * 0.60, w * 0.82, h * 0.95);

    canvas.drawPath(path, paint);

    // Titik silang ribbon
    final crossPaint = Paint()
      ..color = const Color(0xFFD9536B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    final crossPath = Path();
    crossPath.moveTo(w * 0.28, h * 0.60);
    crossPath.lineTo(w * 0.72, h * 0.60);

    canvas.drawPath(crossPath, crossPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
