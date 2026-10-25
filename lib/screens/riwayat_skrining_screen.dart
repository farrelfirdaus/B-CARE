import 'package:flutter/material.dart';
import 'skrining_riwayat_screen.dart';

/// Halaman Riwayat Skrining untuk Pasien
/// Meneruskan ke [SkriningRiwayatScreen] yang terhubung langsung ke Firebase Firestore
class RiwayatSkriningScreen extends StatelessWidget {
  const RiwayatSkriningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SkriningRiwayatScreen();
  }
}
