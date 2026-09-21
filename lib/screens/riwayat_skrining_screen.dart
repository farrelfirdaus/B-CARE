import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/riwayat_skrining_model.dart';
import '../widgets/profile_header.dart';

/// Halaman Riwayat Skrining Kesehatan & IMT (Layar C)
class RiwayatSkriningScreen extends StatefulWidget {
  const RiwayatSkriningScreen({super.key});

  @override
  State<RiwayatSkriningScreen> createState() => _RiwayatSkriningScreenState();
}

class _RiwayatSkriningScreenState extends State<RiwayatSkriningScreen> {
  late List<RiwayatSkriningModel> _list;

  @override
  void initState() {
    super.initState();
    _list = RiwayatSkriningModel.getDummyList();
  }

  void _showDetailBottomSheet(RiwayatSkriningModel item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle Garis Kecil
              Center(
                child: Container(
                  width: 40,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Baris Judul & Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pemeriksaan #${item.id}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryMaroonDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.tanggal} • ${item.waktu}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: item.warnaBadgeBg,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      item.labelKategori,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: item.warnaBadgeTeks,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Detail Grid Item
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lightPinkCard.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    _buildDetailRow('Nilai IMT', '${item.imt} kg/m²'),
                    const Divider(height: 16),
                    _buildDetailRow('Berat / Tinggi', item.beratTinggi),
                    const Divider(height: 16),
                    _buildDetailRow('Tekanan Darah', item.tekananDarah),
                    const Divider(height: 16),
                    _buildDetailRow('Pemeriksaan SADARI', item.evaluasiSadari),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Saran Medis
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF9C4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFF176)),
                ),
                child: Text(
                  'Saran Medis: ${item.saranMedis}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF5D4037),
                    height: 1.4,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Tombol Tutup
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentPink,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'Tutup Detail',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: AppColors.textMaroon,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bodyWhite,
      body: Column(
        children: [
          // Header Gradasi Reusable
          ProfileHeader(
            title: 'Riwayat Skrining',
            onBack: () => Navigator.pop(context),
          ),

          // Konten List Riwayat
          Expanded(
            child: _list.isEmpty ? _buildEmptyState() : _buildHistoryList(),
          ),
        ],
      ),
    );
  }

  /// List Card Riwayat Skrining
  Widget _buildHistoryList() {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: _list.length,
      itemBuilder: (context, index) {
        final item = _list[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppColors.lightPinkCard,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _showDetailBottomSheet(item),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Kolom Kiri: Tanggal & Nilai IMT
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.tanggal,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'IMT: ${item.imt.toStringAsFixed(1)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textMaroon,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Pojok Kanan Card: Container Badge Kategori
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: item.warnaBadgeBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: item.warnaBadgeTeks.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        item.labelKategori,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: item.warnaBadgeTeks,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Empty State jika riwayat skrining kosong
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppColors.lightPinkCard,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 52,
                color: AppColors.paleAvatarBg,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Belum ada riwayat skrining',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
