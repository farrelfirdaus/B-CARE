import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/pasien_skrining_model.dart';
import '../utils/imt_helper.dart';

/// Halaman Detail Skrining Pasien di sisi Petugas (Admin)
/// Halaman ini bersifat read-only untuk meninjau identitas, IMT,
/// jawaban kuesioner ke-12 pertanyaan, dan kesimpulan hasil skrining pasien.
class PetugasPasienDetailScreen extends StatelessWidget {
  final PasienSkriningModel pasien;

  const PetugasPasienDetailScreen({
    super.key,
    required this.pasien,
  });

  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _darkerPink = Color(0xFFC73E58);
  static const Color _cardBorderColor = Color(0xFFF0E4E6);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  /// Teks ke-12 pertanyaan skrining (sama persis dengan sisi user)
  static const Map<int, String> _daftarPertanyaan = {
    1: '1. Berapa usia Anda saat ini?',
    2: '2. Apakah Anda memiliki riwayat keluarga (ibu, saudara perempuan) yang pernah menderita kanker payudara?',
    3: '3. Apakah Anda pernah mengalami penyakit atau kelainan pada payudara sebelumnya?',
    4: '4. Apakah Anda pernah merasakan nyeri atau rasa tidak nyaman pada payudara?',
    5: '5. Apakah Anda pernah merasakan adanya benjolan pada payudara?',
    6: '6. Apakah Anda pernah merasakan adanya benjolan pada area ketiak?',
    7: '7. Apakah terdapat perubahan bentuk atau ukuran payudara secara tiba-tiba?',
    8: '8. Apakah terdapat cairan yang keluar dari puting (selain ASI), terutama cairan yang bercampur darah?',
    9: '9. Apakah terdapat perubahan pada puting, seperti tertarik ke dalam (retraksi)?',
    10: '10. Apakah terdapat luka atau perubahan tekstur kulit pada payudara seperti kulit jeruk (peau d\'orange)?',
    11: '11. Apakah terdapat kelainan pada payudara? Jika ya, pada sisi mana kelainan tersebut ditemukan?',
    12: '12. Apakah terdapat benjolan? Jika ya, seberapa besar ukuran benjolan yang Anda rasakan pada payudara?',
  };

  @override
  Widget build(BuildContext context) {
    final imtInfo = ImtInfo.fromValue(pasien.imt);

    return Scaffold(
      backgroundColor: const Color(0xFFFBF9FA),
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // a. Card Identitas Pasien
            _buildIdentitasCard(),
            const SizedBox(height: 14),

            // b. Card Informasi IMT
            _buildImtCard(imtInfo),
            const SizedBox(height: 14),

            // c. Card Jawaban Kuesioner (12 Pertanyaan)
            _buildKuesionerCard(),
            const SizedBox(height: 14),

            // d. Card Hasil Skrining
            _buildHasilSkriningCard(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// AppBar rounded pink dengan tombol back dan judul "Detail Skrining"
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: _primaryPink,
      elevation: 2,
      shadowColor: _primaryPink.withAlpha(80),
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading: Center(
        child: Padding(
          padding: const EdgeInsets.only(left: 12.0),
          child: Material(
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
        ),
      ),
      title: Text(
        'Detail Skrining',
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: -0.2,
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
    );
  }

  /// a. Card Identitas: Nama, Tanggal skrining (dd-mm-yyyy), Usia, serta badge status
  Widget _buildIdentitasCard() {
    final Color badgeBg = pasien.berisiko
        ? const Color(0xFFFFEBEE)
        : const Color(0xFFE8F5E9);
    final Color badgeColor = pasien.berisiko
        ? const Color(0xFFD32F2F)
        : const Color(0xFF2E7D32);
    final Color badgeBorder = pasien.berisiko
        ? const Color(0xFFFFCDD2)
        : const Color(0xFFC8E6C9);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFF3CBD4)),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: _primaryPink,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pasien.nama,
                      style: GoogleFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${pasien.id}',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        color: _textGrey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: badgeBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      pasien.berisiko
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_rounded,
                      size: 13,
                      color: badgeColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      pasien.berisiko ? 'Berisiko' : 'Tidak Berisiko',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: Color(0xFFF3ECEE), height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.calendar_today_rounded,
                  label: 'Tanggal Skrining',
                  value: pasien.tanggalFormatted,
                ),
              ),
              Container(
                height: 30,
                width: 1,
                color: const Color(0xFFF3ECEE),
              ),
              Expanded(
                child: _buildInfoItem(
                  icon: Icons.cake_outlined,
                  label: 'Usia Pasien',
                  value: '${pasien.usia} Tahun',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Widget baris item info kecil
  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 18, color: _primaryPink),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 10.5,
                    color: _textGrey,
                  ),
                ),
                Text(
                  value,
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

  /// b. Card Informasi IMT: Berat Badan, Tinggi Badan, IMT, dan Keterangan kategori IMT
  Widget _buildImtCard(ImtInfo imtInfo) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.monitor_weight_outlined,
                  color: _primaryPink,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Informasi IMT (Indeks Massa Tubuh)',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildImtDataBox(
                  label: 'Berat Badan',
                  value: pasien.beratFormatted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildImtDataBox(
                  label: 'Tinggi Badan',
                  value: pasien.tinggiFormatted,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildImtDataBox(
                  label: 'Nilai IMT',
                  value: pasien.imtFormatted,
                  valueColor: _primaryPink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: imtInfo.color.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: imtInfo.color.withAlpha(80)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: imtInfo.color,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      text: 'Kategori IMT: ',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        color: _textDark,
                        fontWeight: FontWeight.w500,
                      ),
                      children: [
                        TextSpan(
                          text: imtInfo.label,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: imtInfo.color,
                          ),
                        ),
                        TextSpan(
                          text: ' (${imtInfo.rangeText})',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: _textGrey,
                          ),
                        ),
                      ],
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

  /// Box data kecil untuk berat, tinggi, IMT
  Widget _buildImtDataBox({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF0E4E6)),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              color: _textGrey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: valueColor ?? _textDark,
            ),
          ),
        ],
      ),
    );
  }

  /// c. Card Jawaban Kuesioner: 12 pertanyaan beserta jawaban pasien
  Widget _buildKuesionerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: _primaryPink,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Jawaban Kuesioner (12 Pertanyaan)',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFF3ECEE), height: 1),
          const SizedBox(height: 8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 12,
            separatorBuilder: (context, index) => const Divider(
              color: Color(0xFFF7F1F2),
              height: 16,
            ),
            itemBuilder: (context, index) {
              final qNum = index + 1;
              final qText = _daftarPertanyaan[qNum] ?? '';
              final rawAnswer = pasien.jawaban[qNum];
              final answer = (rawAnswer == null || rawAnswer.trim().isEmpty)
                  ? '-'
                  : rawAnswer.trim();

              return _buildQuestionAnswerRow(qNum, qText, answer);
            },
          ),
        ],
      ),
    );
  }

  /// Baris setiap pertanyaan dan jawaban
  Widget _buildQuestionAnswerRow(int num, String question, String answer) {
    // Penentuan styling jawaban:
    // Jawaban "Ya" ditampilkan dengan warna merah/pink tua
    // Jawaban "Tidak" abu-abu
    // Pertanyaan yang di-skip atau bernilai '-' ditampilkan '-' berwarna abu-abu
    final bool isYa = answer.toLowerCase() == 'ya';
    final bool isTidak = answer.toLowerCase() == 'tidak';
    final bool isDash = answer == '-';

    Color answerColor;
    Color answerBg;
    FontWeight fontWeight;

    if (isYa) {
      answerColor = _darkerPink;
      answerBg = const Color(0xFFFFEBEE);
      fontWeight = FontWeight.bold;
    } else if (isTidak) {
      answerColor = const Color(0xFF616161);
      answerBg = const Color(0xFFF5F5F5);
      fontWeight = FontWeight.w600;
    } else if (isDash) {
      answerColor = const Color(0xFF9E9E9E);
      answerBg = const Color(0xFFF5F5F5);
      fontWeight = FontWeight.normal;
    } else {
      // Untuk pertanyaan 1 (usia) atau 11/12 (pilihan opsi khusus)
      answerColor = _textDark;
      answerBg = const Color(0xFFFFF0F3);
      fontWeight = FontWeight.w600;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          question,
          style: GoogleFonts.poppins(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: _textDark,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: answerBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isYa ? const Color(0xFFFFCDD2) : const Color(0xFFE0E0E0),
              width: 0.8,
            ),
          ),
          child: Text(
            num == 1 && answer != '-' ? '$answer Tahun' : answer,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: fontWeight,
              color: answerColor,
            ),
          ),
        ),
      ],
    );
  }

  /// d. Card Hasil Skrining
  Widget _buildHasilSkriningCard() {
    final bool berisiko = pasien.berisiko;
    final Color bannerColor =
        berisiko ? const Color(0xFFD32F2F) : const Color(0xFF2E7D32);
    final Color bannerBg =
        berisiko ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9);
    final Color bannerBorder =
        berisiko ? const Color(0xFFFFCDD2) : const Color(0xFFC8E6C9);

    final String pesanHasil = berisiko
        ? 'Ditemukan tanda atau faktor risiko kanker payudara. Disarankan konsultasi dengan tenaga kesehatan untuk pemeriksaan lebih lanjut.'
        : 'Saat ini pasien tidak memiliki tanda atau faktor risiko kanker payudara.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.health_and_safety_outlined,
                  color: _primaryPink,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Hasil Evaluasi Skrining',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: bannerBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: bannerBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  berisiko
                      ? Icons.warning_rounded
                      : Icons.verified_user_rounded,
                  color: bannerColor,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        berisiko
                            ? 'Status: Berisiko'
                            : 'Status: Tidak Berisiko',
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: bannerColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pesanHasil,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF424242),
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
    );
  }
}
