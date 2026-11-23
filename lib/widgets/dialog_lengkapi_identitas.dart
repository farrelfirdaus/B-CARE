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
  const Color borderColor = Color(0xFFF4C6D0);

  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        elevation: 6,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ikon Peringatan
              Container(
                width: 58,
                height: 58,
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

              // Judul Dialog
              Text(
                'Lengkapi identitas terlebih dahulu',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2E2E2E),
                ),
              ),

              const SizedBox(height: 10),

              // Penjelasan
              Text(
                'Untuk dapat melanjutkan skrining risiko kanker payudara, Anda wajib melengkapi data identitas (NIK, tanggal lahir, jenis kelamin, dan alamat).',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  color: const Color(0xFF6B6B6B),
                  height: 1.45,
                ),
              ),

              const SizedBox(height: 22),

              // Tombol Aksi: "Nanti" & "Lengkapi sekarang"
              Row(
                children: [
                  // Tombol Nanti
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: 42,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF757575),
                          side: const BorderSide(
                            color: borderColor,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          'Nanti',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Tombol Lengkapi sekarang
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 42,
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
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: Text(
                          'Lengkapi sekarang',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
