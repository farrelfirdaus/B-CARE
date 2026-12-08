import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/skrining_model.dart';
import '../theme/app_colors.dart';
import '../theme/skrining_palette.dart';
import '../utils/skrining_helper.dart';
import '../widgets/skrining_button_constants.dart';
import '../widgets/skrining_header_layout.dart';
import '../services/auth_service.dart';
import 'petugas_pasien_detail_screen.dart';

/// Halaman Hasil Skrining Kanker Payudara
class SkriningHasilScreen extends StatelessWidget {
  final bool berisiko;
  final DateTime tanggal;
  final String nama;
  final bool isReadOnly;
  final SkriningRiwayat? riwayat;

  const SkriningHasilScreen({
    super.key,
    required this.berisiko,
    required this.tanggal,
    this.nama = '',
    this.isReadOnly = false,
    this.riwayat,
  });

  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _maroonDark = Color(0xFF6E2A3A);
  static const Color _activeBlue = Color(0xFF1976D2);

  String get _formattedDate {
    final day = tanggal.day.toString().padLeft(2, '0');
    final month = tanggal.month.toString().padLeft(2, '0');
    final year = tanggal.year.toString();
    return '$day-$month-$year';
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: _primaryPink),
              const SizedBox(width: 8),
              Text(
                'Informasi Skrining',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _maroonDark,
                ),
              ),
            ],
          ),
          content: Text(
            'Skrining ini merupakan langkah deteksi dini mandiri berdasarkan riwayat dan gejala fisik. Hasil skrining bukan diagnosis medis final. Bila ada keluhan atau perubahan pada payudara, segera konsultasikan ke fasilitas kesehatan.',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF555555),
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Mengerti',
                style: GoogleFonts.poppins(
                  color: _primaryPink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveNama = (nama.isNotEmpty &&
            nama.toLowerCase() != 'carmenita lestari')
        ? nama
        : (riwayat != null &&
                riwayat!.nama.isNotEmpty &&
                riwayat!.nama.toLowerCase() != 'carmenita lestari'
            ? riwayat!.nama
            : AuthService.activeUserName);

    final info = SkriningHasilInfo.fromBerisiko(berisiko);
    final statusColor = info.badgeColor;
    final statusText = info.label;

    return SkriningHeaderLayout(
      title: 'Skrining',
      onBack: () => Navigator.maybePop(context),
      palette: SkriningPalette.hasil,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Judul "Hasil Skrining Kanker Payudara"
            Text(
              'Hasil Skrining Kanker Payudara',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: _maroonDark,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 18),

            // 2. Card Putih Rounded Hasil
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
                  // Judul "Hasil Pelaksanaan Skrining Kesehatan" (dua baris, rata tengah, Poppins bold ~17 sp, crimson)
                  Center(
                    child: Text(
                      'Hasil Pelaksanaan\nSkrining Kesehatan',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: _primaryPink,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Garis pembatas horizontal tipis
                  const Divider(color: Color(0xFFEFEFEF), thickness: 1),
                  const SizedBox(height: 12),

                  // Teks pengantar (rata kiri-kanan, Poppins regular ~14 sp, abu gelap, height ~1.5)
                  Text(
                    info.pembuka,
                    textAlign: TextAlign.justify,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: const Color(0xFF4A4A4A),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Teks Hasil Sesuai Status Risiko (rata kiri, bold italic ~14 sp, warna status)
                  Text(
                    info.highlightText,
                    textAlign: TextAlign.left,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                      color: statusColor,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Paragraf anjuran (rata kiri-kanan, Poppins regular ~14 sp, abu gelap, height ~1.5)
                  Text(
                    info.anjuranText,
                    textAlign: TextAlign.justify,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                      color: const Color(0xFF4A4A4A),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Kalimat kecil disclaimer
                  Text(
                    info.disclaimerText,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: const Color(0xFF888888),
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFFEFEFEF), thickness: 1),
                  const SizedBox(height: 16),

                  // Tombol "Info Skrining" (Pill Rounded Pink Pucat, Full Width)
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      onPressed: () => _showInfoDialog(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors.lightPinkCard.withValues(alpha: 0.75),
                        foregroundColor: _maroonDark,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.info_outline_rounded, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Info Skrining',
                            style: GoogleFonts.poppins(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Rincian: Nama, Tanggal, Status
                  _buildDetailRow('Nama', effectiveNama),
                  const SizedBox(height: 10),
                  _buildDetailRow('Tanggal', _formattedDate),
                  const SizedBox(height: 12),

                  // Baris Status dengan Badge Pill
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 75,
                        child: Text(
                          'Status',
                          style: GoogleFonts.poppins(
                            fontSize: 13.5,
                            color: const Color(0xFF555555),
                          ),
                        ),
                      ),
                      Text(
                        ': ',
                        style: GoogleFonts.poppins(fontSize: 13.5),
                      ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: statusColor.withValues(alpha: 0.25),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            statusText,
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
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

            const SizedBox(height: 32),

            // 3. Tombol "Lihat Detail" (Full Width, Biru Solid, Teks Putih Bold)
            SizedBox(
              width: double.infinity,
              height: SkriningButtonConstants.height,
              child: ElevatedButton(
                onPressed: () {
                  final effectiveRiwayat = riwayat ??
                      SkriningRiwayat(
                        id: 'SKR-${tanggal.millisecondsSinceEpoch}',
                        nama: effectiveNama,
                        tanggal: tanggal,
                        berisiko: berisiko,
                      );

                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PetugasPasienDetailScreen(
                        riwayat: effectiveRiwayat,
                        kembaliKeBeranda: true,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _activeBlue,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shadowColor: _activeBlue.withValues(alpha: 0.35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      SkriningButtonConstants.radius,
                    ),
                  ),
                ),
                child: Text(
                  'Lihat Detail',
                  style: GoogleFonts.poppins(
                    fontSize: SkriningButtonConstants.fontSize,
                    fontWeight: SkriningButtonConstants.fontWeight,
                    letterSpacing: SkriningButtonConstants.letterSpacing,
                  ),
                ),
              ),
            ),

            const SizedBox(height: SkriningButtonConstants.bottomPadding),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 75,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: const Color(0xFF555555),
            ),
          ),
        ),
        Text(': ', style: GoogleFonts.poppins(fontSize: 13.5)),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF222222),
            ),
          ),
        ),
      ],
    );
  }
}
