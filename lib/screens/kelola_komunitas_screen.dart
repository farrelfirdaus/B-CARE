import 'package:flutter/material.dart';
import 'home_feed_screen.dart';

export 'home_feed_screen.dart';

/// Halaman Kelola Komunitas di sisi Petugas (Admin)
/// Menampilkan antarmuka yang persis sama dengan Komunitas User (HomeFeedScreen)
/// dengan mode admin aktif (isAdmin: true) untuk pengelolaan konten (hapus postingan & akses laporan).
class KelolaKomunitasScreen extends StatelessWidget {
  const KelolaKomunitasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomeFeedScreen(
      isAdmin: true,
      bottomNavigationBar: SizedBox.shrink(),
    );
  }
}
