import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/post_provider.dart';
import '../services/community_firestore_service.dart';
import '../widgets/app_avatar.dart';
import '../widgets/artikel_common.dart';

/// Halaman Buat Cerita / Postingan Baru — Redesign Selaras dengan Skrining, Artikel & Komunitas
class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isPostButtonEnabled = false;
  bool _isSubmitting = false;
  bool _isPickingImage = false;
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;

  @override
  void initState() {
    super.initState();
    _textController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = _textController.text.trim().isNotEmpty;
    if (hasText != _isPostButtonEnabled) {
      setState(() {
        _isPostButtonEnabled = hasText;
      });
    }
  }

  @override
  void dispose() {
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<bool> _confirmExit() async {
    if ((_textController.text.trim().isEmpty && _selectedImage == null) ||
        _isSubmitting) {
      return true;
    }

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        title: Text(
          'Batalkan Cerita?',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: ArtikelColors.textTitle,
          ),
        ),
        content: Text(
          'Cerita yang kamu tulis belum dibagikan. Yakin ingin keluar?',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: ArtikelColors.textBody,
            height: 1.5,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'Lanjut Menulis',
              style: GoogleFonts.poppins(
                color: ArtikelColors.textMuted,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: ArtikelColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Buang',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );

    return shouldExit ?? false;
  }

  Future<void> _onBackPressed() async {
    if (_isSubmitting) return;
    final canLeave = await _confirmExit();
    if (canLeave && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _pickImage() async {
    if (_isSubmitting || _isPickingImage) return;
    setState(() => _isPickingImage = true);

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1600,
      );
      if (picked == null || !mounted) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      if (bytes.length > CommunityFirestoreService.maxPostImageBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Ukuran foto melebihi batas 5 MB. Silakan pilih foto lain.',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
        return;
      }

      setState(() {
        _selectedImage = picked;
        _selectedImageBytes = bytes;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memilih foto dari galeri. Pastikan izin galeri aktif.',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _removeSelectedImage() {
    if (_isSubmitting) return;
    setState(() {
      _selectedImage = null;
      _selectedImageBytes = null;
    });
  }

  Future<void> _submitPost() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final postProvider = context.read<PostProvider>();
      final modResult = await postProvider.addPost(
        text,
        imageFile: _selectedImage,
      );

      if (!mounted) return;

      if (modResult.isBlocked) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            backgroundColor: Colors.white,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFFD97706),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Postingan Ditahan',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: ArtikelColors.textTitle,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              'Cerita yang Anda tulis mengandung ${modResult.category == 'promosi' ? 'promosi/kontak' : 'kata'} yang perlu ditinjau terlebih dahulu oleh tim admin demi kenyamanan bersama di Komunitas B-Care.\n\nPostingan ini ditahan sementara dan akan tetap muncul di daftar cerita Anda dengan penanda menunggu tinjauan.',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: ArtikelColors.textBody,
                height: 1.5,
              ),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ArtikelColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'Saya Mengerti',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
        );

        if (!mounted) return;
        Navigator.pop(context);
        return;
      }

      if (modResult.isReview) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.hourglass_top_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Postinganmu tayang dan sedang ditinjau admin.',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF4B5563),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
        Navigator.pop(context);
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.favorite_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Cerita Anda berhasil dibagikan! ❤️🎗️',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: ArtikelColors.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      final cleanError = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memposting: $cleanError',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final postProvider = context.watch<PostProvider>();
    final currentUser = postProvider.currentUser;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final canLeave = await _confirmExit();
        if (canLeave && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // 1. Background Pink Blob di pojok kiri atas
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
                  // Tombol Kembali Bulat Solid #F0708F (40px)
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 4),
                    child: ArtikelBackButton(onPressed: _onBackPressed),
                  ),

                  // Area Scrollable Konten
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Judul Besar & Subjudul
                          Text(
                            'Bagikan Ceritamu',
                            style: GoogleFonts.poppins(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: ArtikelColors.primary,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Ceritakan pengalamanmu, kamu tidak sendirian. 💕',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: ArtikelColors.textBody,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Kartu Penulis
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: ArtikelColors.accent.withValues(alpha: 0.6),
                                    width: 1.5,
                                  ),
                                ),
                                child: AppAvatar(
                                  user: currentUser,
                                  radius: 20,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      currentUser.name.isNotEmpty
                                          ? currentUser.name
                                          : 'Anggota B-Care',
                                      style: GoogleFonts.poppins(
                                        color: ArtikelColors.textTitle,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14.5,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 3),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: ArtikelColors.tint,
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Image.asset(
                                            'assets/images/pita_pink.png',
                                            width: 11,
                                            height: 11,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, _, _) => const Text(
                                              '🎗️',
                                              style: TextStyle(fontSize: 10),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'B-Care',
                                            style: GoogleFonts.poppins(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: ArtikelColors.primary,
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

                          const SizedBox(height: 18),

                          // Kolom Isi Cerita (Card putih radius 20, border #F0D9DE, shadow lembut)
                          AnimatedBuilder(
                            animation: _focusNode,
                            builder: (context, _) {
                              final isFocused = _focusNode.hasFocus;
                              return Container(
                                constraints: const BoxConstraints(minHeight: 180),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isFocused
                                        ? ArtikelColors.primarySoft
                                        : ArtikelColors.border,
                                    width: isFocused ? 1.6 : 1.2,
                                  ),
                                  boxShadow: ArtikelColors.subtleCardShadow,
                                ),
                                child: TextField(
                                  controller: _textController,
                                  focusNode: _focusNode,
                                  autofocus: true,
                                  maxLines: null,
                                  minLines: 7,
                                  enabled: !_isSubmitting,
                                  textAlignVertical: TextAlignVertical.top,
                                  style: GoogleFonts.poppins(
                                    color: ArtikelColors.textBody,
                                    fontSize: 14.5,
                                    height: 1.6,
                                  ),
                                  decoration: InputDecoration(
                                    hintText:
                                        'Tulis ceritamu di sini...\n\nBagikan pengalaman, rasa syukur, atau kata semangat untuk sesama...',
                                    hintStyle: GoogleFonts.poppins(
                                      color: ArtikelColors.textMuted,
                                      fontSize: 14.5,
                                      height: 1.6,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.all(18),
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 10),

                          // Baris ikon lampiran foto gaya Threads
                          Row(
                            children: [
                              InkWell(
                                onTap: (_isSubmitting || _isPickingImage)
                                    ? null
                                    : _pickImage,
                                borderRadius: BorderRadius.circular(10),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  child: Icon(
                                    Icons.image_outlined,
                                    size: 22,
                                    color: (_isSubmitting || _isPickingImage)
                                        ? ArtikelColors.textMuted
                                        : ArtikelColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          if (_selectedImageBytes != null) ...[
                            const SizedBox(height: 10),
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxHeight: 180,
                                      minWidth: double.infinity,
                                    ),
                                    child: Image.memory(
                                      _selectedImageBytes!,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: GestureDetector(
                                    onTap: _isSubmitting ? null : _removeSelectedImage,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.6),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.close_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: 16),

                          // Panduan Komunitas Card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              color: ArtikelColors.disclaimerBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: ArtikelColors.border,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(5),
                                      decoration: const BoxDecoration(
                                        color: ArtikelColors.tint,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.favorite_rounded,
                                        size: 13,
                                        color: ArtikelColors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Ruang Aman untuk Berbagi',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: ArtikelColors.textTitle,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                _buildGuideItem(
                                  'Saling menghormati dan mendukung sesama pejuang & penyintas.',
                                ),
                                _buildGuideItem(
                                  'Hindari promosi, iklan obat komersial, atau membagikan kontak pribadi.',
                                ),
                                _buildGuideItem(
                                  'Berbagi pengalaman positif yang menyemangati.',
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                        ],
                      ),
                    ),
                  ),

                  // ── Bottom Fixed Section (Tombol Bagikan + Teks Bantuan) ──
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Tombol Utama Pill Lebar "Bagikan" (tinggi 54, radius 999)
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: (_isPostButtonEnabled && !_isSubmitting)
                                ? _submitPost
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArtikelColors.primary,
                              disabledBackgroundColor:
                                  ArtikelColors.primary.withValues(alpha: 0.35),
                              foregroundColor: Colors.white,
                              disabledForegroundColor:
                                  Colors.white.withValues(alpha: 0.7),
                              elevation: (_isPostButtonEnabled && !_isSubmitting) ? 4 : 0,
                              shadowColor: ArtikelColors.primary.withValues(alpha: 0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.send_rounded,
                                        size: 19,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Bagikan',
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Teks Bantuan Kecil
                        Text(
                          'Ceritamu akan tampil di Komunitas B-Care. Jaga kesopanan dan privasi ya.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: ArtikelColors.textMuted,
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
    );
  }

  Widget _buildGuideItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: ArtikelColors.primarySoft,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: ArtikelColors.textBody,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
