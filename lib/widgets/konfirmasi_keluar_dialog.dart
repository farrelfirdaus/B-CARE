import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../screens/login_screen.dart';
import '../services/auth_service.dart';
import '../services/auth_session.dart';

bool _sedangProses = false;

/// Menampilkan dialog konfirmasi keluar dari aplikasi B-Care
Future<bool> showKonfirmasiKeluar(BuildContext context) async {
  if (!context.mounted) return false;

  final result = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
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
                'Keluar Aplikasi?',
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
                'Apakah Anda yakin ingin keluar?',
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

/// Fungsi terpadu konfirmasi dan keluar aplikasi:
/// a. jika flag lokal _sedangProses true, return;
/// b. set _sedangProses = true, lalu bungkus seluruh isi fungsi dengan try { ... } finally { _sedangProses = false; };
/// c. tampilkan dialog konfirmasi dengan showDialog(context: context, useRootNavigator: true); jika bukan true, return;
/// d. set AuthSession.sedangKeluarAplikasi = true, lalu jalankan logout dengan timeout 3 detik; jika gagal/timeout, tetap lanjut ke e;
/// e. di Android: await SystemNavigator.pop(); delay 300ms, lalu exit(0) sebagai cadangan; di iOS: reset flag lalu pushAndRemoveUntil ke Selamat Datang.
Future<void> konfirmasiDanKeluarAplikasi(BuildContext context) async {
  debugPrint('[Keluar] konfirmasiDanKeluarAplikasi dipanggil');
  if (_sedangProses) {
    debugPrint('[Keluar] Diabaikan: _sedangProses bernilai true');
    return;
  }
  _sedangProses = true;

  try {
    debugPrint('[Keluar] Menampilkan dialog konfirmasi');
    final shouldExit = await showKonfirmasiKeluar(context);
    debugPrint('[Keluar] Hasil dialog konfirmasi: $shouldExit');
    if (!shouldExit) {
      debugPrint('[Keluar] Pengguna membatalkan keluar');
      return;
    }

    debugPrint('[Keluar] Pengguna memilih Ya, Keluar. Menandai sedangKeluarAplikasi = true');
    AuthSession.instance.sedangKeluarAplikasi = true;

    debugPrint('[Keluar] Memulai AuthService.logout() dengan batas waktu 3 detik');
    try {
      await AuthService.logout().timeout(
        const Duration(seconds: 3),
        onTimeout: () {
          debugPrint('[Keluar] AuthService.logout() timeout setelah 3 detik');
        },
      );
    } catch (e) {
      debugPrint('[Keluar] Error AuthService.logout(): $e');
    }
    debugPrint('[Keluar] Logout selesai atau timeout, melanjutkan penutupan aplikasi');

    if (defaultTargetPlatform == TargetPlatform.android) {
      debugPrint('[Keluar] Platform Android: memanggil SystemNavigator.pop()');
      await SystemNavigator.pop();
      await Future.delayed(const Duration(milliseconds: 300));
      debugPrint('[Keluar] Platform Android: memanggil exit(0) sebagai cadangan');
      exit(0);
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      debugPrint('[Keluar] Platform iOS: reset sedangKeluarAplikasi dan pushAndRemoveUntil LoginScreen');
      AuthSession.instance.sedangKeluarAplikasi = false;
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    } else {
      debugPrint('[Keluar] Platform desktop/lain: memanggil SystemNavigator.pop() dan exit(0)');
      await SystemNavigator.pop();
      await Future.delayed(const Duration(milliseconds: 300));
      exit(0);
    }
  } finally {
    _sedangProses = false;
    debugPrint('[Keluar] Selesai alur konfirmasiDanKeluarAplikasi, _sedangProses di-reset ke false');
  }
}
