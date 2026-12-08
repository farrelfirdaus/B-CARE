import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/skrining_model.dart';
import '../services/skrining_repository.dart';
import '../services/skrining_service.dart';
import '../services/auth_service.dart';
import 'petugas_pasien_detail_screen.dart';

/// Opsi pilihan chip filter status hasil skrining pasien
enum _FilterStatus { semua, stadiumAwal, stadiumLanjut }

/// Halaman Riwayat Skrining untuk Pasien
/// Menggunakan header berbentuk pill/rounded pink yang seragam dengan halaman Admin
class SkriningRiwayatScreen extends StatefulWidget {
  const SkriningRiwayatScreen({super.key});

  @override
  State<SkriningRiwayatScreen> createState() => _SkriningRiwayatScreenState();
}

class _SkriningRiwayatScreenState extends State<SkriningRiwayatScreen> {
  static const Color _pillHeaderPink = Color(0xFFD9536B);
  static const Color _raspberry = Color(0xFFBE4562);
  static const Color _roseBorder = Color(0xFFF3CBD4);
  static const Color _orangeAwal = Color(0xFFF29F05);
  static const Color _redLanjut = Color(0xFFD93A3A);

  final TextEditingController _searchController = TextEditingController();
  _FilterStatus _selectedFilter = _FilterStatus.semua;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Memfilter data riwayat skrining berdasarkan tanggal pemeriksaan dan chip filter status
  List<SkriningRiwayat> _applyFilter(List<SkriningRiwayat> rawList) {
    final query = _searchController.text.trim().toLowerCase();

    return rawList.where((item) {
      // 1. Filter teks pencarian khusus berdasarkan tanggal pemeriksaan
      final d = item.tanggal;
      final dd = d.day.toString().padLeft(2, '0');
      final mm = d.month.toString().padLeft(2, '0');
      final matchesQuery = query.isEmpty ||
          item.tanggalFormatted.toLowerCase().contains(query) ||
          '${d.day}-${d.month}-${d.year}'.contains(query) ||
          '$dd/$mm/${d.year}'.contains(query) ||
          '${d.day}/${d.month}/${d.year}'.contains(query);

      // 2. Filter chip status hasil
      final matchesStatus = switch (_selectedFilter) {
        _FilterStatus.semua => true,
        _FilterStatus.stadiumAwal => !item.berisiko,
        _FilterStatus.stadiumLanjut => item.berisiko,
      };

      return matchesQuery && matchesStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    // Fallback data lokal jika koneksi offline / Firestore belum termuat
    final localRiwayat = Provider.of<SkriningService>(context).daftarRiwayat;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header pill pink penuh seragam dengan halaman Riwayat Skrining Admin
            _buildPillAppBar(context),

            Expanded(
              child: StreamBuilder<List<SkriningRiwayat>>(
                stream: SkriningRepository().streamSemua(),
                builder: (context, snapshot) {
                  List<SkriningRiwayat> dataList;

                  if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                    dataList = snapshot.data!;
                  } else if (snapshot.connectionState ==
                          ConnectionState.waiting &&
                      localRiwayat.isEmpty) {
                    return const Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(_raspberry),
                        ),
                      ),
                    );
                  } else if (snapshot.hasError && localRiwayat.isEmpty) {
                    return Center(
                      child: Text(
                        'Gagal memuat riwayat skrining',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF757575),
                        ),
                      ),
                    );
                  } else {
                    dataList = localRiwayat;
                  }

                  final filteredList = _applyFilter(dataList);

                  return Column(
                    children: [
                      const SizedBox(height: 14),

                      // 1. Kolom Pencarian Tanggal
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: _buildSearchBar(),
                      ),

                      const SizedBox(height: 12),

                      // 2. Tiga Chip Filter (Semua, Stadium Awal, Stadium Lanjut)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: _buildFilterChips(),
                      ),

                      const SizedBox(height: 12),

                      // 3. ListView Daftar Riwayat Skrining
                      Expanded(
                        child: filteredList.isEmpty
                            ? _buildEmptyState()
                            : ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                padding:
                                    const EdgeInsets.fromLTRB(16, 4, 16, 24),
                                itemCount: filteredList.length,
                                separatorBuilder: (context, index) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final item = filteredList[index];
                                  return _buildRiwayatCard(item);
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Header berbentuk pill/rounded pink penuh (seragam dengan halaman Admin)
  Widget _buildPillAppBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _pillHeaderPink,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _pillHeaderPink.withAlpha(90),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Tombol back bulat putih di kiri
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
                  color: _pillHeaderPink,
                ),
              ),
            ),
          ),

          // Judul "Riwayat Skrining" (putih, bold) di tengah
          Expanded(
            child: Text(
              'Riwayat Skrining',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: -0.2,
              ),
            ),
          ),

          // Widget penyeimbang di kanan berukuran sama dengan tombol back
          const SizedBox(width: 32),
        ],
      ),
    );
  }

  /// Kolom pencarian rounded outline dengan icon search di kiri dan clear di kanan
  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _roseBorder,
          width: 1,
        ),
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.poppins(
          fontSize: 13,
          color: const Color(0xFF222222),
        ),
        decoration: InputDecoration(
          hintText: 'Cari tanggal skrining...',
          hintStyle: GoogleFonts.poppins(
            fontSize: 12.5,
            color: const Color(0xFF9E9E9E),
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: _raspberry,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Color(0xFF757575),
                    size: 18,
                  ),
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          border: InputBorder.none,
          isDense: true,
        ),
      ),
    );
  }

  /// Tiga chip filter sejajar: Semua, Stadium Awal, Stadium Lanjut
  Widget _buildFilterChips() {
    return Row(
      children: [
        Expanded(
          child: _buildFilterChipItem(
            label: 'Semua',
            status: _FilterStatus.semua,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildFilterChipItem(
            label: 'Stadium Awal',
            status: _FilterStatus.stadiumAwal,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildFilterChipItem(
            label: 'Stadium Lanjut',
            status: _FilterStatus.stadiumLanjut,
          ),
        ),
      ],
    );
  }

  /// Item chip filter individual
  Widget _buildFilterChipItem({
    required String label,
    required _FilterStatus status,
  }) {
    final bool isActive = _selectedFilter == status;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = status;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? _raspberry : const Color(0xFFFFF0F3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? _raspberry : _roseBorder,
            width: 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? Colors.white : _raspberry,
          ),
        ),
      ),
    );
  }

  /// Card item riwayat skrining pasien
  Widget _buildRiwayatCard(SkriningRiwayat item) {
    return InkWell(
      onTap: () => _bukaDetail(item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _roseBorder),
          boxShadow: [
            BoxShadow(
              color: _raspberry.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Atas: Icon pita pink raspberry di kiri, Nama & Hasil di kanan
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const _PinkRibbonIcon(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (item.nama.isNotEmpty &&
                                item.nama.toLowerCase() != 'carmenita lestari')
                            ? item.nama
                            : AuthService.activeUserName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF222222),
                        ),
                      ),
                      const SizedBox(height: 2),
                      RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          text: 'Hasil skrining : ',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF757575),
                            fontWeight: FontWeight.w500,
                          ),
                          children: [
                            TextSpan(
                              text: item.statusText,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: item.berisiko ? _redLanjut : _orangeAwal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Garis putus-putus pemisah (Dashed Divider)
            const _DashedDivider(
              color: Color(0xFFE2D6D8),
              dashWidth: 4.5,
            ),

            const SizedBox(height: 10),

            // Baris Bawah: Ikon jam + tanggal dd-MM-yyyy di kiri, tombol "Lihat Detail" di kanan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 15,
                      color: _raspberry,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      item.tanggalFormatted,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _raspberry,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: () => _bukaDetail(item),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _raspberry,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text(
                      'Lihat Detail',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Tampilan ketika daftar riwayat skrining kosong
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.history_rounded,
              size: 56,
              color: Color(0xFFDCA4AD),
            ),
            const SizedBox(height: 12),
            Text(
              'Belum ada riwayat skrining',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF757575),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Riwayat pemeriksaan kanker payudara Anda akan muncul di sini.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                color: const Color(0xFF9E9E9E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Membuka halaman detail skrining dengan data riwayat terkait
  void _bukaDetail(SkriningRiwayat item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PetugasPasienDetailScreen(
          riwayat: item,
          kembaliKeBeranda: false,
        ),
      ),
    );
  }
}

/// Widget garis pemisah putus-putus
class _DashedDivider extends StatelessWidget {
  final Color color;
  final double dashWidth;

  const _DashedDivider({
    this.color = const Color(0xFFE2D6D8),
    this.dashWidth = 4.5,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boxWidth = constraints.constrainWidth();
        const dashHeight = 1.0;
        final dashCount = (boxWidth / (2 * dashWidth)).floor();
        return Flex(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          direction: Axis.horizontal,
          children: List.generate(dashCount, (_) {
            return SizedBox(
              width: dashWidth,
              height: dashHeight,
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

/// Widget Icon Pita Pink Kanker Payudara berwarna Raspberry
class _PinkRibbonIcon extends StatelessWidget {
  const _PinkRibbonIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        color: Color(0xFFFFF0F3),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Image.asset(
          'assets/images/pita_pink.png',
          width: 24,
          height: 24,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => CustomPaint(
            size: const Size(18, 22),
            painter: _RibbonPainter(),
          ),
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
      ..color = const Color(0xFFBE4562)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    path.moveTo(w * 0.18, h * 0.95);
    path.cubicTo(w * 0.35, h * 0.60, w * 0.15, h * 0.12, w * 0.50, h * 0.08);
    path.cubicTo(w * 0.85, h * 0.12, w * 0.65, h * 0.60, w * 0.82, h * 0.95);

    canvas.drawPath(path, paint);

    final crossPaint = Paint()
      ..color = const Color(0xFFD93A3A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    final crossPath = Path();
    crossPath.moveTo(w * 0.28, h * 0.60);
    crossPath.lineTo(w * 0.72, h * 0.60);

    canvas.drawPath(crossPath, crossPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
