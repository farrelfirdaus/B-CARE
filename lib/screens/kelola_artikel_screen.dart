import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/artikel_model.dart';
import '../services/artikel_service.dart';
import 'artikel_form_screen.dart';
import 'artikel_pratinjau_screen.dart';

/// Pilihan filter status artikel
enum _FilterStatus { semua, draft, dipublikasikan }

/// Halaman Kelola Artikel di sisi Petugas (Admin)
class KelolaArtikelScreen extends StatefulWidget {
  const KelolaArtikelScreen({super.key});

  @override
  State<KelolaArtikelScreen> createState() => _KelolaArtikelScreenState();
}

class _KelolaArtikelScreenState extends State<KelolaArtikelScreen> {
  static const Color _primaryPink = Color(0xFFD9536B);
  static const Color _cardBorderColor = Color(0xFFEBE6E7);
  static const Color _textDark = Color(0xFF222222);
  static const Color _textGrey = Color(0xFF757575);

  final TextEditingController _searchController = TextEditingController();
  _FilterStatus _selectedFilter = _FilterStatus.semua;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Menampilkan dialog konfirmasi hapus artikel
  void _confirmDelete(BuildContext context, ArtikelModel artikel) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Hapus Artikel',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: _textDark,
          ),
        ),
        content: Text(
          'Hapus artikel ini?',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: const Color(0xFF444444),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(
              'Batal',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: _textGrey,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              Provider.of<ArtikelService>(context, listen: false)
                  .hapusArtikel(artikel.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Artikel dihapus'),
                  backgroundColor: Color(0xFFD32F2F),
                  behavior: SnackBarBehavior.floating,
                  duration: Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Hapus',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final artikelService = Provider.of<ArtikelService>(context);
    final allArticles = artikelService.daftarArtikel;

    // Filter teks pencarian (case-insensitive) & filter chip status
    final query = _searchController.text.trim().toLowerCase();
    final filtered = allArticles.where((item) {
      final matchesQuery =
          query.isEmpty || item.judul.toLowerCase().contains(query);

      final matchesFilter = switch (_selectedFilter) {
        _FilterStatus.semua => true,
        _FilterStatus.draft => item.status == 'Draft',
        _FilterStatus.dipublikasikan => item.status == 'Dipublikasikan',
      };

      return matchesQuery && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. AppBar pill pink penuh
            _buildPillAppBar(context),

            const SizedBox(height: 12),

            // 2. Search bar rounded abu-abu muda
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildSearchBar(),
            ),

            const SizedBox(height: 12),

            // 3. 3 Chip filter: Semua, Draft, Dipublikasikan
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: _buildFilterChips(),
            ),

            const SizedBox(height: 12),

            // 4. ListView hasil filter atau teks "Artikel tidak ditemukan"
            Expanded(
              child: filtered.isEmpty
                  ? _buildEmptyState()
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return _buildArtikelCard(context, item);
                      },
                    ),
            ),
          ],
        ),
      ),
      // FloatingActionButton pink dengan icon "+"
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const ArtikelFormScreen(),
            ),
          );
        },
        backgroundColor: _primaryPink,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  /// 1. AppBar pill pink penuh
  PreferredSizeWidget _buildPillAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(68),
      child: SafeArea(
        bottom: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _primaryPink,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: _primaryPink.withAlpha(80),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Material(
                color: Colors.white,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: _primaryPink,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'Kelola Artikel',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// 2. Search bar rounded berwarna abu-abu muda dengan icon kaca pembesar dan hint "Cari judul artikel...."
  Widget _buildSearchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.poppins(
          fontSize: 13.5,
          color: _textDark,
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          hintText: 'Cari judul artikel....',
          hintStyle: GoogleFonts.poppins(
            fontSize: 13,
            color: const Color(0xFFAAAAAA),
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF757575),
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: _textGrey,
                  onPressed: () {
                    _searchController.clear();
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: InputBorder.none,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(
              color: _primaryPink,
              width: 1.4,
            ),
          ),
        ),
      ),
    );
  }

  /// 3. 3 chip filter sejajar: "Semua", "Draft", "Dipublikasikan"
  /// Sesuai instruksi spesifik:
  /// disusun dalam satu Row dengan lebar sama (Expanded, jarak antar chip 8 dp) supaya rapi
  Widget _buildFilterChips() {
    return Row(
      children: [
        Expanded(
          child: _buildFilterChipItem(
            label: 'Semua',
            status: _FilterStatus.semua,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildFilterChipItem(
            label: 'Draft',
            status: _FilterStatus.draft,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildFilterChipItem(
            label: 'Dipublikasikan',
            status: _FilterStatus.dipublikasikan,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChipItem({
    required String label,
    required _FilterStatus status,
  }) {
    final bool isActive = _selectedFilter == status;

    // Aktif: abu-abu solid dengan teks putih
    // Tidak aktif: pink pucat/solid dengan teks pink
    final Color bgColor = isActive ? const Color(0xFF6B6B70) : const Color(0xFFFFF0F3);
    final Color textColor = isActive ? Colors.white : _primaryPink;
    final Border? border = isActive
        ? null
        : Border.all(color: const Color(0xFFF3CBD4), width: 1);

    return InkWell(
      onTap: () {
        setState(() {
          _selectedFilter = status;
        });
      },
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: border,
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withAlpha(25),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.poppins(
            fontSize: 11.5,
            fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }

  /// 4. Card per artikel
  Widget _buildArtikelCard(BuildContext context, ArtikelModel artikel) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9FB), // Abu-abu muda rounded
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cardBorderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Tap card di luar tombol membuka Pratinjau
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ArtikelPratinjauScreen(artikel: artikel),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kiri: thumbnail gambar artikel rounded (sekitar 85x85)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 85,
                    height: 85,
                    child: _buildThumbnailImage(artikel),
                  ),
                ),

                const SizedBox(width: 12),

                // Kanan: judul, badge status pill pink pucat teks merah, baris tanggal, & 2 tombol icon
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Judul (bold, maksimal 2 baris)
                      Text(
                        artikel.judul,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: _textDark,
                          height: 1.25,
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Badge status kecil berbentuk pill berwarna pink pucat dengan teks merah
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F3),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFF3CBD4),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          artikel.status,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFD32F2F),
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Baris bawah: Icon kalender + tanggal di kiri, 2 tombol icon bulat di pojok kanan bawah
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 11,
                            color: _textGrey,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              artikel.tanggal,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                color: _textGrey,
                              ),
                            ),
                          ),

                          // 2 Tombol icon bulat abu-abu: pensil merah (edit) & tempat sampah merah (hapus)
                          _buildCircularIconButton(
                            icon: Icons.edit_outlined,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ArtikelFormScreen(artikel: artikel),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          _buildCircularIconButton(
                            icon: Icons.delete_outline_rounded,
                            onTap: () {
                              _confirmDelete(context, artikel);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Tombol icon bulat abu-abu dengan icon merah (edit / hapus)
  Widget _buildCircularIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: const Color(0xFFEEEEEE),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(
            icon,
            size: 16,
            color: const Color(0xFFD32F2F),
          ),
        ),
      ),
    );
  }

  /// State kosong
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF0F3),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 40,
                color: _primaryPink,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Artikel tidak ditemukan',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Helper untuk merender thumbnail artikel secara cerdas (Asset, Network, File, Fallback)
  Widget _buildThumbnailImage(ArtikelModel artikel) {
    final String gbr = artikel.gambar.trim();

    if (gbr.isEmpty) {
      return Container(
        color: const Color(0xFFFBE4E8),
        child: const Icon(
          Icons.article_rounded,
          color: _primaryPink,
        ),
      );
    }

    if (artikel.gambarDariFile) {
      return Image.file(
        File(gbr),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          color: const Color(0xFFFBE4E8),
          child: const Icon(
            Icons.broken_image_rounded,
            color: Colors.grey,
          ),
        ),
      );
    }

    if (gbr.startsWith('http://') || gbr.startsWith('https://')) {
      return Image.network(
        gbr,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: const Color(0xFFF3CBD4).withAlpha(80),
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: _primaryPink,
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => Container(
          color: const Color(0xFFFBE4E8),
          child: const Icon(
            Icons.article_rounded,
            color: _primaryPink,
          ),
        ),
      );
    }

    // Default: Asset Image
    return Image.asset(
      gbr,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) {
        final fallback = gbr.replaceAll('.png', '.jpeg');
        return Image.asset(
          fallback,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => Container(
            color: const Color(0xFFFBE4E8),
            child: const Icon(
              Icons.article_rounded,
              color: _primaryPink,
            ),
          ),
        );
      },
    );
  }
}
