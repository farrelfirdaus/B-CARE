import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/artikel_model.dart';
import '../services/artikel_service.dart';
import 'artikel_detail_screen.dart';

/// Halaman Pratinjau Artikel di sisi Petugas (Admin)
class ArtikelPratinjauScreen extends StatefulWidget {
  final ArtikelModel artikel;
  final bool isFromForm;

  const ArtikelPratinjauScreen({
    super.key,
    required this.artikel,
    this.isFromForm = false,
  });

  @override
  State<ArtikelPratinjauScreen> createState() => _ArtikelPratinjauScreenState();
}

class _ArtikelPratinjauScreenState extends State<ArtikelPratinjauScreen> {
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _btnPublishColor = Color(0xFFBD4560);

  bool _isPublishing = false;

  Future<void> _publikasikan() async {
    if (_isPublishing) return;
    setState(() {
      _isPublishing = true;
    });

    final service = Provider.of<ArtikelService>(
      context,
      listen: false,
    );

    final existing = service.findById(widget.artikel.id);
    final String nowFormatted =
        DateFormat('dd MMMM yyyy', 'id_ID').format(DateTime.now());

    final artikelToPublish = widget.artikel.copyWith(
      status: 'Dipublikasikan',
      tanggal: nowFormatted,
    );

    try {
      if (existing != null) {
        await service.updateArtikel(artikelToPublish);
      } else {
        await service.tambahArtikel(artikelToPublish);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Artikel berhasil dipublikasikan',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: _btnPublishColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );

      // Kembali ke kelola_artikel_screen.dart
      if (widget.isFromForm) {
        // Pop pratinjau dan form
        Navigator.of(context).pop(true);
      } else {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPublishing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memublikasikan artikel: $e',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: const Color(0xFFD32F2F),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAlreadyPublished = widget.artikel.status == 'Dipublikasikan';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildPillAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          isAlreadyPublished ? 24 : 36,
        ),
        child: ArtikelBodyContent(artikel: widget.artikel),
      ),
      bottomNavigationBar: isAlreadyPublished ? null : _buildBottomActions(context),
    );
  }

  /// AppBar pill pink dengan tombol back dan judul "Pratinjau Artikel"
  PreferredSizeWidget _buildPillAppBar(BuildContext context) {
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
                  'Pratinjau Artikel',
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

  /// Tombol aksi bawah: Hanya satu tombol "Publikasikan" selebar penuh berbentuk pill
  Widget _buildBottomActions(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFF3E1E6), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 4,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isPublishing ? null : _publikasikan,
              style: ElevatedButton.styleFrom(
                backgroundColor: _btnPublishColor,
                disabledBackgroundColor: _btnPublishColor.withAlpha(160),
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white70,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: const StadiumBorder(),
              ),
              child: Text(
                'Publikasikan',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
