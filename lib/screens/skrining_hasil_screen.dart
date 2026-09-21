import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'skrining_riwayat_screen.dart';

/// Halaman Hasil Skrining Kanker Payudara
class SkriningHasilScreen extends StatelessWidget {
  final bool berisiko;
  final DateTime tanggal;
  final String nama;
  final bool isReadOnly;

  const SkriningHasilScreen({
    super.key,
    required this.berisiko,
    required this.tanggal,
    this.nama = 'Carmenita Lestari',
    this.isReadOnly = false,
  });

  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _maroonDark = Color(0xFF6E2A3A);
  static const Color _activeBlue = Color(0xFF1976D2);
  static const Color _statusGreen = Color(0xFF2E7D32);
  static const Color _statusRed = Color(0xFFC62828);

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
          title: const Row(
            children: [
              Icon(Icons.info_outline_rounded, color: _primaryPink),
              SizedBox(width: 8),
              Text(
                'Informasi Skrining',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _maroonDark,
                ),
              ),
            ],
          ),
          content: const Text(
            'Skrining ini merupakan langkah deteksi dini mandiri berdasarkan riwayat dan gejala fisik. Hasil skrining bukan diagnosis medis final. Bila ada keluhan atau perubahan pada payudara, segera konsultasikan ke fasilitas kesehatan.',
            style: TextStyle(fontSize: 13, color: Color(0xFF555555), height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Mengerti',
                style: TextStyle(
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
    final statusColor = berisiko ? _statusRed : _statusGreen;
    final statusText = berisiko ? 'Berisiko' : 'Tidak Berisiko';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Judul "Hasil Skrining Kanker Payudara"
              const Text(
                'Hasil Skrining Kanker Payudara',
                textAlign: TextAlign.center,
                style: TextStyle(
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
                    // Judul "Hasil Pelaksanaan Skrining Kesehatan"
                    const Text(
                      'Hasil Pelaksanaan Skrining Kesehatan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _primaryPink,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Garis pembatas horizontal tipis
                    const Divider(color: Color(0xFFEFEFEF), thickness: 1),
                    const SizedBox(height: 12),

                    // Teks pengantar
                    const Text(
                      'Berdasarkan hasil pengisian pertanyaan skrining kesehatan yang telah Anda lakukan',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF666666),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Teks Hasil Sesuai Status Risiko
                    if (!berisiko) ...[
                      const Text(
                        'Saat ini Anda tidak memiliki tanda atau faktor risiko kanker payudara.',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                          color: _statusGreen,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tetaplah menjaga pola hidup sehat, lakukan pemeriksaan payudara sendiri (SADARI) setiap bulan.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF555555),
                          height: 1.45,
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'Ditemukan tanda atau faktor risiko kanker payudara',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                          color: _statusRed,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Disarankan untuk melakukan konsultasi dengan tenaga kesehatan agar dapat memperoleh pemeriksaan lebih lanjut sesuai kondisi Anda.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF555555),
                          height: 1.45,
                        ),
                      ),
                    ],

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
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.info_outline_rounded, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Info Skrining',
                              style: TextStyle(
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
                    _buildDetailRow('Nama', nama),
                    const SizedBox(height: 10),
                    _buildDetailRow('Tanggal', _formattedDate),
                    const SizedBox(height: 12),

                    // Baris Status dengan Badge Pill
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 85,
                          child: Text(
                            'Status',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF555555),
                            ),
                          ),
                        ),
                        const Text(': ', style: TextStyle(fontSize: 13.5)),
                        Container(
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
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 3. Tombol "Lihat Riwayat" (Full Width, Biru Solid, Teks Putih Bold)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SkriningRiwayatScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _activeBlue,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: _activeBlue.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: const Text(
                    'Lihat Riwayat',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFFE5A4A6),
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leadingWidth: 64,
      leading: Center(
        child: Padding(
          padding: const EdgeInsets.only(left: 14.0),
          child: InkWell(
            onTap: () => Navigator.maybePop(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.chevron_left_rounded,
                color: Color(0xFFBD4560),
                size: 26,
              ),
            ),
          ),
        ),
      ),
      title: const Text(
        'Skrining',
        style: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.2,
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 85,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFF555555),
            ),
          ),
        ),
        const Text(': ', style: TextStyle(fontSize: 13.5)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF222222),
            ),
          ),
        ),
      ],
    );
  }
}
