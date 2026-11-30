import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/artikel_model.dart';
import '../services/artikel_service.dart';
import 'artikel_pratinjau_screen.dart';

/// Halaman Form Tambah & Edit Artikel di sisi Petugas (Admin)
class ArtikelFormScreen extends StatefulWidget {
  final ArtikelModel? artikel;

  const ArtikelFormScreen({
    super.key,
    this.artikel,
  });

  @override
  State<ArtikelFormScreen> createState() => _ArtikelFormScreenState();
}

class _ArtikelFormScreenState extends State<ArtikelFormScreen> {
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _darkerPink = Color(0xFFC73E58);
  static const Color _cardBorderColor = Color(0xFFF0E4E6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  late final TextEditingController _judulController;
  late final TextEditingController _kategoriController;
  late final TextEditingController _tanggalController;
  late final TextEditingController _waktuBacaController;
  late final TextEditingController _isiController;
  late final TextEditingController _penulisController;
  late final TextEditingController _ditinjauController;

  String? _gambarPath;
  bool _gambarDariFile = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final a = widget.artikel;

    _judulController = TextEditingController(text: a?.judul ?? '');
    _kategoriController =
        TextEditingController(text: a?.kategori ?? 'Artikel Ilmiah Populer');

    final nowStr = DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now());
    _tanggalController = TextEditingController(text: a?.tanggal ?? nowStr);

    // Format waktu baca default 4 menit baca jika belum ada
    String initialWaktuBaca = a?.waktuBaca ?? '4 menit baca';
    if (initialWaktuBaca.contains('WIB')) {
      initialWaktuBaca = '4 menit baca';
    }
    _waktuBacaController = TextEditingController(text: initialWaktuBaca);
    _isiController = TextEditingController(text: a?.isiKonten ?? '');
    _penulisController =
        TextEditingController(text: a?.penulis ?? 'Petugas B-Care');
    _ditinjauController = TextEditingController(text: a?.ditinjauOleh ?? '');

    _gambarPath = a?.gambar;
    _gambarDariFile = a?.gambarDariFile ?? false;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _kategoriController.dispose();
    _tanggalController.dispose();
    _waktuBacaController.dispose();
    _isiController.dispose();
    _penulisController.dispose();
    _ditinjauController.dispose();
    super.dispose();
  }

  /// Memilih gambar dari galeri
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _gambarPath = image.path;
          _gambarDariFile = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih gambar: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// Memilih tanggal via showDatePicker
  Future<void> _selectDate() async {
    DateTime initial = DateTime.now();
    try {
      initial = DateFormat('dd MMMM yyyy', 'id_ID')
          .parse(_tanggalController.text.trim());
    } catch (_) {}

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: _primaryPink,
              onPrimary: Colors.white,
              onSurface: _textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _tanggalController.text =
            DateFormat('dd MMMM yyyy', 'id_ID').format(picked);
      });
    }
  }

  /// Validasi input
  bool _validateInput() {
    if (_judulController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul artikel tidak boleh kosong'),
          backgroundColor: Color(0xFFD32F2F),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }
    if (_isiController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi artikel tidak boleh kosong'),
          backgroundColor: Color(0xFFD32F2F),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }
    return true;
  }

  /// Membangun objek ArtikelModel dari data form
  ArtikelModel _buildModel({String? status}) {
    final String id = widget.artikel?.id ??
        'ART-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final String defaultGambar =
        widget.artikel?.gambar ?? 'assets/images/artikel_header.png';

    return ArtikelModel(
      id: id,
      gambar: (_gambarPath != null && _gambarPath!.isNotEmpty)
          ? _gambarPath!
          : defaultGambar,
      kategori: _kategoriController.text.trim().isNotEmpty
          ? _kategoriController.text.trim()
          : 'Artikel Ilmiah Populer',
      judul: _judulController.text.trim(),
      tanggal: _tanggalController.text.trim(),
      waktuBaca: _waktuBacaController.text.trim().isNotEmpty
          ? _waktuBacaController.text.trim()
          : '4 menit baca',
      isiKonten: _isiController.text.trim(),
      penulis: _penulisController.text.trim().isNotEmpty
          ? _penulisController.text.trim()
          : 'Petugas B-Care',
      ditinjauOleh: _ditinjauController.text.trim().isNotEmpty
          ? _ditinjauController.text.trim()
          : null,
      status: status ?? widget.artikel?.status ?? 'Draft',
      gambarDariFile: _gambarDariFile,
    );
  }

  /// Aksi Simpan Draft
  void _simpanDraft() {
    if (!_validateInput()) return;

    final draft = _buildModel(status: 'Draft');
    final service = Provider.of<ArtikelService>(context, listen: false);

    if (widget.artikel != null && service.findById(widget.artikel!.id) != null) {
      service.updateArtikel(draft);
    } else {
      service.tambahArtikel(draft);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Artikel berhasil disimpan sebagai Draft'),
        backgroundColor: _darkerPink,
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );

    Navigator.of(context).pop();
  }

  /// Aksi Pratinjau
  Future<void> _bukaPratinjau() async {
    if (!_validateInput()) return;

    final model = _buildModel();
    final published = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ArtikelPratinjauScreen(
          artikel: model,
          isFromForm: true,
        ),
      ),
    );

    // Jika dari halaman pratinjau user menekan "Publikasikan", pop form ini juga
    if (published == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.artikel != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildPillAppBar(context, isEdit ? 'Edit Artikel' : 'Tambah Artikel'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Upload & Preview Gambar
            _buildImageUploadSection(),

            const SizedBox(height: 18),

            // 2. TextField "Judul Artikel"
            _buildFieldLabel('Judul Artikel *'),
            _buildTextField(
              controller: _judulController,
              hintText: 'Masukkan judul artikel...',
              maxLines: 2,
            ),

            const SizedBox(height: 16),

            // 3. TextField "Kategori"
            _buildFieldLabel('Kategori'),
            _buildTextField(
              controller: _kategoriController,
              hintText: 'Contoh: Artikel Ilmiah Populer',
            ),

            const SizedBox(height: 16),

            // 4. Row Tanggal & Waktu Baca
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Tanggal'),
                      GestureDetector(
                        onTap: _selectDate,
                        child: AbsorbPointer(
                          child: _buildTextField(
                            controller: _tanggalController,
                            hintText: 'Pilih tanggal',
                            suffixIcon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: _primaryPink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Waktu Baca'),
                      _buildTextField(
                        controller: _waktuBacaController,
                        hintText: '4 menit baca',
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 5. TextField multiline besar "Isi Artikel" (minimal 10 baris)
            _buildFieldLabel('Isi Artikel *'),
            _buildTextField(
              controller: _isiController,
              hintText: 'Tuliskan isi artikel di sini...\nGunakan baris baru (Enter) ganda untuk memisahkan subjudul atau paragraf.',
              minLines: 10,
              maxLines: null,
            ),

            const SizedBox(height: 16),

            // 6. TextField "Penulis"
            _buildFieldLabel('Penulis'),
            _buildTextField(
              controller: _penulisController,
              hintText: 'Nama penulis artikel...',
            ),

            const SizedBox(height: 16),

            // 7. TextField "Ditinjau Secara Medis Oleh (opsional)"
            _buildFieldLabel('Ditinjau Secara Medis Oleh (opsional)'),
            _buildTextField(
              controller: _ditinjauController,
              hintText: 'Contoh: dr. Bob Andinata Sp.B (K) Onk',
            ),

            const SizedBox(height: 32),

            // 8. Dua Tombol: "Simpan Draft" & "Pratinjau"
            _buildBottomButtons(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// AppBar pill pink
  PreferredSizeWidget _buildPillAppBar(BuildContext context, String title) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(68),
      child: SafeArea(
        bottom: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _primaryPink,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: _primaryPink.withAlpha(80),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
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
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// Section Kotak Preview Gambar Rounded + Tombol Ganti Gambar
  Widget _buildImageUploadSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('Gambar Artikel'),
        Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            color: const Color(0xFFFAF7F8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _cardBorderColor, width: 1.2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_gambarPath != null && _gambarPath!.isNotEmpty)
                  _gambarDariFile
                      ? Image.file(
                          File(_gambarPath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _buildPlaceholderImage(),
                        )
                      : Image.asset(
                          _gambarPath!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) {
                            final fallback =
                                _gambarPath!.replaceAll('.png', '.jpeg');
                            return Image.asset(
                              fallback,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  _buildPlaceholderImage(),
                            );
                          },
                        )
                else
                  _buildPlaceholderImage(),

                // Overlay Tombol "Ganti Gambar" di kanan bawah
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.photo_library_outlined, size: 16),
                    label: Text(
                      _gambarPath != null ? 'Ganti Gambar' : 'Pilih Gambar',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withAlpha(235),
                      foregroundColor: _darkerPink,
                      elevation: 3,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: Color(0xFFF3CBD4)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderImage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF0F3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.camera_alt_outlined,
              size: 32,
              color: _primaryPink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada gambar terpilih',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: _textGrey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: _textDark,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    int? minLines,
    int? maxLines = 1,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      style: GoogleFonts.poppins(
        fontSize: 13.5,
        color: _textDark,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.poppins(
          fontSize: 12.5,
          color: const Color(0xFFAAAAAA),
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFFAF7F8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _cardBorderColor, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primaryPink, width: 1.5),
        ),
      ),
    );
  }

  /// 2 Tombol Bawah: "Simpan Draft" & "Pratinjau"
  Widget _buildBottomButtons() {
    return Row(
      children: [
        // Tombol "Simpan Draft" (outline pink)
        Expanded(
          child: SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: _simpanDraft,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: _primaryPink, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text(
                'Simpan Draft',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _primaryPink,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Tombol "Pratinjau" (pink solid)
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _bukaPratinjau,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryPink,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text(
                'Pratinjau',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
