import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import '../widgets/profile_header.dart';

/// Halaman Bantuan & FAQ Seputar Skrining & IMT (Layar F)
class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  Future<void> _openWhatsApp(BuildContext context) async {
    final uri = Uri.parse('https://wa.me/6281234567890?text=Halo%20B-Care');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Layanan WhatsApp B-Care: +62 812-3456-7890'),
              backgroundColor: AppColors.accentPink,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Layanan WhatsApp B-Care: +62 812-3456-7890'),
            backgroundColor: AppColors.accentPink,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _openEmail(BuildContext context) async {
    final uri = Uri.parse('mailto:bantuan@bcare.id?subject=Bantuan%20B-Care');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Email Resmi B-Care: bantuan@bcare.id'),
              backgroundColor: AppColors.accentPink,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email Resmi B-Care: bantuan@bcare.id'),
            backgroundColor: AppColors.accentPink,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const faqList = [
      _FaqItem(
        question: 'Bagaimana cara kerja fitur Skrining B-Care?',
        answer:
            'Fitur skrining mengombinasikan panduan periksa payudara sendiri (SADARI) dan kuesioner faktor risiko kesehatan untuk memberikan evaluasi deteksi dini serta status IMT Anda secara akurat.',
      ),
      _FaqItem(
        question: 'Bagaimana rumus penghitungan IMT (BMI)?',
        answer:
            'IMT dihitung dengan membagi Berat Badan (kg) dengan kuadrat Tinggi Badan (m²). Kategori standar Asia-Pasifik: Kurang (< 18.5), Normal (18.5 - 22.9), dan Berlebih (≥ 23).',
      ),
      _FaqItem(
        question: 'Seberapa sering saya sebaiknya melakukan skrining?',
        answer:
            'Skrining mandiri SADARI disarankan dilakukan 1 kali setiap bulan, tepatnya 7-10 hari setelah hari pertama menstruasi ketika jaringan payudara paling rileks.',
      ),
      _FaqItem(
        question: 'Apakah data hasil skrining saya dijamin aman?',
        answer:
            'Ya, seluruh catatan medis dan profil Anda dienkripsi secara aman sesuai standar privasi kesehatan dan tidak pernah dibagikan kepada pihak ketiga tanpa izin Anda.',
      ),
      _FaqItem(
        question: 'Apa langkah lanjutan jika skrining menunjukkan risiko?',
        answer:
            'Jangan cemas. Skrining adalah langkah pencegahan awal, bukan diagnosis final. B-Care akan menghubungkan Anda dengan menu "Faskes" untuk rujukan konsultasi medis lebih lanjut.',
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bodyWhite,
      body: Column(
        children: [
          // Header Gradasi Reusable
          ProfileHeader(
            title: 'Bantuan',
            onBack: () => Navigator.pop(context),
          ),

          // Konten FAQ & Hubungi Kami
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                const Text(
                  'Pertanyaan Sering Diajukan (FAQ)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryMaroonDark,
                  ),
                ),
                const SizedBox(height: 14),

                // 4–5 FAQ Items dengan ExpansionTile (Background lightPinkCard, radius 14)
                ...faqList.map(
                  (faq) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.lightPinkCard,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        dividerColor: Colors.transparent,
                      ),
                      child: ExpansionTile(
                        iconColor: AppColors.textMaroon,
                        collapsedIconColor: AppColors.textMaroon,
                        title: Text(
                          faq.question,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Text(
                              faq.answer,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: Colors.black54,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Card "Hubungi Kami" di Bagian Bawah
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.lightPinkCard.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.lightPinkCard,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Hubungi Kami',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryMaroonDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tim layanan B-Care siap membantu kendala penggunaan aplikasi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tombol WhatsApp & Email
                      Row(
                        children: [
                          // WhatsApp
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _openWhatsApp(context),
                              icon: const Icon(Icons.chat_bubble_outline, size: 18),
                              label: const Text(
                                'WhatsApp',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentPink,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          // Email
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _openEmail(context),
                              icon: const Icon(Icons.mail_outline_rounded, size: 18),
                              label: const Text(
                                'Email',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textMaroon,
                                side: const BorderSide(
                                  color: AppColors.textMaroon,
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({
    required this.question,
    required this.answer,
  });
}
