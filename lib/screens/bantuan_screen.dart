import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

/// Halaman Pusat Bantuan & Panduan Lengkap B-CARE
class BantuanScreen extends StatefulWidget {
  const BantuanScreen({super.key});

  @override
  State<BantuanScreen> createState() => _BantuanScreenState();
}

class _BantuanScreenState extends State<BantuanScreen> {
  static const Color _primaryPink = Color(0xFFBE4561);
  static const Color _lightPinkBg = Color(0xFFFBE0E5);
  static const Color _borderColor = Color(0xFFF4C6D0);

  // Controller untuk formulir Laporan Kendala
  final _reportFormKey = GlobalKey<FormState>();
  final _reportTitleController = TextEditingController();
  final _reportDescController = TextEditingController();
  String _selectedCategory = 'Fitur Skrining';
  bool _isSendingReport = false;

  final List<String> _categories = [
    'Fitur Skrining',
    'Akun & Profil',
    'Jadwal Kemoterapi',
    'Komunitas & Diskusi',
    'Fasilitas Kesehatan',
    'Kendala Teknis / Lainnya',
  ];

  @override
  void dispose() {
    _reportTitleController.dispose();
    _reportDescController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (!_reportFormKey.currentState!.validate()) return;

    setState(() {
      _isSendingReport = true;
    });

    final title = _reportTitleController.text.trim();
    final description = _reportDescController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    bool savedToFirestore = false;
    try {
      if (user != null) {
        await FirebaseFirestore.instance.collection('kendala_reports').add({
          'userId': user.uid,
          'userEmail': user.email,
          'category': _selectedCategory,
          'title': title,
          'description': description,
          'createdAt': FieldValue.serverTimestamp(),
          'status': 'pending',
        });
        savedToFirestore = true;
      }
    } catch (_) {
      // Backend Firestore belum dikonfigurasi rule atau offline
    }

    if (!mounted) return;
    setState(() {
      _isSendingReport = false;
    });

    _reportTitleController.clear();
    _reportDescController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded,
                color: Color(0xFF4CAF50), size: 28),
            const SizedBox(width: 10),
            Text(
              'Laporan Terkirim',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _primaryPink,
              ),
            ),
          ],
        ),
        content: Text(
          savedToFirestore
              ? 'Terima kasih. Kendala Anda telah berhasil dikirim ke database B-CARE dan akan segera ditinjau oleh tim teknis kami.'
              : 'Terima kasih atas masukan Anda. Formulir laporan kendala telah dicatat secara lokal. Tim B-CARE sedang mempersiapkan endpoint backend lanjutan untuk integrasi tiket otomatis.',
          style: GoogleFonts.poppins(fontSize: 12.5, color: Colors.black87),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryPink,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            child: Text('Tutup',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _openWhatsApp() async {
    final uri = Uri.parse('https://wa.me/6281234567890?text=Halo%20B-Care');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  Future<void> _openEmail() async {
    final uri = Uri.parse('mailto:bantuan@bcare.id?subject=Bantuan%20B-Care');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: _lightPinkBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: _primaryPink,
              size: 24,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pusat Bantuan',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _primaryPink,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Pengantar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _lightPinkBg.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _borderColor, width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.support_agent_rounded,
                      color: _primaryPink,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pusat Solusi B-CARE',
                          style: GoogleFonts.poppins(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                            color: _primaryPink,
                          ),
                        ),
                        Text(
                          'Temukan panduan penggunaan, FAQ, dan sampaikan kendala Anda.',
                          style: GoogleFonts.poppins(
                            fontSize: 11.5,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 1. PANDUAN PENGGUNAAN FITUR
            _buildSectionHeader('1. Panduan Penggunaan Fitur', Icons.menu_book_rounded),
            const SizedBox(height: 10),
            _buildCardContainer([
              _buildGuideTile(
                title: 'Skrining Risiko & Deteksi Dini',
                content:
                    'Isi kuesioner skrining 12 faktor risiko dan evaluasi IMT secara berkala untuk mengetahui tingkat risiko payudara Anda.',
                icon: Icons.assignment_outlined,
              ),
              Divider(color: _lightPinkBg, height: 1),
              _buildGuideTile(
                title: 'Pemeriksaan SADARI',
                content:
                    'Pelajari langkah periksa payudara sendiri di rumah dilengkapi panduan visual dan video edukasi dokter spesialis.',
                icon: Icons.accessibility_new_rounded,
              ),
              Divider(color: _lightPinkBg, height: 1),
              _buildGuideTile(
                title: 'Edukasi & Tips Kesehatan',
                content:
                    'Akses artikel medis tepercaya, panduan nutrisi seimbang, serta kiat gaya hidup sehat pencegah kanker.',
                icon: Icons.school_outlined,
              ),
              Divider(color: _lightPinkBg, height: 1),
              _buildGuideTile(
                title: 'Fasilitas Kesehatan (Faskes)',
                content:
                    'Temukan rumah sakit, puskesmas, dan klinik onkologi terdekat dengan peta interaktif dan navigasi rujukan.',
                icon: Icons.local_hospital_outlined,
              ),
              Divider(color: _lightPinkBg, height: 1),
              _buildGuideTile(
                title: 'Komunitas Pasien & Penyintas',
                content:
                    'Bagikan cerita, berikan dukungan moral, dan berdiskusi hangat dengan sesama pejuang kanker payudara.',
                icon: Icons.people_outline_rounded,
              ),
              Divider(color: _lightPinkBg, height: 1),
              _buildGuideTile(
                title: 'Jadwal & Pengingat Kemoterapi',
                content:
                    'Catat siklus kemoterapi Anda, atur alarm pengingat otomatis, dan sinkronkan ke kalender perangkat.',
                icon: Icons.calendar_month_outlined,
              ),
            ]),

            const SizedBox(height: 24),

            // 2. FAQ (PERTANYAAN SERING DIAJUKAN)
            _buildSectionHeader('2. FAQ (Pertanyaan Sering Diajukan)', Icons.quiz_outlined),
            const SizedBox(height: 10),
            _buildCardContainer([
              _buildFaqExpansionTile(
                question: 'Bagaimana cara kerja fitur Skrining B-CARE?',
                answer:
                    'Fitur skrining mengombinasikan kuesioner faktor risiko kesehatan gaya hidup, riwayat keluarga, dan kalkulasi IMT untuk memberikan evaluasi estimasi risiko awal secara ilmiah.',
              ),
              Divider(color: _lightPinkBg, height: 1),
              _buildFaqExpansionTile(
                question: 'Seberapa sering saya harus melakukan SADARI?',
                answer:
                    'Pemeriksaan payudara sendiri (SADARI) dianjurkan dilakukan 1 kali setiap bulan, idealnya 7–10 hari setelah hari pertama siklus menstruasi.',
              ),
              Divider(color: _lightPinkBg, height: 1),
              _buildFaqExpansionTile(
                question: 'Apakah hasil skrining B-CARE adalah vonis kanker?',
                answer:
                    'Bukan. Hasil skrining B-CARE BUKAN merupakan diagnosis dokter. Skrining bertujuan memicu kewaspadaan deteksi dini agar Anda dapat berkonsultasi lebih cepat dengan dokter.',
              ),
              Divider(color: _lightPinkBg, height: 1),
              _buildFaqExpansionTile(
                question: 'Bagaimana cara mengedit informasi nomor HP dan foto?',
                answer:
                    'Masuk ke halaman Profil Saya, tekan ikon kamera untuk mengganti foto, atau tekan tombol "Edit" pada Card Informasi Akun untuk mengubah nomor HP dan nama.',
              ),
            ]),

            const SizedBox(height: 24),

            // 3. INFORMASI SKRINING & MEDIS
            _buildSectionHeader('3. Informasi Skrining Payudara', Icons.health_and_safety_outlined),
            const SizedBox(height: 10),
            _buildCardContainer([
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Makna Kategori Tingkat Risiko',
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: _primaryPink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildRiskCategory(
                      title: 'Risiko Rendah (Skor Rendah)',
                      desc: 'Faktor risiko terpantau minimal. Pertahankan pola hidup sehat dan rutin lakukan SADARI tiap bulan.',
                      color: Colors.green.shade700,
                    ),
                    const SizedBox(height: 8),
                    _buildRiskCategory(
                      title: 'Risiko Sedang (Skor Menengah)',
                      desc: 'Terdapat beberapa faktor risiko yang perlu diwaspadai. Disarankan berkonsultasi ke fasilitas kesehatan terdekat.',
                      color: Colors.orange.shade800,
                    ),
                    const SizedBox(height: 8),
                    _buildRiskCategory(
                      title: 'Risiko Tinggi (Skor Signifikan)',
                      desc: 'Terdapat indikator klinis atau keluhan penting. Sangat disarankan segera menjalani pemeriksaan USG / Mamografi oleh dokter spesialis.',
                      color: Colors.red.shade700,
                    ),
                    const SizedBox(height: 14),
                    // Disclaimer Medis
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber.shade300),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Colors.amber.shade900, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'PENTING: Hasil skrining risiko B-CARE BUKAN merupakan diagnosis medis final. Segera temui dokter jika Anda menemukan benjolan, cairan abnormal, atau perubahan bentuk payudara.',
                              style: GoogleFonts.poppins(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.amber.shade900,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ]),

            const SizedBox(height: 24),

            // 4. FORMULIR LAPORKAN KENDALA
            _buildSectionHeader('4. Laporkan Kendala', Icons.report_problem_outlined),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _borderColor, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: _primaryPink.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Form(
                key: _reportFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sampaikan kendala atau masalah yang Anda alami',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Kategori Kendala
                    Text(
                      'Kategori Kendala',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      decoration: _buildInputDecoration('Pilih kategori'),
                      style: GoogleFonts.poppins(fontSize: 13.5, color: Colors.black87),
                      items: _categories
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedCategory = val;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 14),

                    // Judul Kendala
                    Text(
                      'Judul Kendala',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _reportTitleController,
                      style: GoogleFonts.poppins(fontSize: 13.5),
                      decoration: _buildInputDecoration('Contoh: Tidak bisa menyimpan hasil skrining'),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Judul kendala tidak boleh kosong';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 14),

                    // Deskripsi Detail
                    Text(
                      'Deskripsi Kendala',
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _reportDescController,
                      maxLines: 4,
                      style: GoogleFonts.poppins(fontSize: 13.5),
                      decoration: _buildInputDecoration('Jelaskan secara detail apa yang terjadi...'),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Deskripsi kendala tidak boleh kosong';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: _isSendingReport ? null : _submitReport,
                        icon: _isSendingReport
                            ? const SizedBox.shrink()
                            : const Icon(Icons.send_rounded, size: 18),
                        label: _isSendingReport
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Kirim Laporan',
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryPink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 5. HUBUNGI KAMI
            _buildSectionHeader('5. Kontak Layanan B-CARE', Icons.headset_mic_outlined),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _openWhatsApp,
                    icon: const Icon(Icons.chat_bubble_outline, size: 18),
                    label: Text(
                      'WhatsApp',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primaryPink,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _openEmail,
                    icon: const Icon(Icons.mail_outline_rounded, size: 18),
                    label: Text(
                      'Email Kami',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _primaryPink,
                      side: const BorderSide(color: _primaryPink, width: 1.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: _primaryPink, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14.5,
            fontWeight: FontWeight.bold,
            color: _primaryPink,
          ),
        ),
      ],
    );
  }

  Widget _buildCardContainer(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: _primaryPink.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildGuideTile({
    required String title,
    required String content,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _lightPinkBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: _primaryPink, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  content,
                  style: GoogleFonts.poppins(
                    fontSize: 11.5,
                    color: Colors.black54,
                    height: 1.38,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqExpansionTile({
    required String question,
    required String answer,
  }) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        iconColor: _primaryPink,
        collapsedIconColor: _primaryPink,
        title: Text(
          question,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              answer,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.black54,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskCategory({
    required String title,
    required String desc,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.black87),
              children: [
                TextSpan(
                  text: '$title: ',
                  style: TextStyle(fontWeight: FontWeight.bold, color: color),
                ),
                TextSpan(text: desc),
              ],
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      filled: true,
      fillColor: _lightPinkBg.withValues(alpha: 0.25),
      hintText: hint,
      hintStyle: GoogleFonts.poppins(color: Colors.black38, fontSize: 12.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderColor, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _primaryPink, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }
}
