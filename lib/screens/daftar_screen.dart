import 'package:flutter/material.dart';
import '../widgets/wave_header.dart';
import 'verifikasi_screen.dart';

/// Halaman Daftar Akun / Register Form B-Care
class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  late final TextEditingController _namaDepanController;
  late final TextEditingController _namaBelakangController;
  late final TextEditingController _emailController;

  bool _agreeToTerms = false;

  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _labelColor = Color(0xFF2D2D2D);
  static const Color _hintColor = Color(0xFFAAAAAA);
  static const Color _inputFillColor = Color(0xFFF9F9FA);
  static const Color _inputBorderColor = Color(0xFFE5E5E8);
  static const Color _charcoalGrey = Color(0xFF656462);

  @override
  void initState() {
    super.initState();
    _namaDepanController = TextEditingController();
    _namaBelakangController = TextEditingController();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _namaDepanController.dispose();
    _namaBelakangController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleDaftar() {
    final namaDepan = _namaDepanController.text.trim();
    final namaBelakang = _namaBelakangController.text.trim();
    final email = _emailController.text.trim();

    if (namaDepan.isEmpty) {
      _showWarningSnackBar('Silakan isi Nama Depan');
      return;
    }

    if (namaBelakang.isEmpty) {
      _showWarningSnackBar('Silakan isi Nama Belakang');
      return;
    }

    if (email.isEmpty) {
      _showWarningSnackBar('Silakan isi Email');
      return;
    }

    if (!_agreeToTerms) {
      _showWarningSnackBar(
        'Harap setujui Syarat & Ketentuan dan Kebijakan Privasi',
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => VerifikasiScreen(email: email),
      ),
    );
  }

  void _showWarningSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _primaryPink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background dekoratif motif daun (Full Screen)
          Positioned.fill(
            child: Image.asset(
              'assets/images/bg_leaf_pattern.png',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/bg_leaf_pattern.jpeg',
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          ),

          // Konten formulir daftar akun
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 110),

                  // Logo kecil B-Care
                  Image.asset(
                    'assets/images/logo_bcare.png',
                    height: 48,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(
                          Icons.favorite_rounded,
                          color: _primaryPink,
                          size: 28,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'B-Care',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _primaryPink,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Judul Halaman
                  const Text(
                    'Daftar Akun',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: _primaryPink,
                      letterSpacing: -0.3,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Field 1: Nama Depan
                  _buildInputField(
                    label: 'Nama Depan',
                    hint: 'Isi Nama Depan',
                    controller: _namaDepanController,
                  ),

                  const SizedBox(height: 16),

                  // Field 2: Nama Belakang
                  _buildInputField(
                    label: 'Nama Belakang',
                    hint: 'Isi Nama Belakang',
                    controller: _namaBelakangController,
                  ),

                  const SizedBox(height: 16),

                  // Field 3: Email*
                  _buildInputField(
                    label: 'Email',
                    hint: 'Isi Email',
                    controller: _emailController,
                    isRequired: true,
                    keyboardType: TextInputType.emailAddress,
                  ),

                  const SizedBox(height: 20),

                  // Checkbox Persetujuan Syarat & Ketentuan
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: _agreeToTerms,
                          onChanged: (val) {
                            setState(() {
                              _agreeToTerms = val ?? false;
                            });
                          },
                          activeColor: _primaryPink,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                          side: const BorderSide(
                            color: Color(0xFFC0C0C0),
                            width: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _agreeToTerms = !_agreeToTerms;
                            });
                          },
                          child: RichText(
                            text: const TextSpan(
                              text: 'Dengan mendaftar akun, saya menyetujui ',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF666666),
                                height: 1.45,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Syarat & Ketentuan',
                                  style: TextStyle(
                                    color: Color(0xFF2D2D2D),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text: '  ',
                                ),
                                TextSpan(
                                  text: 'Kebijakan Privasi',
                                  style: TextStyle(
                                    color: Color(0xFF2D2D2D),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Tombol Submit "Masuk"
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _handleDaftar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _charcoalGrey,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Masuk',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),

          // Gelombang gradasi pink di bagian atas dengan tombol kembali
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: WaveHeader(
              height: 180,
              showBackButton: true,
              onBackPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  /// Helper untuk merender label dan input TextField
  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _labelColor,
            ),
            children: isRequired
                ? const [
                    TextSpan(
                      text: '*',
                      style: TextStyle(
                        color: _primaryPink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ]
                : null,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 14,
              color: _hintColor,
            ),
            filled: true,
            fillColor: _inputFillColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: _inputBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: _inputBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: _primaryPink, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
