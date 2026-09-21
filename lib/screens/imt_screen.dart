import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/imt_helper.dart';
import '../widgets/imt_app_bar.dart';
import 'imt_hasil_screen.dart';

/// Halaman Kalkulator IMT (Input Berat Badan & Tinggi Badan)
class ImtScreen extends StatefulWidget {
  const ImtScreen({super.key});

  @override
  State<ImtScreen> createState() => _ImtScreenState();
}

class _ImtScreenState extends State<ImtScreen> {
  final TextEditingController _beratController = TextEditingController();
  final TextEditingController _tinggiController = TextEditingController();

  bool _isLoading = false;

  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _maroonAccent = Color(0xFF6E2A3A);
  static const Color _borderGrey = Color(0xFFDCDCE0);

  @override
  void initState() {
    super.initState();
    _beratController.addListener(_onInputChanged);
    _tinggiController.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _beratController.removeListener(_onInputChanged);
    _tinggiController.removeListener(_onInputChanged);
    _beratController.dispose();
    _tinggiController.dispose();
    super.dispose();
  }

  void _onInputChanged() {
    setState(() {});
  }

  bool get _isFormValid {
    final berat = double.tryParse(_beratController.text.replaceAll(',', '.'));
    final tinggi = double.tryParse(_tinggiController.text.replaceAll(',', '.'));
    return berat != null && berat > 0 && tinggi != null && tinggi > 0;
  }

  Future<void> _hitungImt() async {
    if (!_isFormValid || _isLoading) return;

    final berat = double.parse(_beratController.text.replaceAll(',', '.'));
    final tinggi = double.parse(_tinggiController.text.replaceAll(',', '.'));

    // Tutup keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    // Simulasi loading selama 1.5 detik
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    final imt = ImtInfo.calculateImt(
      beratBadanKg: berat,
      tinggiBadanCm: tinggi,
    );

    setState(() {
      _isLoading = false;
    });

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ImtHasilScreen(
          beratBadan: berat,
          tinggiBadan: tinggi,
          imt: imt,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canSubmit = _isFormValid && !_isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const ImtAppBar(title: 'Kalkulator IMT'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. SECTION "Masukkan Data"
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Garis vertikal kecil merah marun sebagai aksen
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: _maroonAccent,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Masukkan Data',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _maroonAccent,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Padding(
                padding: EdgeInsets.only(left: 12.0),
                child: Text(
                  'Ketahui status berat badanmu berdasarkan tinggi dan berat badan',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF757575),
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 2. CARD FORM INPUT (Card Putih Rounded)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFF3CBD4),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryPink.withValues(alpha: 0.08),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Field Berat Badan
                    _buildInputLabel(
                      icon: Icons.monitor_weight_outlined,
                      label: 'Berat Badan (kg)',
                    ),
                    const SizedBox(height: 8),
                    _buildTextField(
                      controller: _beratController,
                      hintText: 'Contoh: 55',
                      suffixText: 'kg',
                      enabled: !_isLoading,
                    ),
                    const SizedBox(height: 20),

                    // Field Tinggi Badan (dengan indikator loading jika sedang proses)
                    _buildInputLabel(
                      icon: Icons.straighten_rounded,
                      label: 'Tinggi Badan (cm)',
                    ),
                    const SizedBox(height: 8),
                    _isLoading
                        ? Container(
                            height: 52,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF2F4),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _primaryPink.withValues(alpha: 0.3),
                                width: 1.2,
                              ),
                            ),
                            child: const Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: _primaryPink,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    'Menghitung IMT...',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _primaryPink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : _buildTextField(
                            controller: _tinggiController,
                            hintText: 'Contoh: 160',
                            suffixText: 'cm',
                            enabled: !_isLoading,
                          ),
                    const SizedBox(height: 26),

                    // Tombol Hitung IMT (Pill Pink Solid)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: canSubmit ? _hitungImt : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryPink,
                          disabledBackgroundColor:
                              _primaryPink.withValues(alpha: 0.38),
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white70,
                          elevation: canSubmit ? 3 : 0,
                          shadowColor: _primaryPink.withValues(alpha: 0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.calculate_outlined,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Hitung IMT',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 3. CARD KEDUA: "Kenapa perlu menghitung IMT?"
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightPinkCard.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFF3CBD4),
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
                        color: _primaryPink,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kenapa perlu menghitung IMT?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _primaryPink,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'IMT (Indeks Massa Tubuh) dapat membantu mengetahui apakah massa tubuhmu sudah ideal.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF666666),
                              height: 1.4,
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
        ),
      ),
    );
  }

  Widget _buildInputLabel({
    required IconData icon,
    required String label,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: _maroonAccent,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF333333),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required String suffixText,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        color: Color(0xFF222222),
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xFFAAAAAA),
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        suffixText: suffixText,
        suffixStyle: const TextStyle(
          color: Color(0xFF757575),
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        filled: true,
        fillColor: enabled ? Colors.white : const Color(0xFFF9F9F9),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: _borderGrey,
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: _primaryPink,
            width: 1.5,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: _borderGrey.withValues(alpha: 0.6),
            width: 1.2,
          ),
        ),
      ),
    );
  }
}
