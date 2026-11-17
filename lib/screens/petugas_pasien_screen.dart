import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/skrining_repository.dart';
import '../utils/skrining_helper.dart';
import 'petugas_pasien_detail_screen.dart';

/// Opsi pilihan filter status skrining
enum _FilterStatus { semua, stadiumAwal, stadiumLanjut }

/// Halaman Daftar Riwayat Skrining Pasien di sisi Petugas (Admin)
class PetugasPasienScreen extends StatefulWidget {
  final SkriningRepository? repository;

  const PetugasPasienScreen({
    super.key,
    this.repository,
  });

  @override
  State<PetugasPasienScreen> createState() => _PetugasPasienScreenState();
}

class _PetugasPasienScreenState extends State<PetugasPasienScreen> {
  // Palet warna konsisten B-Care
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _darkerPink = Color(0xFFC73E58);
  static const Color _cardBorderColor = Color(0xFFEBE6E7);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  final TextEditingController _searchController = TextEditingController();
  _FilterStatus _selectedFilter = _FilterStatus.semua;
  late final SkriningRepository _repository;
  late Stream<List<SkriningPasien>> _stream;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? SkriningRepository();
    _stream = _repository.streamSemuaPasien();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  /// Filter gabungan antara pencarian nama/tanggal pasien & chip filter status
  List<SkriningPasien> _filterData(List<SkriningPasien> list) {
    final query = _searchController.text.trim().toLowerCase();

    return list.where((item) {
      final r = item.riwayat;
      final nama = r.nama.toLowerCase();
      final tanggalFormatted = r.tanggalFormatted.toLowerCase();
      final tanggalAlt =
          '${r.tanggal.day}-${r.tanggal.month}-${r.tanggal.year}'.toLowerCase();

      // Filter teks nama atau tanggal (case-insensitive)
      final matchesQuery = query.isEmpty ||
          nama.contains(query) ||
          tanggalFormatted.contains(query) ||
          tanggalAlt.contains(query);

      // Filter chip status (Semua, Stadium Awal, Stadium Lanjut)
      final matchesStatus = switch (_selectedFilter) {
        _FilterStatus.semua => true,
        _FilterStatus.stadiumAwal => !r.berisiko,
        _FilterStatus.stadiumLanjut => r.berisiko,
      };

      return matchesQuery && matchesStatus;
    }).toList();
  }

  void _openDetail(SkriningPasien item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PetugasPasienDetailScreen(
          riwayat: item.riwayat,
          kembaliKeBeranda: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. AppBar berbentuk pill/rounded pink penuh dengan tombol back bulat putih
            _buildPillAppBar(context),

            const SizedBox(height: 12),

            // 2. Search Bar rounded outline
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildSearchBar(),
            ),

            const SizedBox(height: 12),

            // 3. Tiga chip filter sejajar: Semua, Stadium Awal, Stadium Lanjut
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildFilterChips(),
            ),

            const SizedBox(height: 12),

            // 4. ListView hasil filter atau teks status jika kosong / error
            Expanded(
              child: StreamBuilder<List<SkriningPasien>>(
                stream: _stream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    final errorMsg = snapshot.error?.toString() ??
                        'Tidak dapat memuat data skrining. Pastikan akun Anda memiliki izin petugas.';
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 40,
                              color: Color(0xFFD93A3A),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              errorMsg,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF444444),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: _primaryPink,
                      ),
                    );
                  }

                  final allData = snapshot.data ?? [];
                  if (allData.isEmpty) {
                    return _buildEmptyState(
                      message: 'Belum ada riwayat skrining',
                      icon: Icons.assignment_outlined,
                    );
                  }

                  final filtered = _filterData(allData);
                  if (filtered.isEmpty) {
                    return _buildEmptyState(
                      message: 'Pasien tidak ditemukan',
                      icon: Icons.search_off_rounded,
                    );
                  }

                  return ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return _buildPasienCard(item);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 1. AppBar berbentuk pill/rounded pink penuh (bukan melengkung bawah)
  /// dengan tombol back bulat putih di kiri dan judul "Riwayat Skrining" (putih, bold) di tengah,
  /// dengan sedikit shadow dan margin dari tepi layar.
  Widget _buildPillAppBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _primaryPink,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withAlpha(90),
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
                  color: _primaryPink,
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

  /// 2. Search bar rounded outline dengan icon kaca pembesar di kiri dan hint "Cari nama pasien..."
  Widget _buildSearchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.poppins(
          fontSize: 13.5,
          color: _textDark,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: 'Cari nama pasien...',
          hintStyle: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFFAAAAAA),
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFFBD4560),
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: _textGrey,
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(
              color: Color(0xFFE5D5D8),
              width: 1.2,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(
              color: _primaryPink,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  /// 3. Tiga chip filter sejajar (pill pink): "Semua", "Stadium Awal", "Stadium Lanjut"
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

  /// Item individual chip filter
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
          color: isActive ? _primaryPink : const Color(0xFFFFF0F3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isActive ? _primaryPink : const Color(0xFFF3CBD4),
            width: 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: _primaryPink.withAlpha(70),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
            color: isActive ? Colors.white : _darkerPink,
          ),
        ),
      ),
    );
  }

  /// 4. Card item pasien hasil filter
  Widget _buildPasienCard(SkriningPasien item) {
    return Material(
      color: const Color(0xFFFAF9FB), // Abu-abu sangat muda
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _openDetail(item),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _cardBorderColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row Atas: Icon Pita Pink di kiri, Nama & Hasil skrining di kanan
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Icon pita pink kanker payudara ukuran sekitar 40
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: Image.asset(
                      'assets/images/pita_pink.png',
                      width: 40,
                      height: 40,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const _FallbackRibbonIcon(),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Di kanan icon: nama pasien (bold, besar) & baris kecil hasil skrining
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.riwayat.nama.isNotEmpty
                              ? item.riwayat.nama
                              : 'Pengguna',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                            color: _textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        RichText(
                          text: TextSpan(
                            text: 'Hasil skrining : ',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: _textGrey,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(
                                text: item.riwayat.statusText,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: item.riwayat.berisiko
                                      ? SkriningHasilInfo.redColor
                                      : SkriningHasilInfo.orangeColor,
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

              // Garis putus-putus tipis (dashed divider)
              const _DashedDivider(
                color: Color(0xFFE2D6D8),
                dashWidth: 4.5,
              ),

              const SizedBox(height: 10),

              // Row bawah: icon jam kecil + tanggal format dd-MM-yyyy di kiri,
              // dan tombol kecil "Lihat Detail" di kanan
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Icon jam kecil + tanggal format dd-MM-yyyy
                  Flexible(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 15,
                          color: _darkerPink,
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            item.riwayat.tanggalFormatted,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _darkerPink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Tombol kecil "Lihat Detail" (pill rounded, pink tua, teks putih)
                  SizedBox(
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () => _openDetail(item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _darkerPink,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 0,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'Lihat Detail',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tampilan jika hasil filter/pencarian kosong atau belum ada data
  Widget _buildEmptyState({
    required String message,
    required IconData icon,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF0F3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: _darkerPink,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget Garis Putus-putus tipis (Dashed Divider)
class _DashedDivider extends StatelessWidget {
  final Color color;
  final double dashWidth;

  const _DashedDivider({
    this.color = const Color(0xFFDCDCE0),
    this.dashWidth = 4.5,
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

/// Fallback jika gambar pita pink belum termuat
class _FallbackRibbonIcon extends StatelessWidget {
  const _FallbackRibbonIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F3),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFF3CBD4)),
      ),
      child: const Center(
        child: Icon(
          Icons.favorite_rounded,
          color: Color(0xFFD9536B),
          size: 22,
        ),
      ),
    );
  }
}
