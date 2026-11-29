import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/laporan_excel_service.dart';
import '../services/laporan_pdf_service.dart';
import '../services/skrining_statistik_service.dart';
import '../widgets/artikel_common.dart';
import 'admin_constants.dart';

/// Layar Laporan & Statistik Skrining Kanker Payudara di modul Admin B-CARE
class AdminLaporanScreen extends StatefulWidget {
  final bool showBackButton;

  const AdminLaporanScreen({
    super.key,
    this.showBackButton = false,
  });

  @override
  State<AdminLaporanScreen> createState() => _AdminLaporanScreenState();
}

class _AdminLaporanScreenState extends State<AdminLaporanScreen> {
  PeriodeFilter _selectedPeriode = PeriodeFilter.enamBulan;
  DateTimeRange? _customDateRange;
  bool _isDownloadingPdf = false;
  bool _isDownloadingExcel = false;

  // Warna-warna khusus sesuai spesifikasi laporan
  static const Color _lineColor = Color(0xFFA63A5B);
  static const Color _areaPinkColor = Color(0xFFE58FAA);
  static const Color _stadiumAwalColor = Color(0xFFE58FAA);
  static const Color _stadiumLanjutColor = Color(0xFF7A2A45);

  @override
  void initState() {
    super.initState();
    SkriningStatistikService.instance.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    SkriningStatistikService.instance.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pickCustomDateRange() async {
    final now = DateTime.now();
    final initialRange = _customDateRange ??
        DateTimeRange(
          start: DateTime(now.year, now.month - 1, now.day),
          end: now,
        );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1),
      initialDateRange: initialRange,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _lineColor,
              onPrimary: Colors.white,
              onSurface: AdminColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _customDateRange = picked;
        _selectedPeriode = PeriodeFilter.custom;
      });
    }
  }

  String _formatPersen(double val) {
    if (val % 1 == 0) {
      return '${val.toInt()}%';
    }
    return '${val.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;
    final stats = SkriningStatistikService.instance.hitungStatistik(
      periode: _selectedPeriode,
      customRange: _customDateRange,
    );

    final canPop = widget.showBackButton || Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Latar dekorasi lingkaran gradien pink lembut
          const ArtikelTopBlobDecoration(),

          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: AdminColors.primary,
              backgroundColor: Colors.white,
              displacement: 30,
              onRefresh: () async {
                await SkriningStatistikService.instance.refresh();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(
                  18,
                  topPadding > 0 ? 12 : 16,
                  18,
                  36,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. HEADER (Judul & Subjudul)
                    _buildHeader(canPop),

                    const SizedBox(height: 16),

                    // 2. FILTER PERIODE
                    _buildPeriodeFilterBar(),

                    const SizedBox(height: 18),

                    // 3. KARTU TOTAL SKRINING (SATU KARTU)
                    _buildTotalSkriningCard(stats),

                    const SizedBox(height: 18),

                    // 4. GRAFIK GARIS TREN SKRINING
                    _buildTrenSkriningCard(stats),

                    const SizedBox(height: 18),

                    // 5. GRAFIK DONAT HASIL SKRINING
                    _buildHasilSkriningCard(stats),

                    const SizedBox(height: 18),

                    // 6. TABEL DATA SKRINING PASIEN
                    _buildTabelDataSkrining(),

                    const SizedBox(height: 24),

                    // 7. TOMBOL UNDUH PDF & EXCEL
                    _buildActionButtons(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 1. Header Halaman: Judul "Laporan & Statistik", subjudul "Hasil skrining kanker payudara"
  Widget _buildHeader(bool canPop) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (canPop)
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 2),
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AdminColors.tint,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AdminColors.border),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 16,
                  color: AdminColors.primaryDark,
                ),
              ),
            ),
          ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Laporan & Statistik',
                style: GoogleFonts.poppins(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.textDark,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hasil skrining kanker payudara',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AdminColors.textMuted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 2. Filter Periode: Bulan ini, 3 bulan, 6 bulan, Pilih tanggal
  Widget _buildPeriodeFilterBar() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _buildFilterChip(
            label: 'Bulan ini',
            isSelected: _selectedPeriode == PeriodeFilter.bulanIni,
            onTap: () {
              setState(() {
                _selectedPeriode = PeriodeFilter.bulanIni;
              });
            },
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: '3 bulan',
            isSelected: _selectedPeriode == PeriodeFilter.tigaBulan,
            onTap: () {
              setState(() {
                _selectedPeriode = PeriodeFilter.tigaBulan;
              });
            },
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: '6 bulan',
            isSelected: _selectedPeriode == PeriodeFilter.enamBulan,
            onTap: () {
              setState(() {
                _selectedPeriode = PeriodeFilter.enamBulan;
              });
            },
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: _selectedPeriode == PeriodeFilter.custom &&
                    _customDateRange != null
                ? '${_customDateRange!.start.day}/${_customDateRange!.start.month} - ${_customDateRange!.end.day}/${_customDateRange!.end.month}'
                : 'Pilih tanggal',
            icon: Icons.date_range_rounded,
            isSelected: _selectedPeriode == PeriodeFilter.custom,
            onTap: _pickCustomDateRange,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AdminRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AdminColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(AdminRadius.pill),
          border: Border.all(
            color: isSelected ? AdminColors.primary : AdminColors.border,
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AdminColors.primary.withValues(alpha: 0.22),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: isSelected ? Colors.white : AdminColors.textBody,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? Colors.white : AdminColors.textBody,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3. Kartu Total Skrining (SATU kartu, tanpa kartu terpisah untuk stadium)
  Widget _buildTotalSkriningCard(SkriningStatistikResult stats) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(color: AdminColors.border, width: 1.2),
        boxShadow: AdminShadows.subtle,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Total Skrining',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AdminColors.textTitle,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${stats.totalSkrining}',
                  style: GoogleFonts.poppins(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: _lineColor,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Skrining pada ${stats.periodeLabel}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    color: AdminColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AdminColors.tint,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AdminColors.border, width: 1),
            ),
            child: const Icon(
              Icons.analytics_rounded,
              color: AdminColors.primary,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  /// 4. Grafik Garis Tren Skrining (jumlah skrining per bulan)
  /// Gaya sama persis dengan beranda admin:
  /// - Garis #A63A5B
  /// - Area pink rgba(229,143,170,0.35)
  /// - Titik data putih berborder #A63A5B
  Widget _buildTrenSkriningCard(SkriningStatistikResult stats) {
    final values = stats.trenBulanan.map((b) => b.count.toDouble()).toList();
    final xLabels = stats.trenBulanan.map((b) => b.label).toList();
    final isEmpty = stats.isEmpty || values.every((v) => v == 0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(color: AdminColors.border, width: 1.2),
        boxShadow: AdminShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tren Skrining',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AdminColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${stats.totalSkrining} skrining dalam ${stats.periodeLabel}',
                      style: GoogleFonts.poppins(
                        fontSize: 10.5,
                        color: AdminColors.statusGreen,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isEmpty)
            Container(
              width: double.infinity,
              height: 110,
              alignment: Alignment.center,
              child: Text(
                'Belum ada data',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AdminColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 100,
              width: double.infinity,
              child: CustomPaint(
                painter: _LaporanTrendChartPainter(
                  values: values,
                  lineColor: _lineColor,
                  fillGradientStart: _areaPinkColor.withValues(alpha: 0.35),
                  fillGradientEnd: _lineColor.withValues(alpha: 0.02),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: xLabels.map((lbl) {
                return Expanded(
                  child: Center(
                    child: Text(
                      lbl,
                      style: GoogleFonts.poppins(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        color: AdminColors.textMuted,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  /// 5. Grafik Donat Hasil Skrining: Stadium Awal #E58FAA dan Stadium Lanjut #7A2A45
  /// Legenda menampilkan jumlah dan persen (misalnya: "Stadium Awal: 3 kasus (60%)").
  /// Angka stadium hanya muncul di donat (dan legenda).
  Widget _buildHasilSkriningCard(SkriningStatistikResult stats) {
    final isEmpty = stats.isEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AdminRadius.card),
        border: Border.all(color: AdminColors.border, width: 1.2),
        boxShadow: AdminShadows.subtle,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hasil Skrining',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AdminColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          if (isEmpty)
            Container(
              width: double.infinity,
              height: 130,
              alignment: Alignment.center,
              child: Text(
                'Belum ada data',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AdminColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            Row(
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(120, 120),
                        painter: _DonutChartPainter(
                          awalCount: stats.stadiumAwalCount,
                          lanjutCount: stats.stadiumLanjutCount,
                          awalColor: _stadiumAwalColor,
                          lanjutColor: _stadiumLanjutColor,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${stats.totalSkrining}',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AdminColors.textDark,
                              height: 1.1,
                            ),
                          ),
                          Text(
                            'Kasus',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              color: AdminColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildDonutLegendItem(
                        color: _stadiumAwalColor,
                        label: 'Stadium Awal',
                        count: stats.stadiumAwalCount,
                        percentage: _formatPersen(stats.persenStadiumAwal),
                      ),
                      const SizedBox(height: 12),
                      _buildDonutLegendItem(
                        color: _stadiumLanjutColor,
                        label: 'Stadium Lanjut',
                        count: stats.stadiumLanjutCount,
                        percentage: _formatPersen(stats.persenStadiumLanjut),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildDonutLegendItem({
    required Color color,
    required String label,
    required int count,
    required String percentage,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 12,
          height: 12,
          margin: const EdgeInsets.only(top: 3),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$label: $count kasus ($percentage)',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AdminColors.textDark,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Aksi pembuatan dan pembagian PDF Laporan Skrining
  Future<void> _handleUnduhPdf(BuildContext context) async {
    if (_isDownloadingPdf) return;

    final service = SkriningStatistikService.instance;

    // Pastikan data Firestore paling mutakhir telah tersinkron
    setState(() {
      _isDownloadingPdf = true;
    });

    try {
      await service.refresh();

      final semuaKasus = service.getKasusUntukPeriode(
        periode: _selectedPeriode,
        customRange: _customDateRange,
      );

      if (semuaKasus.isEmpty) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Belum ada data pada periode ini',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              backgroundColor: const Color(0xFF7A2A45),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        return;
      }

      final stats = service.hitungStatistik(
        periode: _selectedPeriode,
        customRange: _customDateRange,
      );

      String periodeKey;
      switch (_selectedPeriode) {
        case PeriodeFilter.bulanIni:
          periodeKey =
              'Bulan_Ini_${DateTime.now().year}_${DateTime.now().month}';
          break;
        case PeriodeFilter.tigaBulan:
          periodeKey = '3_Bulan_Terakhir';
          break;
        case PeriodeFilter.enamBulan:
          periodeKey = '6_Bulan_Terakhir';
          break;
        case PeriodeFilter.custom:
          if (_customDateRange != null) {
            final s = _customDateRange!.start;
            final e = _customDateRange!.end;
            periodeKey =
                '${s.day}_${s.month}_${s.year}_sd_${e.day}_${e.month}_${e.year}';
          } else {
            periodeKey = 'Kustom';
          }
          break;
      }

      await LaporanPdfService.unduhDanBagikanPdf(
        semuaKasus: semuaKasus,
        periodeLabel: stats.periodeLabel,
        periodeKey: periodeKey,
      );
    } catch (e) {
      debugPrint('[AdminLaporanScreen] Gagal mengunduh PDF: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              e.toString().contains('Belum ada data')
                  ? 'Belum ada data pada periode ini'
                  : 'Gagal membuat file PDF. Silakan coba lagi.',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            backgroundColor: const Color(0xFF7A2A45),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isDownloadingPdf = false;
        });
      }
    }
  }

  /// Aksi pembuatan dan pembagian Excel (.xlsx) Laporan Skrining
  Future<void> _handleUnduhExcel(BuildContext context) async {
    if (_isDownloadingExcel) return;

    final service = SkriningStatistikService.instance;

    setState(() {
      _isDownloadingExcel = true;
    });

    try {
      await service.refresh();

      final semuaKasus = service.getKasusUntukPeriode(
        periode: _selectedPeriode,
        customRange: _customDateRange,
      );

      if (semuaKasus.isEmpty) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                'Belum ada data pada periode ini',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
              backgroundColor: const Color(0xFF7A2A45),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        return;
      }

      final stats = service.hitungStatistik(
        periode: _selectedPeriode,
        customRange: _customDateRange,
      );

      String periodeKey;
      switch (_selectedPeriode) {
        case PeriodeFilter.bulanIni:
          periodeKey =
              'Bulan_Ini_${DateTime.now().year}_${DateTime.now().month}';
          break;
        case PeriodeFilter.tigaBulan:
          periodeKey = '3_Bulan_Terakhir';
          break;
        case PeriodeFilter.enamBulan:
          periodeKey = '6_Bulan_Terakhir';
          break;
        case PeriodeFilter.custom:
          if (_customDateRange != null) {
            final s = _customDateRange!.start;
            final e = _customDateRange!.end;
            periodeKey =
                '${s.day}_${s.month}_${s.year}_sd_${e.day}_${e.month}_${e.year}';
          } else {
            periodeKey = 'Kustom';
          }
          break;
      }

      await LaporanExcelService.unduhDanBagikanExcel(
        semuaKasus: semuaKasus,
        periodeLabel: stats.periodeLabel,
        periodeKey: periodeKey,
      );
    } catch (e) {
      debugPrint('[AdminLaporanScreen] Gagal mengunduh Excel: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              e.toString().contains('Belum ada data')
                  ? 'Belum ada data pada periode ini'
                  : 'Gagal membuat file Excel. Silakan coba lagi.',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
            backgroundColor: const Color(0xFF7A2A45),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isDownloadingExcel = false;
        });
      }
    }
  }

  /// 7. Tombol Unduh PDF dan Excel
  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: (_isDownloadingPdf || _isDownloadingExcel)
                ? null
                : () => _handleUnduhPdf(context),
            icon: _isDownloadingPdf
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AdminColors.primaryDark,
                    ),
                  )
                : const Icon(
                    Icons.picture_as_pdf_rounded,
                    size: 18,
                    color: AdminColors.primaryDark,
                  ),
            label: Text(
              _isDownloadingPdf ? 'Memproses...' : 'Unduh PDF',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AdminColors.primaryDark,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              side: const BorderSide(color: AdminColors.primaryDark, width: 1.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminRadius.pill),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: (_isDownloadingPdf || _isDownloadingExcel)
                ? null
                : () => _handleUnduhExcel(context),
            icon: _isDownloadingExcel
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.table_chart_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
            label: Text(
              _isDownloadingExcel ? 'Memproses...' : 'Excel',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor: AdminColors.primaryDark,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminRadius.pill),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Format tanggal dd/MM/yy (misal: 24/11/26)
  String _formatTanggalSkrining(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final y = (dt.year % 100).toString().padLeft(2, '0');
    return '$d/$m/$y';
  }

  /// 6. Tabel Data Skrining Pasien
  Widget _buildTabelDataSkrining() {
    final service = SkriningStatistikService.instance;
    final semuaKasus = service.getKasusUntukPeriode(
      periode: _selectedPeriode,
      customRange: _customDateRange,
    );

    final total = semuaKasus.length;
    final tampilCount = math.min(5, total);
    final displayedKasus = semuaKasus.take(5).toList();

    const Color headerBgColor = Color(0xFFFCE4EA);
    const Color maroonColor = Color(0xFF7A2A45);
    const Color borderColor = Color(0xFFF3C6D2);
    const double rowHeight = 44.0;
    const double headerHeight = 38.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Keterangan kecil di atas tabel
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Menampilkan $tampilCount dari $total data',
                style: GoogleFonts.poppins(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AdminColors.textMuted,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Geser',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AdminColors.textMuted,
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 13,
                    color: AdminColors.textMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // Kontainer kartu tabel
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.0),
          ),
          clipBehavior: Clip.antiAlias,
          child: service.isLoading
              ? Container(
                  height: 120,
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AdminColors.primary,
                  ),
                )
              : total == 0
                  ? Container(
                      height: 100,
                      alignment: Alignment.center,
                      child: Text(
                        'Belum ada data',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AdminColors.textMuted,
                        ),
                      ),
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // KOLOM NAMA (FIXED / PINNED DI KIRI)
                        SizedBox(
                          width: 125,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header Nama
                              Container(
                                height: headerHeight,
                                alignment: Alignment.centerLeft,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                decoration: const BoxDecoration(
                                  color: headerBgColor,
                                  border: Border(
                                    bottom: BorderSide(
                                      color: borderColor,
                                      width: 1.0,
                                    ),
                                    right: BorderSide(
                                      color: borderColor,
                                      width: 1.0,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  'Nama',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: maroonColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              // Baris Data Nama
                              ...displayedKasus.asMap().entries.map((entry) {
                                final index = entry.key;
                                final item = entry.value;
                                final isLast =
                                    index == displayedKasus.length - 1;

                                return Container(
                                  height: rowHeight,
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border(
                                      bottom: isLast
                                          ? BorderSide.none
                                          : const BorderSide(
                                              color: borderColor,
                                              width: 0.8,
                                            ),
                                      right: const BorderSide(
                                        color: borderColor,
                                        width: 1.0,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    item.namaDisplay,
                                    style: GoogleFonts.poppins(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: AdminColors.textDark,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),

                        // KOLOM-KOLOM LAINNYA (DAPAT DIGESER HORIZONTAL)
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: SizedBox(
                              width: 535,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Header Kolom Geser
                                  Container(
                                    height: headerHeight,
                                    decoration: const BoxDecoration(
                                      color: headerBgColor,
                                      border: Border(
                                        bottom: BorderSide(
                                          color: borderColor,
                                          width: 1.0,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        _buildTableHeaderCell('Usia', 55),
                                        _buildTableHeaderCell(
                                            'Jenis Kelamin', 95),
                                        _buildTableHeaderCell('Alamat', 135),
                                        _buildTableHeaderCell('No HP', 105),
                                        _buildTableHeaderCell(
                                            'Tgl Skrining', 80),
                                        _buildTableHeaderCell('Hasil', 65),
                                      ],
                                    ),
                                  ),
                                  // Baris-baris Data
                                  ...displayedKasus.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final item = entry.value;
                                    final isLast =
                                        index == displayedKasus.length - 1;

                                    return Container(
                                      height: rowHeight,
                                      decoration: BoxDecoration(
                                        border: isLast
                                            ? null
                                            : const Border(
                                                bottom: BorderSide(
                                                  color: borderColor,
                                                  width: 0.8,
                                                ),
                                              ),
                                      ),
                                      child: Row(
                                        children: [
                                          _buildTableCell(
                                              item.usiaDisplay, 55),
                                          _buildTableCell(
                                              item.jenisKelaminDisplay, 95),
                                          _buildTableCell(
                                            item.alamatDisplay,
                                            135,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          _buildTableCell(
                                              item.noHpDisplay, 105),
                                          _buildTableCell(
                                            _formatTanggalSkrining(
                                                item.tanggalSkrining),
                                            80,
                                          ),
                                          _buildHasilBadgeCell(
                                              item.berisiko, 65),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
        ),
      ],
    );
  }

  Widget _buildTableHeaderCell(String text, double width) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF7A2A45),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildTableCell(
    String text,
    double width, {
    int maxLines = 1,
    TextOverflow overflow = TextOverflow.ellipsis,
  }) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: FontWeight.w400,
            color: AdminColors.textDark,
          ),
          maxLines: maxLines,
          overflow: overflow,
        ),
      ),
    );
  }

  Widget _buildHasilBadgeCell(bool berisiko, double width) {
    final isLanjut = berisiko;
    final bg = isLanjut ? const Color(0xFF7A2A45) : const Color(0xFFFCE4EA);
    final fg = isLanjut ? Colors.white : const Color(0xFF7A2A45);
    final label = isLanjut ? 'Lanjut' : 'Awal';

    return SizedBox(
      width: width,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 6),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AdminRadius.pill),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

/// CustomPainter untuk grafik garis tren laporan
/// Menggunakan garis #A63A5B, area gradien pink, dan titik putih berborder #A63A5B
class _LaporanTrendChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color fillGradientStart;
  final Color fillGradientEnd;

  _LaporanTrendChartPainter({
    required this.values,
    required this.lineColor,
    required this.fillGradientStart,
    required this.fillGradientEnd,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final double maxVal = values.reduce(
      (curr, next) => curr > next ? curr : next,
    );
    final double minVal = 0.0;
    final double range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final double dx = values.length > 1
        ? size.width / (values.length - 1)
        : size.width / 2;
    final List<Offset> points = [];

    for (int i = 0; i < values.length; i++) {
      final double normalized = (values[i] - minVal) / range;
      final double y = size.height - (normalized * (size.height - 24)) - 12;
      final double x = values.length > 1 ? i * dx : size.width / 2;
      points.add(Offset(x, y));
    }

    // Garis grid horizontal halus
    final Paint gridPaint = Paint()
      ..color = const Color(0xFFF0F0F0)
      ..strokeWidth = 1.0;

    for (int i = 1; i <= 3; i++) {
      final double gridY = size.height * (i / 4);
      canvas.drawLine(Offset(0, gridY), Offset(size.width, gridY), gridPaint);
    }

    if (points.length > 1) {
      // Path kurva garis halus
      final Path path = Path();
      path.moveTo(points[0].dx, points[0].dy);

      for (int i = 0; i < points.length - 1; i++) {
        final Offset p0 = points[i];
        final Offset p1 = points[i + 1];
        final double cx = (p0.dx + p1.dx) / 2;
        path.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
      }

      // Path untuk area gradien di bawah kurva
      final Path fillPath = Path.from(path);
      fillPath.lineTo(points.last.dx, size.height);
      fillPath.lineTo(points.first.dx, size.height);
      fillPath.close();

      final Paint fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [fillGradientStart, fillGradientEnd],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      canvas.drawPath(fillPath, fillPaint);

      // Garis kurva utama
      final Paint linePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(path, linePaint);
    }

    // Titik data (Dots) putih berborder lineColor
    final Paint dotInnerPaint = Paint()..color = Colors.white;
    final Paint dotOuterPaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 4.5, dotInnerPaint);
      canvas.drawCircle(points[i], 4.5, dotOuterPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LaporanTrendChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.lineColor != lineColor;
  }
}

/// CustomPainter untuk grafik donat hasil skrining (Stadium Awal vs Stadium Lanjut)
class _DonutChartPainter extends CustomPainter {
  final int awalCount;
  final int lanjutCount;
  final Color awalColor;
  final Color lanjutColor;

  _DonutChartPainter({
    required this.awalCount,
    required this.lanjutCount,
    required this.awalColor,
    required this.lanjutColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final total = awalCount + lanjutCount;
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final strokeWidth = 20.0;
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final double sweepAwal = (awalCount / total) * 2 * math.pi;
    final double sweepLanjut = (lanjutCount / total) * 2 * math.pi;

    // Jarak celah kecil antar busur donat (2 derajat dalam radian jika kedua busur ada)
    final double gapAngle = (awalCount > 0 && lanjutCount > 0) ? (3 * math.pi / 180) : 0.0;

    final paintAwal = Paint()
      ..color = awalColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final paintLanjut = Paint()
      ..color = lanjutColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    double startAngle = -math.pi / 2;

    if (awalCount > 0) {
      final sweep = sweepAwal - gapAngle;
      canvas.drawArc(rect, startAngle + gapAngle / 2, sweep > 0 ? sweep : sweepAwal, false, paintAwal);
      startAngle += sweepAwal;
    }

    if (lanjutCount > 0) {
      final sweep = sweepLanjut - gapAngle;
      canvas.drawArc(rect, startAngle + gapAngle / 2, sweep > 0 ? sweep : sweepLanjut, false, paintLanjut);
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.awalCount != awalCount ||
        oldDelegate.lanjutCount != lanjutCount ||
        oldDelegate.awalColor != awalColor ||
        oldDelegate.lanjutColor != lanjutColor;
  }
}
