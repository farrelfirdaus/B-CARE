import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../admin/admin_constants.dart';
import '../models/pasien_skrining_model.dart';
import '../models/skrining_model.dart';
import '../utils/imt_helper.dart';
import '../utils/skrining_helper.dart';
import '../widgets/artikel_common.dart';
import '../services/auth_service.dart';
import 'beranda_screen.dart';

/// Halaman Detail Skrining Kanker Payudara B-Care
/// Menampilkan rincian identitas pasien, informasi IMT, dan 12 jawaban kuesioner.
class PetugasPasienDetailScreen extends StatelessWidget {
  final SkriningRiwayat riwayat;
  final bool kembaliKeBeranda;

  PetugasPasienDetailScreen({
    super.key,
    SkriningRiwayat? riwayat,
    PasienSkriningModel? pasien,
    this.kembaliKeBeranda = false,
  }) : riwayat = riwayat ??
            (pasien != null
                ? SkriningRiwayat(
                    id: pasien.id,
                    nama: pasien.nama,
                    tanggal: pasien.tanggal,
                    berisiko: pasien.berisiko,
                    jawaban: {
                      ...pasien.jawaban,
                      1: (pasien.usia > 0) ? pasien.usia.toString() : '-',
                    },
                    beratBadan:
                        (pasien.beratBadan > 0) ? pasien.beratBadan : null,
                    tinggiBadan:
                        (pasien.tinggiBadan > 0) ? pasien.tinggiBadan : null,
                    nilaiIMT: (pasien.imt > 0) ? pasien.imt : null,
                  )
                : throw ArgumentError('Harus menyediakan riwayat atau pasien'));

  static const Color _raspberryText = Color(0xFFBE4562);
  static const Color _cardBorderColor = Color(0xFFF3CBD4);
  static const Color _chipBgColor = Color(0xFFFDECEF);
  static const Color _tileBgColor = Color(0xFFFFF5F7);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  void _handleBack(BuildContext context) {
    if (kembaliKeBeranda) {
      // Kembali ke BerandaScreen (tab beranda / index 0),
      // membersihkan tumpukan alur skrining dari navigator
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const BerandaScreen(),
        ),
        (route) => false,
      );
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !kembaliKeBeranda,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(context);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // Background dekoratif khas admin
            const ArtikelTopBlobDecoration(),

            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header atas gaya Admin terbaru
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
                    child: _buildHeader(context),
                  ),

                  // Isi rincian detail skrining
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16.0, vertical: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // 1. Kartu Profil Pasien
                          _buildProfilCard(),
                          const SizedBox(height: 14),

                          // 2. Kartu Informasi IMT
                          _buildImtCard(),
                          const SizedBox(height: 14),

                          // 3. Kartu Jawaban Kuesioner (12 Pertanyaan)
                          _buildKuesionerCard(),
                          const SizedBox(height: 18),

                          // 4. Catatan kecil disclaimer di bawah
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text(
                              SkriningHasilInfo.disclaimer,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                color: const Color(0xFF888888),
                                height: 1.45,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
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

  /// Header gaya Admin terbaru dengan tombol kembali rounded 12 dan tipografi Poppins
  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 12, top: 2),
          child: InkWell(
            onTap: () => _handleBack(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AdminColors.tint,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AdminColors.border),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 16,
                color: AdminColors.primaryDark,
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Detail Skrining',
                style: GoogleFonts.poppins(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.textDark,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Informasi hasil pemeriksaan pasien',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: AdminColors.textMuted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 1. Kartu Profil: avatar rose muda, nama, badge hasil (Stadium Awal/Lanjut),
  /// tanggal skrining, dan usia pasien
  Widget _buildProfilCard() {
    final info = SkriningHasilInfo.fromBerisiko(riwayat.berisiko);

    // Ambil usia dari jawaban no. 1
    final rawUsia = riwayat.jawaban[1]?.toString().trim();
    final matchNumber =
        rawUsia != null ? RegExp(r'\d+').firstMatch(rawUsia) : null;
    final parsedUsia =
        matchNumber != null ? int.tryParse(matchNumber.group(0)!) : null;

    final String usiaStr;
    if (rawUsia != null &&
        rawUsia.isNotEmpty &&
        rawUsia != '-' &&
        parsedUsia != null &&
        parsedUsia > 0) {
      usiaStr = rawUsia.toLowerCase().contains('tahun')
          ? rawUsia
          : '$rawUsia Tahun';
    } else {
      usiaStr = '-';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: _raspberryText.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris Avatar, Nama, dan Badge Hasil
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  shape: BoxShape.circle,
                  border: Border.all(color: _cardBorderColor),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: _raspberryText,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  riwayat.nama.trim().isNotEmpty
                      ? riwayat.nama.trim()
                      : 'Pengguna',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: info.badgeColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: info.badgeColor.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      riwayat.berisiko
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      info.label,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFFF3CBD4), height: 1),
          const SizedBox(height: 12),

          // Baris 2 Kolom: Tanggal Skrining & Usia
          Row(
            children: [
              Expanded(
                child: _buildInfoColumn(
                  icon: Icons.calendar_today_rounded,
                  label: 'Tanggal Skrining',
                  value: riwayat.tanggalFormatted,
                ),
              ),
              Container(
                height: 32,
                width: 1,
                color: const Color(0xFFF3CBD4),
              ),
              Expanded(
                child: _buildInfoColumn(
                  icon: Icons.cake_outlined,
                  label: 'Usia',
                  value: usiaStr,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFF3CBD4), height: 1),
          const SizedBox(height: 12),

          // Paragraf Anjuran Saja (dari SkriningHasilInfo)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0),
            child: Text(
              info.anjuranText,
              textAlign: TextAlign.justify,
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.normal,
                color: const Color(0xFF4A4A4A),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _raspberryText),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: _textGrey,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: _textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 2. Kartu Informasi IMT: judul pendek, subjudul di bawahnya, 3 ubin angka,
  /// dan strip Kategori IMT
  Widget _buildImtCard() {
    final imtVal = (riwayat.nilaiIMT != null && riwayat.nilaiIMT! > 0)
        ? riwayat.nilaiIMT
        : null;
    final imtInfo = imtVal != null ? ImtInfo.fromValue(imtVal) : null;

    final String beratStr =
        (riwayat.beratBadan != null && riwayat.beratBadan! > 0)
            ? (riwayat.beratBadan! % 1 == 0
                ? '${riwayat.beratBadan!.toInt()} kg'
                : '${riwayat.beratBadan!.toStringAsFixed(1)} kg')
            : '-';

    final String tinggiStr =
        (riwayat.tinggiBadan != null && riwayat.tinggiBadan! > 0)
            ? (riwayat.tinggiBadan! % 1 == 0
                ? '${riwayat.tinggiBadan!.toInt()} cm'
                : '${riwayat.tinggiBadan!.toStringAsFixed(1)} cm')
            : '-';

    final String imtFormatted = imtVal != null
        ? imtVal.toStringAsFixed(1).replaceAll('.', ',')
        : '-';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: _raspberryText.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul Pendek & Subjudul Kecil di Bawahnya (Anti-Overflow)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.monitor_weight_outlined,
                  color: _raspberryText,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi IMT',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _raspberryText,
                      ),
                    ),
                    Text(
                      'Indeks Massa Tubuh',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: _textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Tiga Ubin: Berat Badan, Tinggi Badan, Nilai IMT
          Row(
            children: [
              Expanded(
                child: _buildImtTile(
                  label: 'Berat Badan',
                  value: beratStr,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildImtTile(
                  label: 'Tinggi Badan',
                  value: tinggiStr,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildImtTile(
                  label: 'Nilai IMT',
                  value: imtFormatted,
                  valueColor: _raspberryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Strip Kategori IMT
          if (imtInfo != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: imtInfo.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: imtInfo.color.withValues(alpha: 0.40),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: imtInfo.color,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        text: 'Kategori IMT: ',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: _textDark,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: imtInfo.label,
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: imtInfo.color,
                            ),
                          ),
                          TextSpan(
                            text: ' (${imtInfo.rangeText})',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: _textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEEEEEE)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: _textGrey,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Kategori IMT: -',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: _textGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Ubin IMT berlatar #FFF5F7 dengan border rose muda
  Widget _buildImtTile({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: _tileBgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _cardBorderColor),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              color: _textGrey,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: valueColor ?? _textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Kartu Jawaban Kuesioner: judul, subjudul 12 pertanyaan, teks lengkap,
  /// dan chip jawaban rose
  Widget _buildKuesionerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: _raspberryText.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Judul & Subjudul (Anti-Overflow)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: _raspberryText,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jawaban Kuesioner',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: _raspberryText,
                      ),
                    ),
                    Text(
                      '12 Pertanyaan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: _textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFF3ECEE), height: 1),
          const SizedBox(height: 8),

          // Daftar 12 Pertanyaan
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 12,
            separatorBuilder: (context, index) => const Divider(
              color: Color(0xFFF3ECEE),
              height: 20,
              thickness: 1,
            ),
            itemBuilder: (context, index) {
              final qNum = index + 1;
              final qText = getQuestionTextSkrining(qNum);
              final rawAnswer = riwayat.jawaban[qNum];
              final formattedAnswer = _formatAnswerLabel(qNum, rawAnswer);

              return _buildQuestionItem(qText, formattedAnswer);
            },
          ),
        ],
      ),
    );
  }

  /// Format jawaban kuesioner sesuai spesifikasi
  String _formatAnswerLabel(int qNum, dynamic rawAnswer) {
    if (rawAnswer == null) return '-';
    final str = rawAnswer.toString().trim();
    if (str.isEmpty || str == '-') return '-';

    // No. 1: <usia> Tahun
    if (qNum == 1) {
      if (str.toLowerCase().contains('tahun')) return str;
      return '$str Tahun';
    }

    // No. 2-10: Ya / Tidak
    if (qNum >= 2 && qNum <= 10) {
      if (str.toLowerCase() == 'ya') return 'Ya';
      if (str.toLowerCase() == 'tidak') return 'Tidak';
      return str;
    }

    // No. 11: Unilateral / Bilateral
    if (qNum == 11) {
      final lower = str.toLowerCase();
      if (lower.contains('uni')) {
        return 'Salah satu payudara (unilateral)';
      }
      if (lower.contains('bi')) {
        return 'Kedua payudara (bilateral)';
      }
      if (lower == 'tidak ada' || lower == 'tidak') {
        return 'Tidak ada';
      }
      return str;
    }

    // No. 12: <=2 / 2-5 / >5
    if (qNum == 12) {
      if (str == '<=2') return '≤ 2 cm';
      if (str == '2-5') return '> 2 cm ≤ 5 cm';
      if (str == '>5') return '> 5 cm';
      return str;
    }

    return str;
  }

  /// Baris pertanyaan lengkap dan chip jawaban berlatar #FDECEF
  Widget _buildQuestionItem(String question, String answer) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Teks pertanyaan lengkap
        Text(
          question,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: _textDark,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 8),

        // Chip jawaban menggunakan Wrap agar aman dari overflow
        Wrap(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _chipBgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _cardBorderColor),
              ),
              child: Text(
                answer,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _raspberryText,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
