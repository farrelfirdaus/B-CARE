import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/skrining_model.dart';
import '../services/skrining_service.dart';
import '../utils/imt_helper.dart';
import '../widgets/skrining_scaffold.dart';
import 'skrining_hasil_screen.dart';

/// Halaman Kuesioner Skrining Kanker Payudara (12 Pertanyaan)
/// Menggunakan SkriningScaffold sebagai layout template bersama untuk semua 12 halaman
class SkriningPertanyaanScreen extends StatefulWidget {
  final double beratBadan;
  final double tinggiBadan;
  final double nilaiIMT;

  const SkriningPertanyaanScreen({
    super.key,
    required this.beratBadan,
    required this.tinggiBadan,
    required this.nilaiIMT,
  });

  @override
  State<SkriningPertanyaanScreen> createState() =>
      _SkriningPertanyaanScreenState();
}

class _SkriningPertanyaanScreenState extends State<SkriningPertanyaanScreen> {
  int _currentQuestionIndex = 1; // 1 s/d 12
  final SkriningJawaban _jawaban = SkriningJawaban();
  final TextEditingController _usiaController = TextEditingController();
  final FocusNode _usiaFocusNode = FocusNode();

  // Warna-warna tema Figma
  static const Color _optionBorderRose = Color(0xFFF3CBD4);
  static const Color _optionSelectedRose = Color(0xFFD98B8F);
  static const Color _optionTextGrey = Color(0xFF757575);
  static const Color _inputBorderGrey = Color(0xFFDCDCE0);
  static const Color _focusRose = Color(0xFFE48F94);

  @override
  void initState() {
    super.initState();
    _usiaFocusNode.addListener(() {
      setState(() {});
    });
    _usiaController.addListener(() {
      if (_currentQuestionIndex == 1) {
        setState(() {
          final age = int.tryParse(_usiaController.text.trim());
          if (age != null && age >= 1 && age <= 120) {
            _jawaban.setJawaban(1, _usiaController.text.trim());
          } else {
            _jawaban.setJawaban(1, null);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _usiaFocusNode.dispose();
    _usiaController.dispose();
    super.dispose();
  }

  /// Apakah pertanyaan 11 relevan untuk ditampilkan berdasarkan jawaban sebelumnya
  bool get _shouldShowQ11 {
    final listQ = [5, 6, 7, 8, 9, 10];
    return listQ.any((q) => _jawaban.getJawaban(q) == 'Ya');
  }

  /// Apakah pertanyaan 12 relevan untuk ditampilkan berdasarkan jawaban sebelumnya
  bool get _shouldShowQ12 {
    return _jawaban.getJawaban(5) == 'Ya';
  }

  /// Mengecek apakah pertanyaan saat ini sudah dijawab secara valid
  bool get _isCurrentQuestionAnswered {
    if (_currentQuestionIndex == 1) {
      final age = int.tryParse(_usiaController.text.trim());
      return age != null && age >= 1 && age <= 120;
    } else if (_currentQuestionIndex >= 2 && _currentQuestionIndex <= 10) {
      final ans = _jawaban.getJawaban(_currentQuestionIndex);
      return ans == 'Ya' || ans == 'Tidak';
    } else if (_currentQuestionIndex == 11) {
      final ans = _jawaban.getJawaban(11);
      return ans == 'Unilateral' || ans == 'Bilateral';
    } else if (_currentQuestionIndex == 12) {
      final ans = _jawaban.getJawaban(12);
      return ans == '<=2' || ans == '2-5' || ans == '>5';
    }
    return false;
  }

  /// Mencari nomor pertanyaan berikutnya dengan mempertimbangkan kondisi skip
  int _getNextQuestionIndex(int fromIndex) {
    int next = fromIndex + 1;
    if (next == 11 && !_shouldShowQ11) {
      next = 12;
    }
    if (next == 12 && !_shouldShowQ12) {
      next = 13; // Selesai
    }
    return next;
  }

  /// Mencari nomor pertanyaan sebelumnya dengan mempertimbangkan kondisi skip
  int _getPreviousQuestionIndex(int fromIndex) {
    int prev = fromIndex - 1;
    if (prev == 12 && !_shouldShowQ12) {
      prev = 11;
    }
    if (prev == 11 && !_shouldShowQ11) {
      prev = 10;
    }
    return prev;
  }

  /// Menangani aksi saat tombol Lanjut / Simpan ditekan
  void _handleLanjut() {
    if (!_isCurrentQuestionAnswered) return;

    final nextIndex = _getNextQuestionIndex(_currentQuestionIndex);

    if (nextIndex > 12) {
      _selesaikanSkrining();
    } else {
      setState(() {
        _currentQuestionIndex = nextIndex;
      });
    }
  }

  /// Menangani tombol kembali
  void _handleBack() {
    if (_currentQuestionIndex > 1) {
      final prevIndex = _getPreviousQuestionIndex(_currentQuestionIndex);
      setState(() {
        _currentQuestionIndex = prevIndex;
      });
    } else {
      Navigator.maybePop(context);
    }
  }

  /// Menghitung hasil dan menyimpan ke SkriningService
  void _selesaikanSkrining() {
    // Logika penentuan risiko:
    // Jika ada jawaban 'Ya' pada pertanyaan 2, 3, 4, 5, 6, 7, 8, atau 9 -> Berisiko
    final riskQuestions = [2, 3, 4, 5, 6, 7, 8, 9];
    final bool isBerisiko =
        riskQuestions.any((q) => _jawaban.getJawaban(q) == 'Ya');

    final now = DateTime.now();
    final riwayatBaru = SkriningRiwayat(
      id: 'SKR-${now.millisecondsSinceEpoch}',
      nama: 'Carmenita Lestari',
      tanggal: now,
      berisiko: isBerisiko,
      jawaban: _jawaban.toMap(),
    );

    // Simpan ke Provider
    Provider.of<SkriningService>(context, listen: false)
        .tambahRiwayat(riwayatBaru);

    // Navigasi ke halaman Hasil Skrining
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => SkriningHasilScreen(
          berisiko: isBerisiko,
          tanggal: now,
          nama: 'Carmenita Lestari',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SkriningScaffold(
      currentQuestionIndex: _currentQuestionIndex,
      totalQuestions: 12,
      onBack: _handleBack,
      onLanjut: _isCurrentQuestionAnswered ? _handleLanjut : null,
      isAnswered: _isCurrentQuestionAnswered,
      questionText: _getQuestionText(_currentQuestionIndex),
      questionBody: _buildAnswerOptions(),
      imtCard: _currentQuestionIndex == 1 ? _buildImtSummaryCard() : null,
    );
  }

  /// Card Ringkasan Informasi IMT (Khusus Pertanyaan 1)
  Widget _buildImtSummaryCard() {
    final imtInfo = ImtInfo.fromValue(widget.nilaiIMT);
    final beratStr = widget.beratBadan % 1 == 0
        ? widget.beratBadan.toInt().toString()
        : widget.beratBadan.toStringAsFixed(1);
    final tinggiStr = widget.tinggiBadan % 1 == 0
        ? widget.tinggiBadan.toInt().toString()
        : widget.tinggiBadan.toStringAsFixed(1);
    final imtStr = widget.nilaiIMT.toStringAsFixed(1).replaceAll('.', ',');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _optionBorderRose,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0AE48F94),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImtSummaryRow('Tinggi Badan', '$tinggiStr cm'),
          const SizedBox(height: 6),
          _buildImtSummaryRow('Berat Badan', '$beratStr kg'),
          const SizedBox(height: 6),
          _buildImtSummaryRow('Indeks Masa Tubuh', imtStr),
          const SizedBox(height: 6),
          _buildImtSummaryRow(
            'Keterangan',
            imtInfo.label,
            valueColor: imtInfo.color,
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildImtSummaryRow(
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: const Color(0xFF555555),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          ': ',
          style: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFF555555),
            fontWeight: FontWeight.w500,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valueColor ?? const Color(0xFF222222),
            ),
          ),
        ),
      ],
    );
  }

  /// Opsi Jawaban Berdasarkan Nomor Pertanyaan
  Widget _buildAnswerOptions() {
    if (_currentQuestionIndex == 1) {
      // Pertanyaan 1: Kolom angka Usia (gaya imt_screen.dart, suffix Tahun)
      final bool showSuffix =
          _usiaFocusNode.hasFocus || _usiaController.text.isNotEmpty;

      return TextField(
        controller: _usiaController,
        focusNode: _usiaFocusNode,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF222222),
        ),
        decoration: InputDecoration(
          hintText: showSuffix
              ? 'Masukkan usia Anda...'
              : 'Masukkan usia Anda....Tahun',
          hintStyle: GoogleFonts.poppins(
            fontSize: 13.5,
            color: const Color(0xFFAAAAAA),
            fontWeight: FontWeight.normal,
          ),
          suffixText: showSuffix ? 'Tahun' : null,
          suffixStyle: GoogleFonts.poppins(
            color: const Color(0xFF757575),
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _inputBorderGrey, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _focusRose, width: 1.5),
          ),
        ),
      );
    } else if (_currentQuestionIndex >= 2 && _currentQuestionIndex <= 10) {
      // Pertanyaan 2 - 10: Pilihan Ya / Tidak disusun ATAS-BAWAH (Column)
      final currentAnswer = _jawaban.getJawaban(_currentQuestionIndex);
      return Column(
        children: [
          _buildOptionButton(
            label: 'Ya',
            isSelected: currentAnswer == 'Ya',
            onTap: () {
              setState(() {
                _jawaban.setJawaban(_currentQuestionIndex, 'Ya');
              });
            },
          ),
          const SizedBox(height: 12),
          _buildOptionButton(
            label: 'Tidak',
            isSelected: currentAnswer == 'Tidak',
            onTap: () {
              setState(() {
                _jawaban.setJawaban(_currentQuestionIndex, 'Tidak');
              });
            },
          ),
        ],
      );
    } else if (_currentQuestionIndex == 11) {
      // Pertanyaan 11: Pilihan Ganda 2 Opsi disusun ATAS-BAWAH (Column)
      final currentAnswer = _jawaban.getJawaban(11);
      return Column(
        children: [
          _buildOptionButton(
            label: 'Salah satu payudara (unilateral)',
            isSelected: currentAnswer == 'Unilateral',
            onTap: () {
              setState(() {
                _jawaban.setJawaban(11, 'Unilateral');
              });
            },
          ),
          const SizedBox(height: 12),
          _buildOptionButton(
            label: 'Kedua payudara (bilateral)',
            isSelected: currentAnswer == 'Bilateral',
            onTap: () {
              setState(() {
                _jawaban.setJawaban(11, 'Bilateral');
              });
            },
          ),
        ],
      );
    } else {
      // Pertanyaan 12: Pilihan Ganda 3 Opsi ukuran benjolan disusun ATAS-BAWAH (Column)
      final currentAnswer = _jawaban.getJawaban(12);
      return Column(
        children: [
          _buildOptionButton(
            label: '≤ 2 cm',
            isSelected: currentAnswer == '<=2',
            onTap: () {
              setState(() {
                _jawaban.setJawaban(12, '<=2');
              });
            },
          ),
          const SizedBox(height: 12),
          _buildOptionButton(
            label: '> 2 cm ≤ 5 cm',
            isSelected: currentAnswer == '2-5',
            onTap: () {
              setState(() {
                _jawaban.setJawaban(12, '2-5');
              });
            },
          ),
          const SizedBox(height: 12),
          _buildOptionButton(
            label: '> 5 cm',
            isSelected: currentAnswer == '>5',
            onTap: () {
              setState(() {
                _jawaban.setJawaban(12, '>5');
              });
            },
          ),
        ],
      );
    }
  }

  /// Tombol Opsi Jawaban Sesuai Figma
  /// Belum dipilih: latar putih, border tipis abu-rose, teks abu-abu
  /// Terpilih: latar terisi rose tua (#D98B8F), teks putih
  Widget _buildOptionButton({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? _optionSelectedRose : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? _optionSelectedRose : _optionBorderRose,
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _optionSelectedRose.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : _optionTextGrey,
          ),
        ),
      ),
    );
  }

  /// Daftar Teks 12 Pertanyaan (Isi teks tetap persis seperti semula)
  String _getQuestionText(int index) {
    switch (index) {
      case 1:
        return '1. Berapa usia Anda saat ini?';
      case 2:
        return '2. Apakah Anda memiliki riwayat keluarga (ibu, saudara perempuan) yang pernah menderita kanker payudara?';
      case 3:
        return '3. Apakah Anda pernah mengalami penyakit atau kelainan pada payudara sebelumnya?';
      case 4:
        return '4. Apakah Anda pernah merasakan nyeri atau rasa tidak nyaman pada payudara?';
      case 5:
        return '5. Apakah Anda pernah merasakan adanya benjolan pada payudara?';
      case 6:
        return '6. Apakah Anda pernah merasakan adanya benjolan pada area ketiak?';
      case 7:
        return '7. Apakah terdapat perubahan bentuk atau ukuran payudara secara tiba-tiba?';
      case 8:
        return '8. Apakah terdapat cairan yang keluar dari puting (selain ASI), terutama cairan yang bercampur darah?';
      case 9:
        return '9. Apakah terdapat perubahan pada puting, seperti tertarik ke dalam (retraksi)?';
      case 10:
        return '10. Apakah terdapat luka atau perubahan tekstur kulit pada payudara seperti kulit jeruk (peau d\'orange)?';
      case 11:
        return '11. Apakah terdapat kelainan pada payudara? Jika ya, pada sisi mana kelainan tersebut ditemukan?';
      case 12:
        return '12. Apakah terdapat benjolan? Jika ya, seberapa besar ukuran benjolan yang Anda rasakan pada payudara?';
      default:
        return '';
    }
  }
}
