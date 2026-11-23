import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/edit_profil_screen.dart';
import '../services/preference_service.dart';

/// Memeriksa kelengkapan identitas pengguna sebelum memulai alur skrining.
/// Jika belum lengkap, menampilkan pop-up peringatan dan mengembalikan false.
/// Jika data belum selesai dimuat, menunggu sinkronisasi terlebih dahulu.
Future<bool> checkIdentitasLengkap(BuildContext context) async {
  // Pastikan data profil dari Firestore / lokal sudah selesai dimuat
  await PreferenceService.instance.ensureUserLoaded();

  if (!context.mounted) return false;

  final user = PreferenceService.instance.currentUser;
  if (user.isIdentitasLengkap) {
    return true;
  }

  // Tampilkan pop-up peringatan
  await showDialogLengkapiIdentitas(context);
  return false;
}

/// Menampilkan pop-up dialog "Lengkapi identitas terlebih dahulu"
Future<void> showDialogLengkapiIdentitas(BuildContext context) async {
  const Color primaryPink = Color(0xFFBE4561);

  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 6,
        backgroundColor: Colors.white,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Ikon Peringatan di dalam lingkaran pink
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFF0F3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.assignment_late_rounded,
                      color: primaryPink,
                      size: 32,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Judul Dialog (maksimal 2 baris)
                  Text(
                    'Lengkapi identitas terlebih dahulu',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2E2E2E),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Penjelasan (font size 13-14, line height ~1.4)
                  Text(
                    'Untuk dapat melanjutkan skrining risiko kanker payudara, Anda wajib melengkapi data identitas (NIK, tanggal lahir, jenis kelamin, alamat, dan nomor handphone).',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: const Color(0xFF6B6B6B),
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Tombol Aksi Tunggal: "Lengkapi sekarang" (full width, height 48, rounded 999, maxLines 1)
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditProfilScreen(
                              user: PreferenceService.instance.currentUser,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryPink,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: Text(
                        'Lengkapi sekarang',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tombol Tutup 'X' di pojok kanan atas (touch target >= 40x40, tooltip/semantics label "Tutup")
            Positioned(
              top: 8,
              right: 8,
              child: Semantics(
                label: 'Tutup',
                button: true,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF9E9E9E),
                      size: 20,
                    ),
                    tooltip: 'Tutup',
                    padding: EdgeInsets.zero,
                    splashRadius: 22,
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}
