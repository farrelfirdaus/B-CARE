import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/back_circle_button.dart';
import '../widgets/pink_blob_background.dart';

/// Halaman Syarat & Ketentuan Penggunaan Aplikasi B-CARE
class SyaratKetentuanScreen extends StatelessWidget {
  const SyaratKetentuanScreen({super.key});

  static const Color _crimson = Color(0xFFD32F2F);
  static const Color _maroon = Color(0xFF6E2A3A);
  static const Color _subtitleGrey = Color(0xFF757575);
  static const Color _darkGrey = Color(0xFF4A4A4A);
  static const Color _lightPinkBg = Color(0xFFFBE0E5);
  static const Color _borderColor = Color(0xFFF4C6D0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: PinkBlobBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),

                // 1. Header: Tombol Back Lingkaran & Dekorasi Hati
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const BackCircleButton(),
                    Image.asset(
                      'assets/images/dekor_hati_garis.png',
                      width: 90,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          Image.asset(
                        'assets/images/dekor_hati_garis.png.png',
                        width: 90,
                        fit: BoxFit.contain,
                        errorBuilder: (ctx, err, stack) =>
                            const SizedBox(width: 90),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // 2. Judul Utama & Deskripsi
                Text(
                  'Syarat & Ketentuan',
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: _crimson,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Panduan menggunakan B-CARE dengan nyaman dan bertanggung jawab.',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    color: _subtitleGrey,
                    height: 1.45,
                  ),
                ),

                const SizedBox(height: 24),

                // 3. Daftar Materi (10 Bagian)
                _buildSectionCard(
                  number: '1',
                  title: 'Penerimaan Ketentuan',
                  content:
                      'Dengan mengunduh, mendaftar, atau menggunakan aplikasi B-CARE, Anda menyatakan telah membaca, memahami, dan menyetujui seluruh isi Syarat & Ketentuan ini. Apabila Anda tidak menyetujui salah satu bagian ketentuan, mohon untuk tidak melanjutkan penggunaan aplikasi ini.',
                ),

                _buildSectionCard(
                  number: '2',
                  title: 'Pendaftaran dan Akun Pengguna',
                  content:
                      '• Pengguna wajib memberikan data yang benar, akurat, dan dapat dipertanggungjawabkan saat melakukan pendaftaran akun.\n'
                      '• Anda bertanggung jawab penuh untuk menjaga kerahasiaan kata sandi serta keamanan akun Anda sendiri.\n'
                      '• Akun B-CARE bersifat pribadi dan tidak boleh dipinjamkan, dialihkan, atau diperjualbelikan kepada orang lain tanpa izin pengelola.',
                ),

                _buildSectionCard(
                  number: '3',
                  title: 'Penggunaan Aplikasi',
                  content:
                      'Aplikasi B-CARE dirancang untuk memfasilitasi edukasi deteksi dini kanker payudara, pencatatan skrining SADARI, pemantauan indeks massa tubuh (IMT), dan sarana saling mendukung sesama pejuang kesehatan. Anda setuju untuk menggunakan aplikasi hanya untuk tujuan yang sah dan tidak melanggar hukum serta norma yang berlaku.',
                ),

                _buildSectionCard(
                  number: '4',
                  title: 'Fitur Komunitas',
                  content:
                      '• Komunitas B-CARE adalah ruang aman untuk saling berbagi cerita, pengalaman, dan semangat positif.\n'
                      '• Dilarang keras mengunggah konten yang mengandung kebencian, SARA, kata kasar, pornografi, pelecehan, atau merendahkan orang lain.\n'
                      '• Dilarang menyebarkan iklan, promosi produk komersial, spam, tautan mencurigakan, atau informasi kontak pribadi untuk tujuan penjualan.\n'
                      '• Setiap postingan yang melanggar aturan dapat ditinjau, disembunyikan, atau dihapus oleh moderator demi kenyamanan bersama.',
                ),

                _buildSectionCard(
                  number: '5',
                  title: 'Informasi Kesehatan dan Edukasi',
                  content:
                      'Seluruh materi artikel, panduan SADARI, kuesioner skrining mandiri, dan tips kesehatan yang disajikan di aplikasi B-CARE ditujukan semata-mata untuk tujuan edukasi dan peningkatan kesadaran dini. Informasi ini BUKAN pengganti diagnosis medis resmi, konsultasi dokter, atau perawatan medis langsung oleh tenaga kesehatan profesional.',
                ),

                _buildSectionCard(
                  number: '6',
                  title: 'Hak dan Kewajiban Pengguna',
                  content:
                      '• Hak: Anda berhak menggunakan seluruh fitur aplikasi yang tersedia, mengelola data profil, serta menyampaikan keluhan atau pertanyaan kepada tim pengelola.\n'
                      '• Kewajiban: Anda wajib menjaga ketertiban, menghormati privasi sesama pengguna, tidak menyalahgunakan sistem, serta mematuhi seluruh panduan yang berlaku di B-CARE.',
                ),

                _buildSectionCard(
                  number: '7',
                  title: 'Keamanan Penggunaan',
                  content:
                      'Anda dilarang mencoba merusak, membobol, mengotak-atik sistem, memodifikasi aplikasi secara ilegal, atau mengakses data pengguna lain tanpa hak. Pastikan Anda selalu menggunakan aplikasi versi resmi yang disediakan oleh pengelola B-CARE.',
                ),

                _buildSectionCard(
                  number: '8',
                  title: 'Penanganan Pelanggaran',
                  content:
                      'Pengelola B-CARE berhak mengambil tindakan tegas terhadap pelanggaran Syarat & Ketentuan ini, meliputi teguran, penghapusan konten postingan atau komentar, pembatasan akses fitur, hingga penonaktifan akun secara sepihak jika ditemukan pelanggaran yang merugikan pengguna lain atau komunitas.',
                ),

                _buildSectionCard(
                  number: '9',
                  title: 'Perubahan Ketentuan',
                  content:
                      'Pengelola B-CARE dapat memperbarui atau mengubah Syarat & Ketentuan ini sewaktu-waktu sesuai perkembangan aplikasi dan regulasi yang berlaku. Perubahan akan diinformasikan melalui aplikasi. Dengan tetap menggunakan aplikasi setelah pembaruan, Anda dianggap menyetujui ketentuan yang baru.',
                ),

                _buildSectionCard(
                  number: '10',
                  title: 'Kontak Pengelola B-CARE',
                  content:
                      'Apabila Anda memiliki pertanyaan, saran, atau masukan mengenai Syarat & Ketentuan ini, Anda dapat menghubungi tim pengelola melalui menu Bantuan di aplikasi atau mengirimkan email resmi ke: support@bcare.id.',
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Komponen Kartu Konten Syarat & Ketentuan
  Widget _buildSectionCard({
    required String number,
    required String title,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFBE4561).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris Nomor & Judul Bagian
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Nomor Bagian dalam Lingkaran Pink
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: _lightPinkBg,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      number,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _maroon,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Judul Bagian Berwarna Merah Marun
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _maroon,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Penjelasan Berwarna Abu-Abu Gelap
            Text(
              content,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: _darkGrey,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

