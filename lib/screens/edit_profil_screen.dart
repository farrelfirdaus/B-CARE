import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/user_model.dart';
import '../services/preference_service.dart';
import '../widgets/profile_header.dart';

/// Halaman Edit Profil Pengguna B-Care (Layar B)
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
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.user.firstName);
    _lastNameController = TextEditingController(text: widget.user.lastName);
    _emailController = TextEditingController(text: widget.user.email);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _handleUpdate() {
    if (!_formKey.currentState!.validate()) return;

    final updated = widget.user.copyWith(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
    );

    // Update global state
    PreferenceService.instance.updateUser(updated);

    // Update Firebase Auth displayName & Firestore users/{uid}
    final fbUser = FirebaseAuth.instance.currentUser;
    if (fbUser != null) {
      final newDisplayName = '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'.trim();
      try {
        fbUser.updateDisplayName(newDisplayName);
      } catch (_) {}
      try {
        FirebaseFirestore.instance.collection('users').doc(fbUser.uid).set({
          'firstName': _firstNameController.text.trim(),
          'lastName': _lastNameController.text.trim(),
          'email': _emailController.text.trim(),
        }, SetOptions(merge: true));
      } catch (_) {}
    }

    // Tampilkan snackbar sukses singkat
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profil berhasil diperbarui'),
        backgroundColor: AppColors.accentPink,
        behavior: SnackBarBehavior.floating,
        duration: Duration(milliseconds: 1500),
      ),
    );

    // Kembali ke ProfilScreen dengan membawa data yang terupdate
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    // Inisial avatar yang reaktif sesuai text input
    final currentFirst = _firstNameController.text.trim();
    final currentLast = _lastNameController.text.trim();
    String initials = 'P';
    if (currentFirst.isNotEmpty && currentLast.isNotEmpty) {
      initials = '${currentFirst[0]}${currentLast[0]}'.toUpperCase();
    } else if (currentFirst.length >= 2) {
      initials = currentFirst.substring(0, 2).toUpperCase();
    } else if (currentFirst.isNotEmpty) {
      initials = currentFirst[0].toUpperCase();
    }

    return Scaffold(
      backgroundColor: AppColors.bodyWhite,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // 1 & 2. Header dengan Avatar Overlap (TANPA nama/email di bawahnya)
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: ProfileHeader(
                    title: 'Edit Profil',
                    onBack: () => Navigator.pop(context),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white,
                        width: 3.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.paleAvatarBg,
                      child: Text(
                        initials,
                        style: const TextStyle(
                          color: AppColors.textMaroon,
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 3. Card Besar Background lightPinkCard Berisi 3 Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.lightPinkCard,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Label & Input 1: Nama Depan
                      const Text(
                        'Nama Depan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _firstNameController,
                        onChanged: (_) => setState(() {}),
                        decoration: _buildInputDecoration('Masukkan nama depan'),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama depan tidak boleh kosong';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Label & Input 2: Nama Belakang
                      const Text(
                        'Nama Belakang',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _lastNameController,
                        onChanged: (_) => setState(() {}),
                        decoration: _buildInputDecoration('Masukkan nama belakang'),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama belakang tidak boleh kosong';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 16),

                      // Label & Input 3: Email
                      const Text(
                        'Email',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _buildInputDecoration('contoh@gmail.com'),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Email tidak boleh kosong';
                          }
                          if (!val.contains('@')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 4. Tombol "Update": Full Width, Solid accentPink, Radius Pill
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _handleUpdate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentPink,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Update',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accentPink, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.dangerRed, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.dangerRed, width: 1.5),
      ),
    );
  }
}
