import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../utils/imt_helper.dart';
import '../widgets/artikel_common.dart';
import 'skrining_pertanyaan_screen.dart';

/// Palet warna standar kategori IMT sesuai panduan desain B-CARE
class ImtCategoryColors {
  static const Color kurus = Color(0xFFF5A623);
  static const Color normal = Color(0xFF2E7D32);
  static const Color berlebih = Color(0xFFEF6C00);
  static const Color obesitas = Color(0xFFB5405E);
  static const Color morbid = Color(0xFF7A2638);

  static Color get(ImtCategory category) {
    switch (category) {
      case ImtCategory.kurus:
        return kurus;
      case ImtCategory.normal:
        return normal;
      case ImtCategory.berlebih:
        return berlebih;
      case ImtCategory.obesitas:
        return obesitas;
      case ImtCategory.obesitasMorbid:
        return morbid;
    }
  }
}

/// Halaman Kalkulator IMT B-CARE — Redesign Selaras dengan Skrining, Artikel, dan Komunitas
class ImtScreen extends StatefulWidget {
  const ImtScreen({super.key});

  @override
  State<ImtScreen> createState() => _ImtScreenState();
}

class _ImtScreenState extends State<ImtScreen> {
  final TextEditingController _beratController = TextEditingController();
  final TextEditingController _tinggiController = TextEditingController();

  final FocusNode _beratFocusNode = FocusNode();
  final FocusNode _tinggiFocusNode = FocusNode();

  bool _isLoading = false;
  double? _calculatedImt;
  double? _submittedBerat;
  double? _submittedTinggi;

  @override
  void initState() {
    super.initState();
    _beratController.addListener(_onInputChanged);
    _tinggiController.addListener(_onInputChanged);
    _beratFocusNode.addListener(_onFocusChanged);
    _tinggiFocusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _beratController.removeListener(_onInputChanged);
    _tinggiController.removeListener(_onInputChanged);
    _beratFocusNode.removeListener(_onFocusChanged);
    _tinggiFocusNode.removeListener(_onFocusChanged);

    _beratController.dispose();
    _tinggiController.dispose();
    _beratFocusNode.dispose();
    _tinggiFocusNode.dispose();
    super.dispose();
  }

  void _onInputChanged() {
    setState(() {});
  }

  void _onFocusChanged() {
    setState(() {});
  }

  double? get _beratValue {
    final text = _beratController.text.trim().replaceAll(',', '.');
    return double.tryParse(text);
  }

  double? get _tinggiValue {
    final text = _tinggiController.text.trim().replaceAll(',', '.');
    return double.tryParse(text);
  }

  bool get _isFormValid {
    final b = _beratValue;
    final t = _tinggiValue;
    return b != null && b > 0 && b <= 300 && t != null && t > 0 && t <= 300;
  }

  String? get _beratError {
    final text = _beratController.text.trim();
    if (text.isEmpty) return null;
    final val = _beratValue;
    if (val == null || val <= 0 || val > 300) {
      return 'Masukkan berat badan yang valid (kg)';
    }
    return null;
  }

  String? get _tinggiError {
    final text = _tinggiController.text.trim();
    if (text.isEmpty) return null;
    final val = _tinggiValue;
    if (val == null || val <= 0 || val > 300) {
      return 'Masukkan tinggi badan yang valid (cm)';
    }
    return null;
  }

  Future<void> _hitungImt() async {
    if (!_isFormValid || _isLoading) return;

    final berat = _beratValue!;
    final tinggi = _tinggiValue!;

    // Tutup keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    // Simulasi loading halus
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    final imt = ImtInfo.calculateImt(
      beratBadanKg: berat,
      tinggiBadanCm: tinggi,
    );

    setState(() {
      _isLoading = false;
      _submittedBerat = berat;
      _submittedTinggi = tinggi;
      _calculatedImt = imt;
    });
  }

  void _handleBack() {
    if (_calculatedImt != null) {
      setState(() {
        _calculatedImt = null;
      });
    } else {
      Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isResultView = _calculatedImt != null;

    return PopScope(
      canPop: !isResultView,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (isResultView) {
          setState(() {
            _calculatedImt = null;
          });
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // 1. Lingkaran Gradien Pink Lembut di pojok kiri atas
            const Positioned(
              top: -80,
              left: -80,
              child: ArtikelTopBlobDecoration(),
            ),

            // 2. Konten Utama
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Top Bar: Tombol Kembali 40px Solid #F0708F ──
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 12,
                      bottom: 4,
                    ),
                    child: ArtikelBackButton(onPressed: _handleBack),
                  ),

                  // ── Judul Besar Rata Kiri "Kalkulator IMT" ──
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    child: Text(
                      'Kalkulator IMT',
                      style: GoogleFonts.poppins(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: ArtikelColors.primary,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),

                  // ── Area Tampilan: Form vs Hasil (AnimatedSwitcher 300ms) ──
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeOutCubic,
                      child: isResultView
                          ? _buildResultView(
                              _submittedBerat ?? 0,
                              _submittedTinggi ?? 0,
                              _calculatedImt ?? 0,
                            )
                          : _buildFormView(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // TAMPILAN 1: FORM INPUT
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildFormView() {
    final bool canSubmit = _isFormValid && !_isLoading;

    return SingleChildScrollView(
      key: const ValueKey('imt_form_view'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Judul Bagian "Masukkan Data" + Subjudul
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: ArtikelColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Masukkan Data',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: ArtikelColors.textTitle,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12.0),
            child: Text(
              'Ketahui status berat badanmu berdasarkan tinggi dan berat badan',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                color: ArtikelColors.textMuted,
                height: 1.45,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // 2. Kartu Form Input (Card Putih Radius 20, Border #F0D9DE, Shadow Lembut)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: ArtikelColors.border,
                width: 1.2,
              ),
              boxShadow: ArtikelColors.subtleCardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Field Berat Badan
                _buildFieldLabel(
                  icon: Icons.monitor_weight_outlined,
                  label: 'Berat Badan (kg)',
                ),
                const SizedBox(height: 8),
                _buildPillTextField(
                  controller: _beratController,
                  focusNode: _beratFocusNode,
                  hintText: 'Contoh: 55',
                  unitText: 'kg',
                  errorText: _beratError,
                  enabled: !_isLoading,
                ),

                const SizedBox(height: 20),

                // Field Tinggi Badan
                _buildFieldLabel(
                  icon: Icons.straighten,
                  label: 'Tinggi Badan (cm)',
                ),
                const SizedBox(height: 8),
                _buildPillTextField(
                  controller: _tinggiController,
                  focusNode: _tinggiFocusNode,
                  hintText: 'Contoh: 160',
                  unitText: 'cm',
                  errorText: _tinggiError,
                  enabled: !_isLoading,
                ),

                const SizedBox(height: 26),

                // Tombol "Hitung IMT" Pill Lebar Tinggi 54
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: canSubmit ? 1.0 : 0.65,
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: canSubmit ? _hitungImt : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArtikelColors.primary,
                        disabledBackgroundColor:
                            ArtikelColors.accent.withValues(alpha: 0.4),
                        foregroundColor: Colors.white,
                        disabledForegroundColor:
                            Colors.white.withValues(alpha: 0.7),
                        elevation: canSubmit ? 4 : 0,
                        shadowColor:
                            ArtikelColors.primary.withValues(alpha: 0.35),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: _isLoading
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Menghitung IMT...',
                                  style: GoogleFonts.poppins(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.calculate_outlined,
                                  size: 22,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Hitung IMT',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // 3. Kartu Info: "Kenapa perlu menghitung IMT?"
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ArtikelColors.disclaimerBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: ArtikelColors.border,
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: ArtikelColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kenapa perlu menghitung IMT?',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ArtikelColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'IMT (Indeks Massa Tubuh) dapat membantu mengetahui apakah massa tubuhmu sudah ideal.',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          color: ArtikelColors.textBody,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 4. Catatan Kecil
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              'Perhitungan IMT ini ditujukan untuk orang dewasa (usia 18 tahun ke atas).',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: ArtikelColors.textMuted,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel({
    required IconData icon,
    required String label,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 19,
          color: ArtikelColors.primary,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: ArtikelColors.textTitle,
          ),
        ),
      ],
    );
  }

  Widget _buildPillTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String hintText,
    required String unitText,
    required String? errorText,
    bool enabled = true,
  }) {
    final isFocused = focusNode.hasFocus;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: enabled ? ArtikelColors.inputBg : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isFocused
                  ? ArtikelColors.primarySoft
                  : (errorText != null
                      ? ArtikelColors.primary
                      : ArtikelColors.border),
              width: isFocused ? 1.5 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  enabled: enabled,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ArtikelColors.textTitle,
                  ),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: GoogleFonts.poppins(
                      color: ArtikelColors.textMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 20),
                child: Text(
                  unitText,
                  style: GoogleFonts.poppins(
                    color: ArtikelColors.textMuted,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 5),
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Text(
              errorText,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: ArtikelColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // TAMPILAN 2: HASIL PERHITUNGAN
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildResultView(double berat, double tinggi, double imt) {
    final imtInfo = ImtInfo.fromValue(imt);
    final categoryColor = ImtCategoryColors.get(imtInfo.category);

    final beratFormatted = berat % 1 == 0
        ? berat.toInt().toString()
        : berat.toStringAsFixed(1).replaceAll('.', ',');

    final tinggiFormatted = tinggi % 1 == 0
        ? tinggi.toInt().toString()
        : tinggi.toStringAsFixed(1).replaceAll('.', ',');

    return SingleChildScrollView(
      key: const ValueKey('imt_result_view'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Dua Kartu Ringkasan Sejajar (Berat & Tinggi Badan)
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  label: 'Berat Badan',
                  value: '$beratFormatted kg',
                  icon: Icons.monitor_weight_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  label: 'Tinggi Badan',
                  value: '$tinggiFormatted cm',
                  icon: Icons.straighten,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 2. Kartu Hasil Utama (Gradien #FFF1F4 ke Putih, Radius 20)
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFFFF1F4),
                  Colors.white,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: ArtikelColors.border,
                width: 1.2,
              ),
              boxShadow: ArtikelColors.subtleCardShadow,
            ),
            child: Column(
              children: [
                // "IMT Kamu"
                Text(
                  'IMT Kamu',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: ArtikelColors.textTitle,
                  ),
                ),
                const SizedBox(height: 6),

                // Angka IMT Besar dengan Animasi Count-Up 500ms
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: imt),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedVal, _) {
                    final displayVal =
                        animatedVal.toStringAsFixed(1).replaceAll('.', ',');
                    return Text(
                      displayVal,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: ArtikelColors.primary,
                        letterSpacing: -1,
                        height: 1.1,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // Badge Kategori Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: categoryColor,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: categoryColor.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Text(
                    imtInfo.label,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // Bar Kategori 5 Segmen dengan Indikator Segitiga
                _buildSegmentedProgressBar(imt, categoryColor),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 3. Kartu Penjelasan Kategori
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: categoryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: categoryColor.withValues(alpha: 0.3),
                width: 1.2,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.info_rounded,
                    color: categoryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'IMT kamu berada dalam kategori ${imtInfo.label.toLowerCase()}',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: categoryColor,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        imtInfo.descMessage,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          color: ArtikelColors.textBody,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 4. Kartu "Tentang IMT"
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ArtikelColors.disclaimerBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: ArtikelColors.border,
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: ArtikelColors.primary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tentang IMT',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ArtikelColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Indeks massa tubuh (IMT) digunakan untuk menentukan berat badan ideal berdasarkan perbandingan berat badan dan tinggi badan.',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: ArtikelColors.textBody,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // 5. Tombol Solid Pill "Lanjut Skrining" (Tinggi 54, Shadow Rose)
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SkriningPertanyaanScreen(
                      beratBadan: berat,
                      tinggiBadan: tinggi,
                      nilaiIMT: imt,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ArtikelColors.primary,
                foregroundColor: Colors.white,
                elevation: 4,
                shadowColor: ArtikelColors.primary.withValues(alpha: 0.35),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: Text(
                'Lanjut Skrining',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Card kecil ringkasan berat atau tinggi badan
  Widget _buildSummaryCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ArtikelColors.border,
          width: 1.2,
        ),
        boxShadow: ArtikelColors.subtleCardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: ArtikelColors.tint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: ArtikelColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: ArtikelColors.textMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.textTitle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Bar horizontal 5 segmen dengan indikator segitiga penunjuk
  Widget _buildSegmentedProgressBar(double userImt, Color activeColor) {
    const segmentColors = [
      ImtCategoryColors.kurus,
      ImtCategoryColors.normal,
      ImtCategoryColors.berlebih,
      ImtCategoryColors.obesitas,
      ImtCategoryColors.morbid,
    ];

    // Proporsi penunjuk pointer (0.0 .. 1.0)
    double targetFraction;
    if (userImt < 18.5) {
      final t = ((userImt - 13.0) / (18.5 - 13.0)).clamp(0.0, 1.0);
      targetFraction = (0.0 + (t * 0.2)).clamp(0.02, 0.18);
    } else if (userImt < 25.0) {
      final t = ((userImt - 18.5) / (25.0 - 18.5)).clamp(0.0, 1.0);
      targetFraction = (0.2 + (t * 0.2)).clamp(0.22, 0.38);
    } else if (userImt < 30.0) {
      final t = ((userImt - 25.0) / (30.0 - 25.0)).clamp(0.0, 1.0);
      targetFraction = (0.4 + (t * 0.2)).clamp(0.42, 0.58);
    } else if (userImt < 40.0) {
      final t = ((userImt - 30.0) / (40.0 - 30.0)).clamp(0.0, 1.0);
      targetFraction = (0.6 + (t * 0.2)).clamp(0.62, 0.78);
    } else {
      final t = ((userImt - 40.0) / (48.0 - 40.0)).clamp(0.0, 1.0);
      targetFraction = (0.8 + (t * 0.2)).clamp(0.82, 0.98);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        const triangleWidth = 14.0;

        return Column(
          children: [
            // Indikator segitiga dengan animasi geser halus 500ms
            SizedBox(
              height: 12,
              width: totalWidth,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0.0, end: targetFraction),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, animFraction, _) {
                  final pointerLeft =
                      (totalWidth * animFraction - (triangleWidth / 2)).clamp(
                    0.0,
                    totalWidth - triangleWidth,
                  );
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: pointerLeft,
                        top: 0,
                        child: CustomPaint(
                          size: const Size(triangleWidth, 10),
                          painter: _TrianglePointerPainter(color: activeColor),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: 4),

            // Bar 5 Segmen dengan sudut luar membulat
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 12,
                child: Row(
                  children: List.generate(segmentColors.length, (index) {
                    return Expanded(
                      child: Container(
                        margin: EdgeInsets.only(
                          right: index < segmentColors.length - 1 ? 2.5 : 0,
                        ),
                        color: segmentColors[index],
                      ),
                    );
                  }),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Label 5 Segmen: aman di 360px karena FittedBox scaleDown
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSegmentLabel('Kurus', '<18,5'),
                _buildSegmentLabel('Normal', '18,5-24,9'),
                _buildSegmentLabel('Berlebih', '25,0-29,9'),
                _buildSegmentLabel('Obesitas', '30,0-39,9'),
                _buildSegmentLabel('Morbid', '>40,0'),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildSegmentLabel(String title, String range) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.0),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: ArtikelColors.textTitle,
                ),
              ),
            ),
            const SizedBox(height: 1),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                range,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  color: ArtikelColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter untuk segitiga penunjuk (pointer) menghadap ke bawah
class _TrianglePointerPainter extends CustomPainter {
  final Color color;

  const _TrianglePointerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePointerPainter oldDelegate) =>
      oldDelegate.color != color;
}
