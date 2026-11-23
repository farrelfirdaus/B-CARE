import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/user_model.dart';
import '../services/preference_service.dart';

/// Halaman Edit Profil Akun B-Care
class EditProfilScreen extends StatefulWidget {
  final UserModel user;

  const EditProfilScreen({
    super.key,
    required this.user,
  });

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _nikController;
  late final TextEditingController _alamatController;

  DateTime? _selectedTanggalLahir;
  String? _selectedJenisKelamin;
  String? _tanggalLahirError;
  String? _jenisKelaminError;
  bool _isLoading = false;

  static const Color _primaryPink = Color(0xFFBE4561);
  static const Color _lightPinkBg = Color(0xFFFBE0E5);
  static const Color _borderColor = Color(0xFFF4C6D0);

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.user.firstName);
    _lastNameController = TextEditingController(text: widget.user.lastName);
    _phoneController = TextEditingController(text: widget.user.phoneNumber);
    _emailController = TextEditingController(text: widget.user.email);
    _nikController = TextEditingController(text: widget.user.nik ?? '');
    _alamatController = TextEditingController(text: widget.user.alamat ?? '');
    _selectedTanggalLahir = widget.user.tanggalLahir;
    _selectedJenisKelamin = widget.user.jenisKelamin;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _nikController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  String _formatTanggal(DateTime dt) {
    const bulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final d = dt.day.toString().padLeft(2, '0');
    final m = bulan[dt.month - 1];
    return '$d $m ${dt.year}';
  }

  Future<void> _pilihTanggalLahir() async {
    final now = DateTime.now();
    final initial = _selectedTanggalLahir ?? DateTime(now.year - 20, 1, 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? initial : now,
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
      helpText: 'PILIH TANGGAL LAHIR',
      cancelText: 'BATAL',
      confirmText: 'PILIH',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primaryPink,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedTanggalLahir = picked;
        _tanggalLahirError = null;
      });
    }
  }

  Future<void> _handleSave() async {
    final formValid = _formKey.currentState!.validate();

    setState(() {
      _tanggalLahirError = _selectedTanggalLahir == null
          ? 'Tanggal lahir wajib dipilih'
          : null;
      _jenisKelaminError =
          (_selectedJenisKelamin == null || _selectedJenisKelamin!.trim().isEmpty)
              ? 'Jenis kelamin wajib dipilih'
              : null;
    });

    if (!formValid || _tanggalLahirError != null || _jenisKelaminError != null) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final updated = widget.user.copyWith(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      email: widget.user.email,
      nik: _nikController.text.trim(),
      tanggalLahir: _selectedTanggalLahir,
      jenisKelamin: _selectedJenisKelamin?.trim(),
      alamat: _alamatController.text.trim(),
    );

    // Simpan ke SharedPreferences & Cloud Firestore
    await PreferenceService.instance.updateUser(updated);

    if (!mounted) return;

    // Update Firebase Auth displayName
    final fbUser = FirebaseAuth.instance.currentUser;
    if (fbUser != null) {
      final newDisplayName =
          '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
              .trim();
      try {
        await fbUser.updateDisplayName(newDisplayName);
      } catch (_) {}
    }

    // Tampilkan snackbar sukses singkat
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Profil berhasil diperbarui',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
        ),
        backgroundColor: _primaryPink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1600),
      ),
    );

    Navigator.pop(context, updated);
  }

  Widget _buildIdentitasBanner() {
    if (widget.user.isIdentitasLengkap) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF4C6D0), width: 1.2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: _primaryPink,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Lengkapi informasi pribadi terlebih dahulu',
              style: GoogleFonts.poppins(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _primaryPink,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: _lightPinkBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: _primaryPink,
              size: 24,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Profil',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _primaryPink,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner jika identitas belum lengkap
              _buildIdentitasBanner(),

              // Kartu Form Profil
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _borderColor, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: _primaryPink.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Input 1: Nama Depan (Wajib, Editable)
                    _buildFieldLabel('Nama Depan', isRequired: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _firstNameController,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: _buildInputDecoration(
                        hint: 'Masukkan nama depan',
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Nama depan tidak boleh kosong';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Input 2: Nama Belakang (Opsional, Editable)
                    _buildFieldLabel('Nama Belakang'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _lastNameController,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: _buildInputDecoration(
                        hint: 'Masukkan nama belakang (opsional)',
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Input 3: NIK (16 digit angka, Wajib, Editable)
                    _buildFieldLabel('NIK (Nomor Induk Kependudukan)',
                        isRequired: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nikController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(16),
                      ],
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: _buildInputDecoration(
                        hint: '16 digit NIK',
                        prefixIcon: Icons.badge_outlined,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'NIK tidak boleh kosong';
                        }
                        if (val.trim().length != 16) {
                          return 'NIK harus 16 digit angka';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Input 4: Tanggal Lahir (Date Picker, Wajib)
                    _buildFieldLabel('Tanggal Lahir', isRequired: true),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _pilihTanggalLahir,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: _lightPinkBg.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _tanggalLahirError != null
                                ? Colors.redAccent
                                : _borderColor,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              color: _primaryPink,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedTanggalLahir != null
                                    ? _formatTanggal(_selectedTanggalLahir!)
                                    : 'Pilih tanggal lahir',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: _selectedTanggalLahir != null
                                      ? Colors.black87
                                      : Colors.black38,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_drop_down_rounded,
                              color: _primaryPink,
                              size: 24,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_tanggalLahirError != null) ...[
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          _tanggalLahirError!,
                          style: GoogleFonts.poppins(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Input 5: Jenis Kelamin (Wajib)
                    _buildFieldLabel('Jenis Kelamin', isRequired: true),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: _buildGenderOption(
                            label: 'Perempuan',
                            icon: Icons.female_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildGenderOption(
                            label: 'Laki-laki',
                            icon: Icons.male_rounded,
                          ),
                        ),
                      ],
                    ),
                    if (_jenisKelaminError != null) ...[
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          _jenisKelaminError!,
                          style: GoogleFonts.poppins(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Input 6: Alamat (Wajib, Editable)
                    _buildFieldLabel('Alamat Lengkap', isRequired: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _alamatController,
                      maxLines: 3,
                      keyboardType: TextInputType.streetAddress,
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: _buildInputDecoration(
                        hint: 'Masukkan alamat lengkap domisili',
                        prefixIcon: Icons.home_outlined,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Alamat tidak boleh kosong';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Input 7: Nomor Handphone (Wajib)
                    _buildFieldLabel('Nomor Handphone', isRequired: true),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                      ],
                      style: GoogleFonts.poppins(fontSize: 14),
                      decoration: _buildInputDecoration(
                        hint: '08xxxxxxxxxx atau +62xxxxxxxxxx',
                        prefixIcon: Icons.phone_outlined,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Nomor handphone tidak boleh kosong';
                        }
                        final clean = val.trim();
                        if (!clean.startsWith('08') &&
                            !clean.startsWith('+62')) {
                          return 'Nomor handphone harus diawali 08 atau +62';
                        }
                        final digits = clean.startsWith('+')
                            ? clean.substring(1)
                            : clean;
                        if (!RegExp(r'^\d+$').hasMatch(digits)) {
                          return 'Nomor handphone hanya boleh berisi angka';
                        }
                        final totalDigits =
                            clean.replaceAll(RegExp(r'\D'), '');
                        if (totalDigits.length < 10 ||
                            totalDigits.length > 14) {
                          return 'Nomor handphone harus 10-14 digit';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // Input 8: Email (Read-only, Abu-abu, Tidak bisa diedit/fokus)
                    _buildFieldLabel('Email'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _emailController,
                      readOnly: true,
                      canRequestFocus: false,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        hintText: widget.user.email,
                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: Colors.grey.shade500,
                          size: 20,
                        ),
                        suffixIcon: Icon(
                          Icons.lock_outline_rounded,
                          color: Colors.grey.shade500,
                          size: 18,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Tombol Simpan Perubahan & Batal
              Row(
                children: [
                  // Tombol Batal
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed:
                            _isLoading ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primaryPink,
                          side: const BorderSide(
                            color: _borderColor,
                            width: 1.4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          'Batal',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Tombol Simpan Perubahan
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleSave,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryPink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Simpan Perubahan',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderOption({
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedJenisKelamin == label;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedJenisKelamin = label;
          _jenisKelaminError = null;
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? _primaryPink.withValues(alpha: 0.12)
              : _lightPinkBg.withValues(alpha: 0.20),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? _primaryPink : _borderColor,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? _primaryPink : Colors.grey.shade600,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? _primaryPink : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        if (isRequired)
          const Text(
            ' *',
            style: TextStyle(color: Colors.redAccent, fontSize: 13),
          ),
      ],
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: _lightPinkBg.withValues(alpha: 0.25),
      hintText: hint,
      hintStyle: GoogleFonts.poppins(color: Colors.black38, fontSize: 13),
      prefixIcon: Icon(prefixIcon, color: _primaryPink, size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _primaryPink, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}
