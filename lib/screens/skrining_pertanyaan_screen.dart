import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/skrining_model.dart';
import '../services/skrining_service.dart';
import '../theme/app_colors.dart';
import '../utils/imt_helper.dart';
import 'skrining_hasil_screen.dart';

/// Halaman Kuesioner Skrining Kanker Payudara (12 Pertanyaan)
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

  // Warna tema
  static const Color _primaryPink = Color(0xFFBD4560);
  static const Color _maroonDark = Color(0xFF6E2A3A);
  static const Color _activeBlue = Color(0xFF1976D2);
  static const Color _borderGrey = Color(0xFFD0D0D5);

  @override
  void initState() {
    super.initState();
    _usiaController.addListener(() {
      if (_currentQuestionIndex == 1) {
        setState(() {
          _jawaban.setJawaban(1, _usiaController.text.trim());
        });
      }
    });
  }

  @override
  void dispose() {
    _usiaController.dispose();
    super.dispose();
  }

  /// Apakah pertanyaan 11 relevan untuk ditampilkan
  bool get _shouldShowQ11 {
    final listQ = [5, 6, 7, 8, 9, 10];
    return listQ.any((q) => _jawaban.getJawaban(q) == 'Ya');
  }

  /// Apakah pertanyaan 12 relevan untuk ditampilkan
  bool get _shouldShowQ12 {
    return _jawaban.getJawaban(5) == 'Ya';
  }

  /// Mengecek apakah pertanyaan saat ini sudah dijawab
  bool get _isCurrentQuestionAnswered {
    return _jawaban.hasJawaban(_currentQuestionIndex);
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

  /// Menangani aksi saat tombol Lanjut ditekan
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
    final bool isAnswered = _isCurrentQuestionAnswered;
    final progress = _currentQuestionIndex / 12.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Progress Bar Tipis & Indikator X/12
            _buildProgressBarSection(progress),

            // 2. Konten Pertanyaan (Scrollable jika ada card IMT)
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Card Informasi IMT khusus pertanyaan nomor 1
                    if (_currentQuestionIndex == 1) ...[
                      _buildImtSummaryCard(),
                      const SizedBox(height: 16),
                    ],

                    // Judul "Skrining Kanker Payudara"
                    const Text(
                      'Skrining Kanker Payudara',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _maroonDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Card Pertanyaan
                    _buildQuestionCard(),
                  ],
                ),
              ),
            ),

            // 3. Tombol Lanjut di Bagian Bawah
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: _buildLanjutButton(isAnswered),
            ),
          ],
        ),
      ),
    );
  }

  /// AppBar rounded pink dengan tombol kembali
  PreferredSizeWidget _buildAppBar() {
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
            onTap: _handleBack,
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

  /// Section Progress Bar Tipis dengan teks X/12
  Widget _buildProgressBarSection(double progress) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$_currentQuestionIndex/12',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF555555),
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: const Color(0xFFE5E5EA),
              valueColor: const AlwaysStoppedAnimation<Color>(_maroonDark),
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightPinkCard.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFF3CBD4),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi IMT',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: _maroonDark,
            ),
          ),
          const SizedBox(height: 8),
          _buildImtSummaryRow('Tinggi Badan', '$tinggiStr cm'),
          const SizedBox(height: 4),
          _buildImtSummaryRow('Berat Badan', '$beratStr kg'),
          const SizedBox(height: 4),
          _buildImtSummaryRow('Indeks Masa Tubuh', imtStr),
          const SizedBox(height: 4),
          _buildImtSummaryRow('Keterangan', imtInfo.label,
              valueColor: imtInfo.color, isBold: true),
        ],
      ),
    );
  }

  Widget _buildImtSummaryRow(
    String label,
    String value, {
    Color valueColor = const Color(0xFF333333),
    bool isBold = false,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 145,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: Color(0xFF666666),
            ),
          ),
        ),
        const Text(
          ': ',
          style: TextStyle(fontSize: 12.5, color: Color(0xFF666666)),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }

  /// Card Putih Rounded Konten Pertanyaan
  Widget _buildQuestionCard() {
    return Container(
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
            color: _primaryPink.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Teks Pertanyaan
          Text(
            _getQuestionText(_currentQuestionIndex),
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF222222),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),

          // Opsi Jawaban Sesuai Jenis Pertanyaan
          _buildAnswerOptions(),
        ],
      ),
    );
  }

  /// Opsi Jawaban Berdasarkan Nomor Pertanyaan
  Widget _buildAnswerOptions() {
    if (_currentQuestionIndex == 1) {
      // Pertanyaan 1: Input angka Usia
      return TextField(
        controller: _usiaController,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Color(0xFF222222),
        ),
        decoration: InputDecoration(
          hintText: 'Masukkan usia Anda....Tahun',
          hintStyle: const TextStyle(
            fontSize: 13.5,
            color: Color(0xFFAAAAAA),
            fontWeight: FontWeight.normal,
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _borderGrey, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _primaryPink, width: 1.5),
          ),
        ),
      );
    } else if (_currentQuestionIndex >= 2 && _currentQuestionIndex <= 10) {
      // Pertanyaan 2 - 10: Pilihan Ya / Tidak
      final currentAnswer = _jawaban.getJawaban(_currentQuestionIndex);
      return Row(
        children: [
          Expanded(
            child: _buildOptionButton(
              label: 'Ya',
              isSelected: currentAnswer == 'Ya',
              onTap: () {
                setState(() {
                  _jawaban.setJawaban(_currentQuestionIndex, 'Ya');
                });
              },
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _buildOptionButton(
              label: 'Tidak',
              isSelected: currentAnswer == 'Tidak',
              onTap: () {
                setState(() {
                  _jawaban.setJawaban(_currentQuestionIndex, 'Tidak');
                });
              },
            ),
          ),
        ],
      );
    } else if (_currentQuestionIndex == 11) {
      // Pertanyaan 11: Pilihan Ganda 2 Opsi
      final currentAnswer = _jawaban.getJawaban(11);
      const opt1 = 'Salah satu payudara (unilateral)';
      const opt2 = 'Kedua payudara (bilateral)';
      return Column(
        children: [
          _buildOptionButton(
            label: opt1,
            isSelected: currentAnswer == opt1,
            onTap: () {
              setState(() {
                _jawaban.setJawaban(11, opt1);
              });
            },
          ),
          const SizedBox(height: 12),
          _buildOptionButton(
            label: opt2,
            isSelected: currentAnswer == opt2,
            onTap: () {
              setState(() {
                _jawaban.setJawaban(11, opt2);
              });
            },
          ),
        ],
      );
    } else {
      // Pertanyaan 12: Pilihan Ganda 3 Opsi
      final currentAnswer = _jawaban.getJawaban(12);
      const opt1 = '≤ 2 cm';
      const opt2 = '> 2 cm ≤ 5 cm';
      const opt3 = '> 5 cm';
      return Column(
        children: [
          _buildOptionButton(
            label: opt1,
            isSelected: currentAnswer == opt1,
            onTap: () {
              setState(() {
                _jawaban.setJawaban(12, opt1);
              });
            },
          ),
          const SizedBox(height: 12),
          _buildOptionButton(
            label: opt2,
            isSelected: currentAnswer == opt2,
            onTap: () {
              setState(() {
                _jawaban.setJawaban(12, opt2);
              });
            },
          ),
          const SizedBox(height: 12),
          _buildOptionButton(
            label: opt3,
            isSelected: currentAnswer == opt3,
            onTap: () {
              setState(() {
                _jawaban.setJawaban(12, opt3);
              });
            },
          ),
        ],
      );
    }
  }

  /// Tombol Opsi Jawaban (Rounded Outline default, Pink Solid saat dipilih)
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: isSelected ? _primaryPink : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? _primaryPink : _borderGrey,
            width: isSelected ? 1.5 : 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _primaryPink.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF333333),
          ),
        ),
      ),
    );
  }

  /// Tombol "Lanjut" (Outline abu-abu jika belum diisi, Biru solid jika aktif)
  Widget _buildLanjutButton(bool isAnswered) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: isAnswered
          ? ElevatedButton(
              onPressed: _handleLanjut,
              style: ElevatedButton.styleFrom(
                backgroundColor: _activeBlue,
                foregroundColor: Colors.white,
                elevation: 3,
                shadowColor: _activeBlue.withValues(alpha: 0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: const Text(
                'Lanjut',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
            )
          : OutlinedButton(
              onPressed: null,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: _borderGrey, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: const Text(
                'Lanjut',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFAAAAAA),
                ),
              ),
            ),
    );
  }

  /// Daftar Teks 12 Pertanyaan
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
