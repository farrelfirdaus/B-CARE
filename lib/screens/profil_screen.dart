import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image/image.dart' as img;
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/community_firestore_service.dart';
import '../services/preference_service.dart';
import '../widgets/konfirmasi_keluar_dialog.dart';
import '../widgets/pink_blob_background.dart';
import 'bantuan_screen.dart';
import 'edit_profil_screen.dart';
import 'kebijakan_privasi_screen.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'pengaturan_notifikasi_screen.dart';
import 'privasi_keamanan_screen.dart';
import 'syarat_ketentuan_screen.dart';
import 'masuk_screen.dart';

/// Halaman Profil Pengguna B-CARE dengan Desain Feminin & Modern
class ProfilScreen extends StatefulWidget {
  /// Callback jika screen ini berada di dalam tab parent (BerandaScreen)
  final void Function(int index)? onTabSelected;
  final bool showBottomNav;
  final bool? isAdmin;

  const ProfilScreen({
    super.key,
    this.onTabSelected,
    this.showBottomNav = false,
    this.isAdmin,
  });

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  // Palet Warna Khas B-CARE
  static const Color _primaryPink = Color(0xFFBE4561); // Pink Tua
  static const Color _lightPinkBg = Color(0xFFFBE0E5); // Pink Muda Lembut
  static const Color _borderColor = Color(0xFFF4C6D0); // Border Pink Tipis
  static const Color _iconCircleBg = Color(0xFFFDE8EC); // Lingkaran Ikon Pink
  static const Color _textGrey = Color(0xFF6E6E6E);

  late UserModel _user;
  final ImagePicker _imagePicker = ImagePicker();

  String? _adminPhotoUrl;
  String? _adminCustomName;
  String? _adminCustomRole;
  bool _isUploadingPhoto = false;
  bool _hasPhotoError = false;

  bool get _isAdmin {
    if (widget.isAdmin != null) return widget.isAdmin!;
    if (_user.isAdmin) return true;
    if (PreferenceService.instance.currentUser.isAdmin) return true;
    try {
      final fbEmail = FirebaseAuth.instance.currentUser?.email?.toLowerCase() ?? '';
      if (fbEmail == 'admin12345@gmail.com' || fbEmail.contains('admin')) return true;
    } catch (_) {}
    return false;
  }

  String get _adminRole {
    if (_adminCustomRole != null && _adminCustomRole!.isNotEmpty) {
      return _adminCustomRole!;
    }
    return 'Administrator';
  }

  String get _adminName {
    if (_adminCustomName != null && _adminCustomName!.isNotEmpty) {
      return _adminCustomName!;
    }
    try {
      final authName = FirebaseAuth.instance.currentUser?.displayName?.trim();
      if (authName != null &&
          authName.isNotEmpty &&
          authName.toLowerCase() != 'user' &&
          authName.toLowerCase() != 'pengguna') {
        return authName;
      }
    } catch (_) {}
    final prefName = PreferenceService.instance.currentUser.fullName.trim();
    if (prefName.isNotEmpty &&
        prefName.toLowerCase() != 'carmenita lestari' &&
        prefName.toLowerCase() != 'user' &&
        prefName.toLowerCase() != 'pengguna') {
      return prefName;
    }
    return 'Ayu Lestari';
  }

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    final words = trimmed
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '';
    if (words.length == 1) {
      return words[0][0].toUpperCase();
    }
    return (words[0][0] + words[1][0]).toUpperCase();
  }

  String get _currentAdminEmail {
    try {
      final authEmail = FirebaseAuth.instance.currentUser?.email?.trim();
      if (authEmail != null && authEmail.isNotEmpty) {
        return authEmail;
      }
    } catch (_) {}
    final prefEmail = PreferenceService.instance.currentUser.email.trim();
    if (prefEmail.isNotEmpty && prefEmail.toLowerCase() != 'carmenita@bcare.id') {
      return prefEmail;
    }
    return 'admin12345@gmail.com';
  }

  @override
  void initState() {
    super.initState();
    _user = PreferenceService.instance.currentUser;
    // Dengarkan pembaruan data pengguna secara reaktif
    PreferenceService.instance.userNotifier.addListener(_onUserUpdated);
    // Muat ulang data dari akun yang sedang login
    _syncUserData();
    _loadAdminProfileData();
  }

  Future<void> _loadAdminProfileData() async {
    try {
      final fbUser = FirebaseAuth.instance.currentUser;
      String? photo = fbUser?.photoURL;
      String? name;
      String? role;
      final uid = fbUser?.uid;
      final email = fbUser?.email ?? _currentAdminEmail;

      if (uid != null && uid.isNotEmpty) {
        try {
          final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
          if (doc.exists && doc.data() != null) {
            final data = doc.data()!;
            final p = (data['photoUrl'] as String?)?.trim();
            if (p != null && p.isNotEmpty) {
              photo = p;
            }

            // Ambil nama dari berbagai kemungkinan field nama
            final rawName = (data['nama'] as String?)?.trim() ??
                (data['name'] as String?)?.trim() ??
                (data['fullName'] as String?)?.trim();
            final fName = (data['firstName'] as String?)?.trim() ?? '';
            final lName = (data['lastName'] as String?)?.trim() ?? '';
            final combined = '$fName $lName'.trim();

            if (rawName != null &&
                rawName.isNotEmpty &&
                rawName.toLowerCase() != 'user' &&
                rawName.toLowerCase() != 'pengguna') {
              name = rawName;
            } else if (combined.isNotEmpty &&
                combined.toLowerCase() != 'user' &&
                combined.toLowerCase() != 'pengguna') {
              name = combined;
            }

            // Ambil peran dari Firestore
            final rawRole = (data['peran'] as String?)?.trim() ??
                (data['role'] as String?)?.trim();
            if (rawRole != null && rawRole.isNotEmpty) {
              if (rawRole.toLowerCase() == 'admin') {
                role = 'Administrator';
              } else {
                role = rawRole;
              }
            }

            // Jika field nama belum ada atau bernilai cadangan (User), isi nilai awal "Ayu Lestari" dan "Administrator" satu kali
            final hasValidName = name != null && name.isNotEmpty;
            if (!hasValidName) {
              name = 'Ayu Lestari';
              role = role ?? 'Administrator';
              await FirebaseFirestore.instance.collection('users').doc(uid).set({
                'nama': 'Ayu Lestari',
                'name': 'Ayu Lestari',
                'fullName': 'Ayu Lestari',
                'firstName': 'Ayu',
                'lastName': 'Lestari',
                'peran': role,
                'role': 'admin',
                'email': email,
              }, SetOptions(merge: true));
              try {
                await fbUser?.updateDisplayName('Ayu Lestari');
              } catch (_) {}
            }
          } else {
            // Dokumen belum ada, buat nilai awal ke Firestore satu kali
            name = 'Ayu Lestari';
            role = 'Administrator';
            await FirebaseFirestore.instance.collection('users').doc(uid).set({
              'nama': 'Ayu Lestari',
              'name': 'Ayu Lestari',
              'fullName': 'Ayu Lestari',
              'firstName': 'Ayu',
              'lastName': 'Lestari',
              'peran': 'Administrator',
              'role': 'admin',
              'email': email,
              'createdAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));
            try {
              await fbUser?.updateDisplayName('Ayu Lestari');
            } catch (_) {}
          }
        } catch (e) {
          debugPrint('[ProfilAdmin] Gagal baca/inisialisasi Firestore: $e');
        }
      }

      if (mounted) {
        setState(() {
          if (photo != null && photo.isNotEmpty) {
            _adminPhotoUrl = photo;
          }
          if (name != null && name.isNotEmpty) {
            _adminCustomName = name;
          }
          if (role != null && role.isNotEmpty) {
            _adminCustomRole = role;
          }
        });
      }
    } catch (e) {
      debugPrint('[ProfilAdmin] Error _loadAdminProfileData: $e');
    }
  }

  Future<File> _processAndCropSquareImage(File originalFile) async {
    try {
      final bytes = await originalFile.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return originalFile;

      // 1. Center crop ke persegi
      final size = decoded.width < decoded.height ? decoded.width : decoded.height;
      final x = (decoded.width - size) ~/ 2;
      final y = (decoded.height - size) ~/ 2;
      img.Image cropped = img.copyCrop(
        decoded,
        x: x,
        y: y,
        width: size,
        height: size,
      );

      // 2. Perkecil maksimal 1024px
      if (cropped.width > 1024) {
        cropped = img.copyResize(
          cropped,
          width: 1024,
          height: 1024,
          interpolation: img.Interpolation.linear,
        );
      }

      // 3. Kompresi JPEG kualitas ~80%
      final jpgBytes = img.encodeJpg(cropped, quality: 80);

      // 4. Tulis ke file sementara
      final tempDir = originalFile.parent;
      final processedFile = File(
        '${tempDir.path}/admin_avatar_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await processedFile.writeAsBytes(jpgBytes);
      return processedFile;
    } catch (e) {
      debugPrint('[ProfilAdmin] Gagal memproses gambar: $e');
      return originalFile;
    }
  }

  Future<void> _pickAndUploadAdminPhoto(ImageSource source) async {
    try {
      final XFile? picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (picked == null) {
        // Admin membatalkan pemilihan foto
        return;
      }

      if (!mounted) return;
      setState(() {
        _isUploadingPhoto = true;
      });

      final originalFile = File(picked.path);
      final croppedFile = await _processAndCropSquareImage(originalFile);

      final fbUser = FirebaseAuth.instance.currentUser;
      final uid = fbUser?.uid ?? 'admin_uid';
      final email = fbUser?.email ?? _currentAdminEmail;

      // Upload ke Firebase Storage pada path profile_photos/{uid_admin}.jpg
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_photos/$uid.jpg');

      final uploadTask = storageRef.putFile(
        croppedFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      // Simpan download URL ke Firestore users/{uid} field photoUrl
      try {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'photoUrl': downloadUrl,
          'email': email,
          'role': 'admin',
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (e) {
        debugPrint('[ProfilAdmin] Gagal simpan URL ke Firestore: $e');
      }

      // Update photoURL di FirebaseAuth
      try {
        if (fbUser != null) {
          await fbUser.updatePhotoURL(downloadUrl);
          await fbUser.reload();
        }
      } catch (e) {
        debugPrint('[ProfilAdmin] Gagal update FirebaseAuth photoURL: $e');
      }

      // Update preferensi lokal
      try {
        await PreferenceService.instance.updatePhoto(downloadUrl);
      } catch (e) {
        debugPrint('[ProfilAdmin] Gagal update PreferenceService: $e');
      }

      if (!mounted) return;
      setState(() {
        _adminPhotoUrl = downloadUrl;
        _isUploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Foto profil berhasil diperbarui',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: _primaryPink,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      debugPrint('[ProfilAdmin] Gagal upload foto profil: $e');
      if (!mounted) return;
      setState(() {
        _isUploadingPhoto = false;
      });

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memperbarui foto profil',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showAdminPhotoSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Ganti Foto Profil',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: _lightPinkBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      color: _primaryPink,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    'Kamera',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Ambil foto baru langsung dari kamera',
                    style: GoogleFonts.poppins(fontSize: 11.5, color: _textGrey),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndUploadAdminPhoto(ImageSource.camera);
                  },
                ),
                const Divider(color: _lightPinkBg, height: 1),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: _lightPinkBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.photo_library_rounded,
                      color: _primaryPink,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    'Galeri',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Pilih foto dari galeri perangkat',
                    style: GoogleFonts.poppins(fontSize: 11.5, color: _textGrey),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndUploadAdminPhoto(ImageSource.gallery);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    PreferenceService.instance.userNotifier.removeListener(_onUserUpdated);
    super.dispose();
  }

  Future<void> _syncUserData() async {
    await PreferenceService.instance.syncUserDataFromFirestore();
    _onUserUpdated();
  }

  void _onUserUpdated() {
    if (mounted) {
      setState(() {
        _user = PreferenceService.instance.currentUser;
        _hasPhotoError = false;
      });
    }
  }

  /// Nama yang ditampilkan: selalu dari akun yang sedang login,
  /// jika tidak tersedia tampilkan teks netral (bukan nama akun lain)
  String get _displayName {
    final name = _user.fullName.trim();
    final lower = name.toLowerCase();
    if (name.isNotEmpty && lower != 'carmenita lestari' && lower != 'user') {
      return name;
    }
    final session = AuthService.activeUserName.trim();
    if (session.isNotEmpty && session.toLowerCase() != 'carmenita lestari') {
      return session;
    }
    return 'Pengguna';
  }

  // ─── FOTO PROFIL: PICK DARI GALERI & HAPUS ─────────────────────────────────

  void _showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Foto Profil',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: _lightPinkBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.photo_library_rounded,
                      color: _primaryPink,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    'Pilih dari Galeri HP',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  subtitle: Text(
                    'Pilih foto baru dari galeri perangkat',
                    style: GoogleFonts.poppins(fontSize: 11.5, color: _textGrey),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImageFromGallery();
                  },
                ),
                if (_user.photoUrl != null && _user.photoUrl!.isNotEmpty) ...[
                  const Divider(color: _lightPinkBg, height: 1),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.redAccent,
                        size: 22,
                      ),
                    ),
                    title: Text(
                      'Hapus Foto Profil',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.redAccent,
                      ),
                    ),
                    subtitle: Text(
                      'Kembalikan avatar ke inisial nama',
                      style: GoogleFonts.poppins(fontSize: 11.5, color: _textGrey),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      _deletePhoto();
                    },
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return;

      setState(() {
        _isUploadingPhoto = true;
      });

      final file = File(image.path);
      String? downloadUrl;

      // Upload permanen ke Firebase Storage
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null && Firebase.apps.isNotEmpty) {
        try {
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('profile_photos/${fbUser.uid}.jpg');

          final uploadTask = storageRef.putFile(
            file,
            SettableMetadata(contentType: 'image/jpeg'),
          );
          final snapshot = await uploadTask;
          downloadUrl = await snapshot.ref.getDownloadURL();
        } catch (e) {
          debugPrint('[ProfilScreen] Gagal upload ke Firebase Storage: $e');
        }
      }

      final finalPhotoUrl = downloadUrl ?? image.path;

      // 1. Simpan ke PreferenceService & SharedPreferences & Firestore
      await PreferenceService.instance.updatePhoto(finalPhotoUrl);

      // 2. Update photoURL di Firebase Auth
      try {
        if (fbUser != null && downloadUrl != null) {
          await fbUser.updatePhotoURL(downloadUrl);
        }
      } catch (_) {}

      // 3. Sinkronisasi avatar di komunitas Firestore (posts & comments)
      if (fbUser != null && downloadUrl != null) {
        CommunityFirestoreService.updateUserAvatarInCommunity(
            fbUser.uid, downloadUrl);
      }

      if (!mounted) return;
      setState(() {
        _isUploadingPhoto = false;
        _hasPhotoError = false;
        _user = PreferenceService.instance.currentUser;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Foto profil berhasil diperbarui',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: _primaryPink,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1600),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isUploadingPhoto = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memilih foto: $e',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _deletePhoto() async {
    final fbUser = FirebaseAuth.instance.currentUser;
    await PreferenceService.instance.deletePhoto();
    try {
      if (fbUser != null) {
        await fbUser.updatePhotoURL(null);
        await FirebaseFirestore.instance
            .collection('users')
            .doc(fbUser.uid)
            .update({
          'photoUrl': FieldValue.delete(),
          'avatarUrl': FieldValue.delete(),
        });
        CommunityFirestoreService.updateUserAvatarInCommunity(fbUser.uid, '');
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _hasPhotoError = false;
      _user = PreferenceService.instance.currentUser;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Foto profil telah dihapus',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
        ),
        backgroundColor: _primaryPink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1600),
      ),
    );
  }

  // ─── MODAL KONFIRMASI LOGOUT ───────────────────────────────────────────────

      Future<void> _showLogoutDialog() async {
    if (!mounted) return;

    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Keluar Akun',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: _primaryPink,
          ),
        ),
        content: Text(
          'Apakah kamu yakin ingin keluar dari akun ini?',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(color: Colors.grey[700]),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Keluar',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: _primaryPink,
              ),
            ),
          ),
        ],
      ),
    );

    if (yakin != true || !mounted) return;

    try {
      await AuthService.logout();
    } catch (_) {}
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MasukScreen()),
      (route) => false,
    );
  }

  // ─── BUILD UTAMA ───────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;
    final hScale = (screenHeight / 800.0).clamp(0.9, 1.15);

    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      bottomNavigationBar:
          widget.showBottomNav ? _buildStandaloneBottomNav() : null,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          // 1. Gelombang Dekorasi Atas (Soft Pink Wave, gradasi halus menyatu tanpa terpotong tajam)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: buildSoftBlobWidget(
              width: screenWidth,
              height: screenHeight * (_isAdmin ? 0.25 : 0.16),
              painter: _isAdmin
                  ? const BerandaTopBlobPainter()
                  : const AuthTopBlobPainter(),
            ),
          ),

          // 2. Gelombang / Gradasi Dekorasi Bawah (Mentok ke tepi paling bawah di belakang navbar, lebar penuh kiri-kanan)
          Positioned(
            bottom: -80,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: _isAdmin
                  ? Container(
                      width: screenWidth,
                      height: screenHeight * 0.30,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Color(0xFFFFD9E0),
                            Color(0xFFFFF1F4),
                            Color(0x00FFF1F4),
                          ],
                          stops: [0.0, 0.45, 1.0],
                        ),
                      ),
                    )
                  : buildSoftBlobWidget(
                      width: screenWidth,
                      height: screenHeight * 0.18,
                      painter: const AuthBottomBlobPainter(),
                    ),
            ),
          ),

          // 3. Dekorasi Doodle Hati di Kanan Layar (diperkecil ~22% dan digeser naik agar memberi jarak jelas dari cincin avatar)
          if (_isAdmin)
            Positioned(
              top: 68 * hScale,
              right: 0,
              width: 125,
              child: IgnorePointer(
                child: Image.asset(
                  'assets/images/dekor_hati_garis.png',
                  width: 125,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerRight,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/images/dekor_hati_garis.png.png',
                    width: 125,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerRight,
                    errorBuilder: (ctx, err, stack) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),

          // 4. Konten Utama Scrollable
          _isAdmin ? _buildAdminProfileContent() : _buildUserProfileContent(),
        ],
      ),
    );
  }

  // ─── WIDGET: KONTEN PROFIL ADMIN (SESUAI DESAIN & SCREENSHOT) ───────────────

  Widget _buildAdminProfileContent() {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          children: [
            // Header Judul "Profil Admin" (rata kiri, konsisten dengan Beranda)
            _buildAdminHeaderTitle(),

            const SizedBox(height: 18),

            // Foto Profil Lingkaran dengan Aksi Ganti Foto & Dekorasi Hati
            _buildAdminAvatarSection(),

            const SizedBox(height: 12),

            // Nama Admin
            Text(
              _adminName,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _primaryPink,
              ),
            ),

            const SizedBox(height: 20),

            // Card 1: Informasi Akun (Nama, Email dinamis Firebase Auth, Peran)
            _buildAdminAccountInfoCard(),

            const SizedBox(height: 16),

            // Card 2: Pengaturan Akun (Ubah Kata Sandi, Keluar)
            _buildAdminAccountSettingsCard(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminHeaderTitle() {
    return Center(
      child: Text(
        'Profil Admin',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: _primaryPink,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildAdminAvatarSection() {
    final photoUrl = _adminPhotoUrl?.trim() ?? '';

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Lingkaran Foto Besar dengan Border Pink Muda (diameter 108dp)
          GestureDetector(
            onTap: _showAdminPhotoSourceDialog,
            child: Container(
              padding: const EdgeInsets.all(4.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _borderColor,
                  width: 3.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _primaryPink.withValues(alpha: 0.12),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: SizedBox(
                width: 108,
                height: 108,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipOval(
                      child: photoUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: photoUrl,
                              width: 108,
                              height: 108,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Stack(
                                fit: StackFit.expand,
                                alignment: Alignment.center,
                                children: [
                                  _buildAdminDefaultAvatar(),
                                  const Center(
                                    child: SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation<Color>(_primaryPink),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              errorWidget: (context, url, error) => _buildAdminDefaultAvatar(),
                            )
                          : _buildAdminDefaultAvatar(),
                    ),

                    // Overlay Loading Indicator saat Upload
                    if (_isUploadingPhoto)
                      Container(
                        decoration: const BoxDecoration(
                          color: Colors.black45,
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: SizedBox(
                            width: 32,
                            height: 32,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Tombol Kamera / Edit Foto di Sisi Kanan Bawah
          Positioned(
            bottom: 2,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _showAdminPhotoSourceDialog,
                customBorder: const CircleBorder(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _primaryPink,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: _primaryPink.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminDefaultAvatar() {
    final initials = _getInitials(_adminName);
    return Container(
      width: 108,
      height: 108,
      color: _lightPinkBg,
      alignment: Alignment.center,
      child: initials.isNotEmpty
          ? Text(
              initials,
              style: GoogleFonts.poppins(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: _primaryPink,
                height: 1.0,
              ),
            )
          : const Icon(
              Icons.person_rounded,
              color: _primaryPink,
              size: 54,
            ),
    );
  }

  Widget _buildAdminAccountInfoCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Informasi Akun',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                  ),
                ),
                // Tombol ikon edit kecil di pojok kanan atas kartu Informasi Akun
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _showEditAdminProfileDialog,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: _iconCircleBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: _primaryPink,
                        size: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Baris 1: Nama
            _buildAdminInfoRow(
              icon: Icons.person_rounded,
              label: 'Nama',
              value: _adminName,
            ),

            const Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 2: Email (dinamis dari Firebase Auth)
            _buildAdminInfoRow(
              icon: Icons.email_rounded,
              label: 'Email',
              value: _currentAdminEmail,
            ),

            const Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 3: Peran (dinamis dari Firestore)
            _buildAdminInfoRow(
              icon: Icons.admin_panel_settings_outlined,
              label: 'Peran',
              value: _adminRole,
            ),
          ],
        ),
      ),
    );
  }

  void _showEditAdminProfileDialog() {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: _adminName);
    final emailController = TextEditingController(text: _currentAdminEmail);
    String selectedRole = _adminRole;
    bool isSaving = false;

    final availableRoles = {'Administrator', 'Petugas', _adminRole}.toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (bSheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final bottomInset = MediaQuery.of(ctx).viewInsets.bottom;
            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 18,
                  bottom: bottomInset + 20,
                ),
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Edit Informasi Akun',
                        style: GoogleFonts.poppins(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: _primaryPink,
                        ),
                      ),
                      Text(
                        'Perbarui nama, email, dan peran akun admin Anda.',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: _textGrey,
                        ),
                      ),
                      const SizedBox(height: 18),

                      // 1. Kolom Nama
                      Text(
                        'Nama',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: nameController,
                        style: GoogleFonts.poppins(fontSize: 13.5, color: Colors.black87),
                        decoration: InputDecoration(
                          hintText: 'Nama lengkap admin',
                          hintStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
                          prefixIcon: const Icon(Icons.person_rounded, color: _primaryPink, size: 20),
                          filled: true,
                          fillColor: _iconCircleBg,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                            borderSide: const BorderSide(color: _primaryPink, width: 1.5),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // 2. Kolom Email
                      Text(
                        'Email',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: GoogleFonts.poppins(fontSize: 13.5, color: Colors.black87),
                        decoration: InputDecoration(
                          hintText: 'Email admin',
                          hintStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
                          prefixIcon: const Icon(Icons.email_rounded, color: _primaryPink, size: 20),
                          filled: true,
                          fillColor: _iconCircleBg,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                            borderSide: const BorderSide(color: _primaryPink, width: 1.5),
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Email tidak boleh kosong';
                          }
                          final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                          if (!emailRegex.hasMatch(val.trim())) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // 3. Kolom Peran
                      Text(
                        'Peran',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: selectedRole,
                        items: availableRoles.map((role) {
                          return DropdownMenuItem<String>(
                            value: role,
                            child: Text(
                              role,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() {
                              selectedRole = val;
                            });
                          }
                        },
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.badge_rounded, color: _primaryPink, size: 20),
                          filled: true,
                          fillColor: _iconCircleBg,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                            borderSide: const BorderSide(color: _primaryPink, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Tombol Aksi: Batal & Simpan
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                side: const BorderSide(color: _borderColor, width: 1.2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: isSaving ? null : () => Navigator.pop(bSheetCtx),
                              child: Text(
                                'Batal',
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: _textGrey,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryPink,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: isSaving
                                  ? null
                                  : () async {
                                      if (!formKey.currentState!.validate()) {
                                        return;
                                      }

                                      final newName = nameController.text.trim();
                                      final newEmail = emailController.text.trim();
                                      final newRole = selectedRole;

                                      // Jika tidak ada perubahan, tutup dialog tanpa menulis ke Firebase
                                      if (newName == _adminName &&
                                          newEmail.toLowerCase() == _currentAdminEmail.toLowerCase() &&
                                          newRole == _adminRole) {
                                        Navigator.pop(bSheetCtx);
                                        return;
                                      }

                                      setModalState(() {
                                        isSaving = true;
                                      });

                                      try {
                                        await _saveAdminProfileChanges(
                                          newName: newName,
                                          newEmail: newEmail,
                                          newRole: newRole,
                                          onCloseDialog: () {
                                            Navigator.pop(bSheetCtx);
                                          },
                                        );
                                      } catch (err) {
                                        setModalState(() {
                                          isSaving = false;
                                        });
                                        if (mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Gagal memperbarui profil: $err',
                                                style: GoogleFonts.poppins(color: Colors.white, fontSize: 12.5),
                                              ),
                                              backgroundColor: Colors.redAccent,
                                              behavior: SnackBarBehavior.floating,
                                            ),
                                          );
                                        }
                                      }
                                    },
                              child: isSaving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    )
                                  : Text(
                                      'Simpan',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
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
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveAdminProfileChanges({
    required String newName,
    required String newEmail,
    required String newRole,
    required VoidCallback onCloseDialog,
  }) async {
    final fbUser = FirebaseAuth.instance.currentUser;
    if (fbUser == null) {
      throw 'Pengguna tidak ditemukan. Silakan masuk kembali.';
    }
    final uid = fbUser.uid;
    if (uid.isEmpty) {
      throw 'Pengguna tidak valid. Silakan masuk kembali.';
    }

    final currentEmail = fbUser.email ?? _currentAdminEmail;
    final emailChanged = newEmail.toLowerCase() != currentEmail.toLowerCase();
    bool emailVerificationSent = false;

    // 1. Tangani update email jika berubah
    if (emailChanged) {
      try {
        await fbUser.verifyBeforeUpdateEmail(newEmail);
        emailVerificationSent = true;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'requires-recent-login') {
          // Minta password untuk reauthenticate
          final password = await _showPasswordPromptDialog();
          if (password == null || password.isEmpty) {
            throw 'Perubahan email dibatalkan: verifikasi kata sandi diperlukan.';
          }

          final cred = EmailAuthProvider.credential(
            email: currentEmail,
            password: password,
          );
          await fbUser.reauthenticateWithCredential(cred);

          // Ulangi update email setelah reauthenticate berhasil
          await fbUser.verifyBeforeUpdateEmail(newEmail);
          emailVerificationSent = true;
        } else if (e.code == 'email-already-in-use') {
          throw 'Email sudah digunakan oleh akun lain.';
        } else if (e.code == 'invalid-email') {
          throw 'Format email tidak valid.';
        } else {
          throw e.message ?? 'Gagal memperbarui email.';
        }
      }
    }

    // 2. Simpan nama dan peran ke dokumen admin di Firestore
    final nameParts = newName.split(' ');
    final firstName = nameParts.first;
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    final roleValue = (newRole.toLowerCase() == 'administrator' ||
            newRole.toLowerCase() == 'admin' ||
            newRole.toLowerCase() == 'petugas')
        ? 'admin'
        : 'user';

    final updateData = <String, dynamic>{
      'nama': newName,
      'name': newName,
      'fullName': newName,
      'firstName': firstName,
      'lastName': lastName,
      'peran': newRole,
      'role': roleValue,
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (emailChanged) {
      updateData['email'] = newEmail;
    }

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .set(updateData, SetOptions(merge: true));

    // 3. Perbarui displayName di FirebaseAuth untuk nama
    try {
      await fbUser.updateDisplayName(newName);
    } catch (e) {
      debugPrint('[ProfilAdmin] Gagal update displayName di auth: $e');
    }

    // 4. Update preferensi lokal
    try {
      PreferenceService.instance.updateUser(
        _user.copyWith(
          firstName: firstName,
          lastName: lastName,
          email: emailChanged ? newEmail : _user.email,
          role: roleValue,
        ),
      );
    } catch (e) {
      debugPrint('[ProfilAdmin] Gagal update PreferenceService: $e');
    }

    // 5. Perbarui state lokal halaman langsung tanpa perlu keluar-masuk halaman
    if (mounted) {
      setState(() {
        _adminCustomName = newName;
        _adminCustomRole = newRole;
      });
    }

    // Tutup dialog
    onCloseDialog();

    // 6. Beri tahu admin lewat SnackBar
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (emailVerificationSent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Profil diperbarui. Tautan verifikasi telah dikirim ke $newEmail. Silakan klik tautan untuk menyelesaikan perubahan email.',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 12.5),
          ),
          backgroundColor: _primaryPink,
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Profil berhasil diperbarui',
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: _primaryPink,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<String?> _showPasswordPromptDialog() async {
    final passwordController = TextEditingController();
    bool obscure = true;

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Konfirmasi Kata Sandi',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _primaryPink,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Demi keamanan, masukkan kata sandi saat ini untuk melanjutkan perubahan email akun:',
                    style: GoogleFonts.poppins(fontSize: 12, color: _textGrey),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: passwordController,
                    obscureText: obscure,
                    autofocus: true,
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Kata sandi akun admin',
                      hintStyle: GoogleFonts.poppins(fontSize: 12.5, color: Colors.grey),
                      prefixIcon: const Icon(Icons.lock_rounded, color: _primaryPink, size: 20),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscure ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey,
                          size: 20,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            obscure = !obscure;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: _iconCircleBg,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                        borderSide: const BorderSide(color: _primaryPink, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dCtx, null),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.poppins(
                      color: _textGrey,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryPink,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onPressed: () {
                    final pwd = passwordController.text.trim();
                    if (pwd.isNotEmpty) {
                      Navigator.pop(dCtx, pwd);
                    }
                  },
                  child: Text(
                    'Konfirmasi',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildAdminInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: _iconCircleBg,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: _primaryPink,
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: _textGrey,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAdminAccountSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengaturan Akun',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: _primaryPink,
              ),
            ),
            const SizedBox(height: 12),

            // Item 1: Ubah Kata Sandi
            _buildAdminSettingsItem(
              icon: Icons.lock_outline_rounded,
              title: 'Ubah Kata Sandi',
              subtitle: 'Ganti kata sandi Anda',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivasiKeamananScreen(),
                  ),
                );
              },
            ),

            const Divider(color: _lightPinkBg, height: 16, thickness: 1),

            // Item 2: Keluar
            _buildAdminSettingsItem(
              icon: Icons.logout_rounded,
              title: 'Keluar',
              subtitle: 'Keluar dari akun admin',
              onTap: _showLogoutDialog,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: _iconCircleBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: _primaryPink,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: _textGrey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ─── WIDGET: KONTEN PROFIL PENGGUNA BIASA ───────────────────────────────────

  Widget _buildUserProfileContent() {
    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 12),

            // Header Judul "Profil Saya"
            _buildHeaderTitle(),

            const SizedBox(height: 18),

            // Foto Profil dengan Border Melingkar, Tombol Kamera, & Ikon Hati
            _buildProfileAvatarSection(),

            const SizedBox(height: 12),

            // Nama Pengguna
            Text(
              _displayName,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _primaryPink,
              ),
            ),

            const SizedBox(height: 24),

            // Card 1: Informasi Akun
            _buildAccountInfoCard(),

            const SizedBox(height: 20),

            // Card 2: Pengaturan Akun
            _buildAccountSettingsCard(),

            const SizedBox(height: 28),

            // Tombol Keluar Akun (Besar, Pink Tua)
            _buildLogoutButton(),

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  // ─── WIDGET: HEADER JUDUL ──────────────────────────────────────────────────

  Widget _buildHeaderTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Tombol Kembali (jika ada callback atau dapat di-pop)
        if (widget.onTabSelected != null || Navigator.canPop(context))
          IconButton(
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
            onPressed: () {
              if (widget.onTabSelected != null) {
                widget.onTabSelected!(0); // Balik ke tab Beranda
              } else {
                Navigator.maybePop(context);
              }
            },
          )
        else
          const SizedBox(width: 40),

        // Judul Besar "Profil Saya"
        Text(
          'Profil Saya',
          style: GoogleFonts.poppins(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: _primaryPink,
            letterSpacing: 0.3,
          ),
        ),

        // Spacer seimbang di sisi kanan
        const SizedBox(width: 40),
      ],
    );
  }

  // ─── WIDGET: FOTO PROFIL SECTION ───────────────────────────────────────────

  Widget _buildProfileAvatarSection() {
    final rawPhoto = _user.photoUrl?.trim() ?? '';
    final photo = rawPhoto.contains('carmenita_lestari') ? '' : rawPhoto;
    ImageProvider? imageProvider;

    if (photo.isNotEmpty && !_hasPhotoError) {
      if (photo.startsWith('http://') || photo.startsWith('https://')) {
        imageProvider = NetworkImage(photo);
      } else if (photo.startsWith('assets/')) {
        imageProvider = AssetImage(photo);
      } else {
        final file = File(photo);
        if (file.existsSync()) {
          imageProvider = FileImage(file);
        } else {
          imageProvider = AssetImage(photo);
        }
      }
    }

    final bool hasValidImage = imageProvider != null && !_hasPhotoError;

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Lingkaran Foto Besar dengan Border Pink Muda
          Container(
            padding: const EdgeInsets.all(4.5), // Jarak border ke foto
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: _borderColor,
                width: 3.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: _primaryPink.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 54,
              backgroundColor: _lightPinkBg,
              backgroundImage: hasValidImage ? imageProvider : null,
              onBackgroundImageError: hasValidImage
                  ? (_, _) {
                      if (mounted) {
                        setState(() {
                          _hasPhotoError = true;
                        });
                      }
                    }
                  : null,
              child: !hasValidImage
                  ? Text(
                      _user.initials,
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: _primaryPink,
                      ),
                    )
                  : null,
            ),
          ),

          // Elemen Dekoratif Hati di Sisi Kiri Atas Avatar
          Positioned(
            top: -2,
            left: -4,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _borderColor, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: _primaryPink.withValues(alpha: 0.15),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: _primaryPink,
                size: 16,
              ),
            ),
          ),

          // Tombol Kamera / Edit Foto di Sisi Kanan Bawah
          Positioned(
            bottom: 2,
            right: 0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _showPhotoOptions,
                customBorder: const CircleBorder(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _primaryPink,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: _primaryPink.withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── WIDGET: CARD INFORMASI AKUN ───────────────────────────────────────────

  Widget _buildAccountInfoCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Judul Card & Tombol Edit
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Informasi Akun',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _primaryPink,
                  ),
                ),
                InkWell(
                  onTap: () async {
                    final updatedUser = await Navigator.push<UserModel>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditProfilScreen(user: _user),
                      ),
                    );
                    if (updatedUser != null && mounted) {
                      setState(() {
                        _user = updatedUser;
                      });
                    }
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _lightPinkBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: _primaryPink,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Edit',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _primaryPink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Banner peringatan jika identitas belum lengkap (pengingat tanpa tombol Lengkapi)
            if (!_user.isIdentitasLengkap) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: const Color(0xFFF4C6D0), width: 1.2),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: _primaryPink,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Lengkapi informasi pribadi terlebih dahulu',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _primaryPink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Baris 1: Nama Pengguna
            _buildInfoRow(
              icon: Icons.person_outline_rounded,
              label: 'Nama Lengkap',
              value: _user.fullName,
            ),

            Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 2: NIK
            _buildInfoRow(
              icon: Icons.badge_outlined,
              label: 'NIK',
              value: _user.nik,
            ),

            Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 3: Tanggal Lahir
            _buildInfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Tanggal Lahir',
              value: _user.tanggalLahir != null
                  ? _formatTanggalDisplay(_user.tanggalLahir!)
                  : null,
            ),

            Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 4: Jenis Kelamin
            _buildInfoRow(
              icon: Icons.wc_rounded,
              label: 'Jenis Kelamin',
              value: _user.jenisKelamin,
            ),

            Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 5: Alamat
            _buildInfoRow(
              icon: Icons.home_outlined,
              label: 'Alamat',
              value: _user.alamat,
            ),

            Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 6: Email Pengguna
            _buildInfoRow(
              icon: Icons.mail_outline_rounded,
              label: 'Email',
              value: _user.email,
            ),

            Divider(color: _lightPinkBg, height: 18, thickness: 1),

            // Baris 7: Nomor Handphone
            _buildInfoRow(
              icon: Icons.phone_outlined,
              label: 'Nomor Handphone',
              value: _user.phoneNumber,
            ),
          ],
        ),
      ),
    );
  }

  String _formatTanggalDisplay(DateTime dt) {
    const bulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final d = dt.day.toString().padLeft(2, '0');
    final m = bulan[dt.month - 1];
    return '$d $m ${dt.year}';
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String? value,
  }) {
    final bool isEmpty = value == null || value.trim().isEmpty;
    final String displayValue = isEmpty ? '-' : value.trim();

    final content = Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: _iconCircleBg,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: _primaryPink,
            size: 20,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: _textGrey,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                displayValue,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: isEmpty ? FontWeight.normal : FontWeight.w600,
                  color: isEmpty ? Colors.grey.shade400 : Colors.black87,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (isEmpty)
          Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: Colors.grey.shade400,
          ),
      ],
    );

    if (isEmpty) {
      return InkWell(
        onTap: () async {
          final updatedUser = await Navigator.push<UserModel>(
            context,
            MaterialPageRoute(
              builder: (_) => EditProfilScreen(user: _user),
            ),
          );
          if (updatedUser != null && mounted) {
            setState(() {
              _user = updatedUser;
            });
          }
        },
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: content,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: content,
    );
  }

  // ─── WIDGET: CARD PENGATURAN AKUN ──────────────────────────────────────────

  Widget _buildAccountSettingsCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengaturan Akun',
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: _primaryPink,
              ),
            ),
            const SizedBox(height: 12),

            // Item A: Notifikasi
            _buildSettingsItem(
              icon: Icons.notifications_none_rounded,
              title: 'Notifikasi',
              subtitle: 'Kelola pemberitahuan aplikasi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PengaturanNotifikasiScreen(),
                  ),
                );
              },
            ),

            Divider(color: _lightPinkBg, height: 16, thickness: 1),

            // Item B: Privasi dan Keamanan
            _buildSettingsItem(
              icon: Icons.lock_outline_rounded,
              title: 'Privasi dan Keamanan',
              subtitle: 'Atur keamanan akun Anda',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivasiKeamananScreen(),
                  ),
                );
              },
            ),

            Divider(color: _lightPinkBg, height: 16, thickness: 1),

            // Item C: Syarat & Ketentuan
            _buildSettingsItem(
              icon: Icons.description_outlined,
              title: 'Syarat & Ketentuan',
              subtitle: 'Ketentuan dan panduan penggunaan aplikasi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SyaratKetentuanScreen(),
                  ),
                );
              },
            ),

            Divider(color: _lightPinkBg, height: 16, thickness: 1),

            // Item D: Kebijakan Privasi
            _buildSettingsItem(
              icon: Icons.shield_outlined,
              title: 'Kebijakan Privasi',
              subtitle: 'Kenali pengelolaan dan perlindungan data Anda',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const KebijakanPrivasiScreen(),
                  ),
                );
              },
            ),

            Divider(color: _lightPinkBg, height: 16, thickness: 1),

            // Item E: Bantuan
            _buildSettingsItem(
              icon: Icons.help_outline_rounded,
              title: 'Bantuan',
              subtitle: 'Temukan bantuan dan solusi',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BantuanScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: _iconCircleBg,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: _primaryPink,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: _textGrey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ─── WIDGET: TOMBOL KELUAR AKUN ───────────────────────────────────────────

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _showLogoutDialog,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryPink,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: _primaryPink.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        child: Text(
          'Keluar Akun',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }

  // ─── WIDGET: STANDALONE BOTTOM NAV ─────────────────────────────────────────

  Widget _buildStandaloneBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
        border: const Border(
          top: BorderSide(
            color: _borderColor,
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(
              index: 0,
              label: 'Beranda',
              icon: Icons.home_rounded,
              isActive: false,
            ),
            _buildNavItem(
              index: 1,
              label: 'Skrining',
              icon: Icons.edit_note_rounded,
              isActive: false,
            ),
            _buildNavItem(
              index: 2,
              label: 'Profil',
              icon: Icons.person_rounded,
              isActive: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
    required bool isActive,
  }) {
    return InkWell(
      onTap: () {
        if (widget.onTabSelected != null) {
          widget.onTabSelected!(index);
        } else if (index != 2) {
          Navigator.maybePop(context);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? _lightPinkBg : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? _primaryPink : Colors.grey,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? _primaryPink : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
