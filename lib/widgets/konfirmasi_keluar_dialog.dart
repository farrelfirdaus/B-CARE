import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Menampilkan dialog konfirmasi keluar dari akun B-Care
Future<bool> showKonfirmasiKeluar(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      return Dialog(
        backgroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ikon logout di dalam lingkaran pink pucat 56 dp
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE3E8),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.logout_rounded,
                    size: 28,
                    color: Color(0xFFBD4560),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Judul
              Text(
                'Keluar dari B-Care?',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF484545),
                ),
              ),
              const SizedBox(height: 8),

              // Isi teks
              Text(
                'Anda akan keluar dari akun dan perlu masuk kembali untuk melanjutkan.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: const Color(0xFF636363),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // Dua tombol sejajar selebar sama (Expanded, jarak 12 dp)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFFBD4560),
                          side: const BorderSide(
                            color: Color(0xFFBD4560),
                            width: 1,
                          ),
                          shape: const StadiumBorder(),
                          padding: EdgeInsets.zero,
                          elevation: 0,
                        ),
                        child: Text(
                          'Batal',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: const Color(0xFFBD4560),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFBD4560),
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          padding: EdgeInsets.zero,
                          elevation: 0,
                        ),
                        child: Text(
                          'Ya, Keluar',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.white,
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

  return result ?? false;
}
