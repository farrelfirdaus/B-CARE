import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/artikel_model.dart';
import '../services/artikel_service.dart';
import 'artikel_detail_screen.dart';

/// Halaman Pratinjau Artikel di sisi Petugas (Admin)
class ArtikelPratinjauScreen extends StatelessWidget {
  final ArtikelModel artikel;
  final bool isFromForm;

  const ArtikelPratinjauScreen({
    super.key,
    required this.artikel,
    this.isFromForm = false,
  });

  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _darkerPink = Color(0xFFC73E58);
  static const Color _outlinePinkPucat = Color(0xFFF3CBD4);

  @override
  Widget build(BuildContext context) {
    final bool isAlreadyPublished = artikel.status == 'Dipublikasikan';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildPillAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: ArtikelBodyContent(artikel: artikel),
      ),
      bottomNavigationBar: _buildBottomActions(context, isAlreadyPublished),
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

  /// Tombol aksi bawah: "Kembali" dan "Publikasikan" (jika belum dipublikasikan)
  Widget _buildBottomActions(BuildContext context, bool isAlreadyPublished) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
        border: const Border(
          top: BorderSide(color: Color(0xFFF0E4E6), width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: isAlreadyPublished
            ? SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _primaryPink, width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    'Kembali',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: _primaryPink,
                    ),
                  ),
                ),
              )
            : Row(
                children: [
                  // Tombol "Kembali" (outline pink pucat)
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: _outlinePinkPucat,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          'Kembali',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _darkerPink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Tombol "Publikasikan" (pink solid)
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          final service = Provider.of<ArtikelService>(
                            context,
                            listen: false,
                          );

                          final existing = service.findById(artikel.id);
                          if (existing != null) {
                            service.updateArtikel(
                              artikel.copyWith(status: 'Dipublikasikan'),
                            );
                          } else {
                            service.tambahArtikel(
                              artikel.copyWith(status: 'Dipublikasikan'),
                            );
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Artikel berhasil dipublikasikan'),
                              backgroundColor: Color(0xFF2E7D32),
                              behavior: SnackBarBehavior.floating,
                              duration: Duration(seconds: 2),
                            ),
                          );

                          // Kembali ke kelola_artikel_screen.dart
                          if (isFromForm) {
                            // Pop pratinjau dan form
                            Navigator.of(context).pop(true);
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryPink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: Text(
                          'Publikasikan',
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
              ),
      ),
    );
  }
}
