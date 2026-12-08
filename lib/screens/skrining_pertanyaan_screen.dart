import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/pasien_skrining_model.dart';
import '../models/skrining_model.dart';
import '../services/pasien_skrining_service.dart';
import '../services/skrining_api_service.dart';
import '../services/skrining_repository.dart';
import '../services/skrining_service.dart';
import '../utils/imt_helper.dart';
import '../utils/skrining_helper.dart';
import '../services/auth_service.dart';
import '../theme/skrining_palette.dart';
import '../widgets/skrining_scaffold.dart';
import 'skrining_hasil_screen.dart';

/// Halaman Kuesioner Skrining Kanker Payudara (12 Pertanyaan)
/// Menggunakan SkriningScaffold sebagai layout template bersama untuk semua 12 halaman
class SkriningPertanyaanScreen extends StatefulWidget {
  final double beratBadan;
  final double tinggiBadan;
  final double nilaiIMT;
  final SkriningApiService? apiService;

  const SkriningPertanyaanScreen({
    super.key,
    required this.beratBadan,
    required this.tinggiBadan,
    required this.nilaiIMT,
    this.apiService,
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
  late final SkriningApiService _apiService =
      widget.apiService ?? SkriningApiService();
  bool _isLoading = false;

  // Warna-warna tema (menggunakan palet terpusat di lib/theme/skrining_palette.dart)
  static const SkriningPalette _palette = SkriningPalette.pertanyaan;
  static const Color _optionSelectedRose = Color(0xFFD98B8F);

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

  /// Pertanyaan 11 selalu ditampilkan agar seluruh data fitur model prediksi lengkap
  bool get _shouldShowQ11 => true;

  /// Pertanyaan 12 selalu ditampilkan agar seluruh data fitur model prediksi lengkap
  bool get _shouldShowQ12 => true;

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
    if (!_isCurrentQuestionAnswered || _isLoading) return;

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
    if (_isLoading) return;
    if (_currentQuestionIndex > 1) {
      final prevIndex = _getPreviousQuestionIndex(_currentQuestionIndex);
      setState(() {
        _currentQuestionIndex = prevIndex;
      });
    } else {
      Navigator.maybePop(context);
    }
  }

  /// Mengirim hasil jawaban ke backend Flask (KNN model) dan menyimpan riwayat
  Future<void> _selesaikanSkrining() async {
    // Pastikan seluruh 13 field jawaban lengkap sebelum memanggil API
    final usiaRaw = _jawaban.getJawaban(1) ?? _usiaController.text.trim();
    final int? usia = int.tryParse(usiaRaw.toString());
    final riwayatKeluarga = _jawaban.getJawaban(2);
    final riwayatPayudara = _jawaban.getJawaban(3);
    final nyeri = _jawaban.getJawaban(4);
    final benjolanPayudara = _jawaban.getJawaban(5);
    final benjolanKetiak = _jawaban.getJawaban(6);
    final perubahanBentuk = _jawaban.getJawaban(7);
    final cairanPuting = _jawaban.getJawaban(8);
    final perubahanPuting = _jawaban.getJawaban(9);
    final kelainanKulit = _jawaban.getJawaban(10);
    final statusLokalis = _jawaban.getJawaban(11);
    final ukuranTumor = _jawaban.getJawaban(12);

    if (usia == null ||
        riwayatKeluarga == null ||
        riwayatPayudara == null ||
        nyeri == null ||
        benjolanPayudara == null ||
        benjolanKetiak == null ||
        perubahanBentuk == null ||
        cairanPuting == null ||
        perubahanPuting == null ||
        kelainanKulit == null ||
        statusLokalis == null ||
        ukuranTumor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jawaban belum lengkap. Mohon isi semua pertanyaan.'),
        ),
      );
      return;
    }

    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    // Menampilkan dialog loading untuk mencegah klik ganda dan memberi feedback ke pengguna
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(_optionSelectedRose),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  'Menganalisis hasil skrining...',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF222222),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final Map<String, dynamic> data = {
      'imt': widget.nilaiIMT,
      'usia': usia,
      'riwayat_keluarga': riwayatKeluarga,
      'riwayat_payudara_sebelumnya': riwayatPayudara,
      'nyeri_payudara': nyeri,
      'benjolan_payudara': benjolanPayudara,
      'benjolan_ketiak': benjolanKetiak,
      'perubahan_bentuk_ukuran': perubahanBentuk,
      'cairan_puting': cairanPuting,
      'perubahan_puting': perubahanPuting,
      'kelainan_kulit': kelainanKulit,
      'status_lokalis': statusLokalis,
      'ukuran_tumor': ukuranTumor,
    };

    try {
      final int hasilKode = await _apiService.prediksi(data);

      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      // hasil_kode: 1 = berisiko true (Stadium Lanjut), 0 = berisiko false (Stadium Awal)
      final bool isBerisiko = (hasilKode == 1);

      final now = DateTime.now();
      final activeName = AuthService.activeUserName;
      final riwayatBaru = SkriningRiwayat(
        id: 'SKR-${now.millisecondsSinceEpoch}',
        nama: activeName,
        tanggal: now,
        berisiko: isBerisiko,
        jawaban: _jawaban.toMap(),
        beratBadan: widget.beratBadan,
        tinggiBadan: widget.tinggiBadan,
        nilaiIMT: widget.nilaiIMT,
      );

      if (!mounted) return;

      // Simpan ke Provider
      Provider.of<SkriningService>(context, listen: false)
          .tambahRiwayat(riwayatBaru);

      // Sinkronkan ke PasienSkriningService (Admin)
      final adminPasien = PasienSkriningModel(
        id: riwayatBaru.id,
        nama: riwayatBaru.nama,
        tanggal: riwayatBaru.tanggal,
        berisiko: riwayatBaru.berisiko,
        usia: int.tryParse(riwayatBaru.jawaban[1]?.toString() ?? '') ?? 25,
        beratBadan: riwayatBaru.beratBadan ?? 50.0,
        tinggiBadan: riwayatBaru.tinggiBadan ?? 160.0,
        imt: riwayatBaru.nilaiIMT ?? 20.0,
        jawaban: riwayatBaru.jawaban.map((k, v) => MapEntry(k, v?.toString() ?? '-')),
      );
      PasienSkriningService.instance.tambahPasien(adminPasien);

      // Simpan ke Firestore tanpa menunggu konfirmasi server
      unawaited(
        SkriningRepository().simpan(riwayatBaru).catchError((e) {
          debugPrint('Gagal menyimpan skrining ke Firestore: $e');
        }),
      );

      // Navigasi ke halaman Hasil Skrining
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => SkriningHasilScreen(
            berisiko: isBerisiko,
            tanggal: now,
            nama: activeName,
            riwayat: riwayatBaru,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }

      if (!mounted) return;

      _showErrorDialog();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Menampilkan dialog jika gagal terhubung ke server backend
  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.redAccent),
            const SizedBox(width: 8),
            Text(
              'Koneksi Gagal',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF222222),
              ),
            ),
          ],
        ),
        content: Text(
          'Tidak dapat terhubung ke server. Pastikan koneksi internet dan server aktif.',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: const Color(0xFF555555),
            height: 1.4,
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Tombol "Batal": terisi abu-abu kebiruan (#6B7280), teks putih bold
              ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B7280),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Batal',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Tombol "Coba Lagi": terisi salmon/rose, teks putih bold
              ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _selesaikanSkrining();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _optionSelectedRose,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Coba Lagi',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SkriningScaffold(
      currentQuestionIndex: _currentQuestionIndex,
      totalQuestions: 12,
      onBack: _handleBack,
      onLanjut: (_isCurrentQuestionAnswered && !_isLoading) ? _handleLanjut : null,
      isAnswered: _isCurrentQuestionAnswered,
      questionText: _getQuestionText(_currentQuestionIndex),
      questionBody: _buildAnswerOptions(),
      imtCard: _currentQuestionIndex == 1 ? _buildImtSummaryCard() : null,
      palette: _palette,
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
          color: _palette.cardBorder,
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
            borderSide: BorderSide(color: _palette.inputBorder, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: _palette.inputFocusBorder, width: 1.5),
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
          color: isSelected ? _palette.optionSelectedBg : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? _palette.optionSelectedBorder
                : _palette.optionBorder,
            width: 1.2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: _palette.optionSelectedBg.withValues(alpha: 0.25),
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
            color: isSelected ? _palette.optionSelectedText : _palette.optionText,
          ),
        ),
      ),
    );
  }

  /// Daftar Teks 12 Pertanyaan (diambil dari konstanta bersama di lib/utils/skrining_helper.dart)
  String _getQuestionText(int index) => getQuestionTextSkrining(index);
}
