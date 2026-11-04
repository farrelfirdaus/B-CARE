import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/back_circle_button.dart';
import '../widgets/pink_blob_background.dart';

/// Halaman Kebijakan Privasi Aplikasi B-CARE
class KebijakanPrivasiScreen extends StatelessWidget {
  const KebijakanPrivasiScreen({super.key});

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
                  'Kebijakan Privasi',
                  style: GoogleFonts.poppins(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: _crimson,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Kenali bagaimana B-CARE menjaga dan menggunakan informasi milikmu.',
                  style: GoogleFonts.poppins(
                    fontSize: 13.5,
                    color: _subtitleGrey,
                    height: 1.45,
                  ),
                ),

                const SizedBox(height: 24),

                // 3. Daftar Materi (11 Bagian)
                _buildSectionCard(
                  number: '1',
                  title: 'Pendahuluan',
                  content:
                      'B-CARE berkomitmen untuk menghargai dan melindungi hak privasi setiap pengguna. Kebijakan Privasi ini menjelaskan jenis informasi yang kami kumpulkan saat Anda menggunakan aplikasi, cara kami memproses dan menyimpannya, serta hak yang Anda miliki atas data pribadi Anda.',
                ),

                _buildSectionCard(
                  number: '2',
                  title: 'Informasi yang Dikumpulkan',
                  content:
                      'Kami mengumpulkan informasi yang Anda berikan secara langsung saat berinteraksi dengan aplikasi, antara lain:\n'
                      '• Informasi Identitas Akun: nama depan, nama belakang, alamat email, dan nomor handphone yang Anda daftarkan.\n'
                      '• Foto Profil: foto yang Anda pilih secara sukarela untuk dipasang pada akun Anda.\n'
                      '• Konten Komunitas: cerita, tulisan, dan komentar yang Anda bagikan di forum komunitas.',
                ),

                _buildSectionCard(
                  number: '3',
                  title: 'Penggunaan Informasi',
                  content:
                      'Informasi yang kami kumpulkan digunakan untuk keperluan operasional aplikasi, meliputi:\n'
                      '• Mengidentifikasi dan memverifikasi identitas Anda saat masuk ke akun.\n'
                      '• Menampilkan nama dan foto Anda di halaman profil serta forum komunitas.\n'
                      '• Mengirimkan notifikasi pengingat jadwal atau pembaruan yang relevan dengan akun Anda.\n'
                      '• Membantu tim pengelola dalam memberikan dukungan saat Anda melaporkan kendala teknis.',
                ),

                _buildSectionCard(
                  number: '4',
                  title: 'Informasi pada Fitur Komunitas',
                  content:
                      'Harap diperhatikan bahwa cerita, postingan, dan komentar yang Anda publikasikan di fitur Komunitas B-CARE dapat dilihat dan dibaca oleh anggota komunitas lainnya. Kami menyarankan Anda untuk tidak mencantumkan informasi yang bersifat sangat rahasia atau sensitif seperti nomor KTP, alamat rumah lengkap, atau nomor rekening di postingan umum.',
                ),

                _buildSectionCard(
                  number: '5',
                  title: 'Informasi Kesehatan Pengguna',
                  content:
                      'Data terkait pengisian kuesioner skrining mandiri, catatan tanggal SADARI, atau catatan jadwal kemoterapi/kontrol yang Anda masukkan disimpan untuk membantu Anda memantau riwayat kesehatan pribadi secara teratur. Data ini tidak disebarluaskan ke ruang publik komunitas.',
                ),

                _buildSectionCard(
                  number: '6',
                  title: 'Penyimpanan dan Keamanan Data',
                  content:
                      'Data akun Anda disimpan pada basis data cloud server yang terhubung dengan akun Anda dan pada penyimpanan lokal perangkat Anda. Kami berusaha sebaik mungkin menerapkan langkah-langkah kehati-hatian yang wajar untuk mencegah akses tidak sah, pengubahan, atau kebocoran data. Anda juga diharapkan menjaga kerahasiaan kata sandi akun pada perangkat Anda.',
                ),

                _buildSectionCard(
                  number: '7',
                  title: 'Pembagian Informasi kepada Pihak Ketiga',
                  content:
                      'B-CARE tidak menjual, menyewakan, atau memperdagangkan data pribadi pengguna kepada pihak ketiga atau pengiklan mana pun. Kami hanya dapat meneruskan data jika diwajibkan secara sah oleh peraturan perundang-undangan atau perintah resmi dari pihak berwenang.',
                ),

                _buildSectionCard(
                  number: '8',
                  title: 'Hak Pengguna atas Data Pribadi',
                  content:
                      'Sebagai pengguna, Anda memiliki hak penuh untuk:\n'
                      '• Melihat dan memeriksa data pribadi yang terdaftar pada akun Anda.\n'
                      '• Mengubah atau memperbarui nama lengkap, nomor handphone, dan foto profil melalui menu Edit Profil.\n'
                      '• Mengatur preferensi izin penggunaan data analitik pada menu Pengaturan Privasi.',
                ),

                _buildSectionCard(
                  number: '9',
                  title: 'Penghapusan Akun dan Data',
                  content:
                      'Anda berhak menghapus akun Anda kapan saja melalui menu Pengaturan Privasi & Keamanan. Saat akun dihapus, data profil dan catatan akun Anda akan dihapus dari sistem sesuai dengan prosedur operasional aplikasi.',
                ),

                _buildSectionCard(
                  number: '10',
                  title: 'Perubahan Kebijakan Privasi',
                  content:
                      'Kami dapat memperbarui Kebijakan Privasi ini dari waktu ke waktu guna menyesuaikan dengan pembaruan fitur atau ketentuan hukum yang berlaku. Setiap perubahan akan diumumkan di dalam aplikasi B-CARE.',
                ),

                _buildSectionCard(
                  number: '11',
                  title: 'Kontak Pengelola B-CARE',
                  content:
                      'Jika Anda memiliki pertanyaan, klarifikasi, atau kekhawatiran terkait pengelolaan data dan privasi Anda di B-CARE, silakan hubungi tim kami melalui menu Bantuan aplikasi atau melalui email: privacy@bcare.id.',
                ),

                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Komponen Kartu Konten Kebijakan Privasi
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

