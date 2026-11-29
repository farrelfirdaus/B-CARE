import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import 'auth_session.dart';
import 'preference_service.dart';
import 'skrining_statistik_service.dart';

/// Service untuk membuat dan membagikan dokumen PDF Laporan Skrining B-CARE
class LaporanPdfService {
  LaporanPdfService._();

  static const PdfColor _maroonColor = PdfColor.fromInt(0xFF7A2A45);
  static const PdfColor _pinkBgColor = PdfColor.fromInt(0xFFFCE4EA);
  static const PdfColor _borderColor = PdfColor.fromInt(0xFFF3C6D2);
  static const PdfColor _textDarkColor = PdfColor.fromInt(0xFF222222);
  static const PdfColor _textMutedColor = PdfColor.fromInt(0xFF666666);

  /// Membuat dokumen PDF Laporan Skrining dan membuka dialog share / simpan
  static Future<void> unduhDanBagikanPdf({
    required List<LaporanKasusModel> semuaKasus,
    required String periodeLabel,
    required String periodeKey,
  }) async {
    if (semuaKasus.isEmpty) {
      throw Exception('Belum ada data pada periode ini');
    }

    // 1. Muat aset logo B-CARE jika tersedia
    pw.MemoryImage? logoImage;
    try {
      final logoBytes = await rootBundle.load('assets/images/logo_bcare.png');
      logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());
    } catch (_) {
      try {
        final logoBytes = await rootBundle.load('assets/logo_b.png');
        logoImage = pw.MemoryImage(logoBytes.buffer.asUint8List());
      } catch (_) {
        // Abaikan jika aset gagal dimuat, akan fallback teks
      }
    }

    // 2. Tentukan nama petugas yang sedang login
    String namaPetugas = AuthSession.instance.nama?.trim() ?? '';
    if (namaPetugas.isEmpty) {
      await PreferenceService.instance.ensureUserLoaded();
      final user = PreferenceService.instance.currentUser;
      if (user.fullName.isNotEmpty && user.fullName != 'Pengguna') {
        namaPetugas = user.fullName;
      }
    }
    if (namaPetugas.isEmpty) {
      namaPetugas = '(Nama petugas)';
    }

    final now = DateTime.now();
    final tanggalCetak = DateFormat('dd/MM/yyyy HH:mm').format(now);

    // 3. Hitung ringkasan statistik dari kumpulan kasus yang sama
    final totalKasus = semuaKasus.length;
    final stadiumAwalCount = semuaKasus.where((k) => !k.berisiko).length;
    final stadiumLanjutCount = semuaKasus.where((k) => k.berisiko).length;

    final persenAwal = totalKasus > 0
        ? (stadiumAwalCount / totalKasus * 100).toStringAsFixed(1)
        : '0.0';
    final persenLanjut = totalKasus > 0
        ? (stadiumLanjutCount / totalKasus * 100).toStringAsFixed(1)
        : '0.0';

    // 4. Bangun dokumen PDF (A4 Landscape, margin hemat ruang)
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        header: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      if (logoImage != null)
                        pw.Container(
                          width: 38,
                          height: 38,
                          margin: const pw.EdgeInsets.only(right: 10),
                          child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                        )
                      else
                        pw.Container(
                          width: 32,
                          height: 32,
                          margin: const pw.EdgeInsets.only(right: 10),
                          decoration: const pw.BoxDecoration(
                            color: _maroonColor,
                            shape: pw.BoxShape.circle,
                          ),
                          alignment: pw.Alignment.center,
                          child: pw.Text(
                            'B',
                            style: pw.TextStyle(
                              color: PdfColors.white,
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'LAPORAN HASIL SKRINING',
                            style: pw.TextStyle(
                              color: _maroonColor,
                              fontWeight: pw.FontWeight.bold,
                              fontSize: 14,
                              letterSpacing: 0.5,
                            ),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            'Kanker Payudara - Sistem B-CARE',
                            style: const pw.TextStyle(
                              color: _textMutedColor,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Periode: $periodeLabel',
                        style: pw.TextStyle(
                          color: _textDarkColor,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 9.5,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Tanggal Cetak: $tanggalCetak WIB',
                        style: const pw.TextStyle(
                          color: _textMutedColor,
                          fontSize: 8.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Container(
                height: 2,
                color: _maroonColor,
              ),
              pw.SizedBox(height: 10),
            ],
          );
        },
        footer: (pw.Context context) {
          return pw.Column(
            children: [
              pw.SizedBox(height: 6),
              pw.Container(height: 0.5, color: _borderColor),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Dokumen ini bersifat rahasia dan hanya untuk keperluan internal. Dibuat otomatis oleh sistem B-CARE.',
                    style: const pw.TextStyle(
                      color: _textMutedColor,
                      fontSize: 7.5,
                    ),
                  ),
                  pw.Text(
                    'Halaman ${context.pageNumber} dari ${context.pagesCount}',
                    style: pw.TextStyle(
                      color: _maroonColor,
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 8,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
        build: (pw.Context context) {
          return [
            // TABEL RINGKASAN
            pw.Text(
              'Ringkasan Skrining',
              style: pw.TextStyle(
                color: _maroonColor,
                fontWeight: pw.FontWeight.bold,
                fontSize: 10.5,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Table(
              border: pw.TableBorder.all(color: _borderColor, width: 0.6),
              columnWidths: const {
                0: pw.FlexColumnWidth(3),
                1: pw.FlexColumnWidth(2),
                2: pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: _pinkBgColor),
                  children: [
                    _buildCell('Keterangan', isHeader: true),
                    _buildCell('Jumlah', isHeader: true, alignCenter: true),
                    _buildCell('Persen', isHeader: true, alignCenter: true),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _buildCell('Total Skrining'),
                    _buildCell('$totalKasus Kasus', alignCenter: true),
                    _buildCell('100%', alignCenter: true),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _buildCell('Stadium Awal (Aman)'),
                    _buildCell('$stadiumAwalCount Kasus', alignCenter: true),
                    _buildCell('$persenAwal%', alignCenter: true),
                  ],
                ),
                pw.TableRow(
                  children: [
                    _buildCell('Stadium Lanjut (Risiko)'),
                    _buildCell('$stadiumLanjutCount Kasus', alignCenter: true),
                    _buildCell('$persenLanjut%', alignCenter: true),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 14),

            // TABEL RINCIAN KASUS
            pw.Text(
              'Rincian Kasus Pasien ($totalKasus Data)',
              style: pw.TextStyle(
                color: _maroonColor,
                fontWeight: pw.FontWeight.bold,
                fontSize: 10.5,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Table(
              border: pw.TableBorder.all(color: _borderColor, width: 0.6),
              columnWidths: const {
                0: pw.FixedColumnWidth(26), // No
                1: pw.FlexColumnWidth(2.2), // Nama
                2: pw.FixedColumnWidth(38), // Usia
                3: pw.FixedColumnWidth(68), // Jenis Kelamin
                4: pw.FlexColumnWidth(3.0), // Alamat
                5: pw.FixedColumnWidth(85), // No HP
                6: pw.FixedColumnWidth(68), // Tgl Skrining
                7: pw.FixedColumnWidth(55), // Hasil
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: _pinkBgColor),
                  repeat: true,
                  children: [
                    _buildCell('No', isHeader: true, alignCenter: true),
                    _buildCell('Nama', isHeader: true),
                    _buildCell('Usia', isHeader: true, alignCenter: true),
                    _buildCell('Jenis Kelamin', isHeader: true),
                    _buildCell('Alamat', isHeader: true),
                    _buildCell('No HP', isHeader: true),
                    _buildCell('Tgl Skrining', isHeader: true, alignCenter: true),
                    _buildCell('Hasil', isHeader: true, alignCenter: true),
                  ],
                ),
                ...semuaKasus.asMap().entries.map((entry) {
                  final index = entry.key + 1;
                  final item = entry.value;
                  final tglStr = DateFormat('dd/MM/yy').format(item.tanggalSkrining);
                  final isLanjut = item.berisiko;

                  return pw.TableRow(
                    children: [
                      _buildCell('$index', alignCenter: true),
                      _buildCell(item.namaDisplay),
                      _buildCell(item.usiaDisplay, alignCenter: true),
                      _buildCell(item.jenisKelaminDisplay),
                      _buildCell(item.alamatDisplay),
                      _buildCell(item.noHpDisplay),
                      _buildCell(tglStr, alignCenter: true),
                      pw.Container(
                        alignment: pw.Alignment.center,
                        padding: const pw.EdgeInsets.symmetric(vertical: 3, horizontal: 4),
                        child: pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: pw.BoxDecoration(
                            color: isLanjut ? _maroonColor : _pinkBgColor,
                            borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                          ),
                          child: pw.Text(
                            item.hasilLabel,
                            style: pw.TextStyle(
                              fontSize: 7.5,
                              fontWeight: pw.FontWeight.bold,
                              color: isLanjut ? PdfColors.white : _maroonColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
            pw.SizedBox(height: 16),

            // KOLOM TANDA TANGAN PETUGAS
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.end,
              children: [
                pw.Container(
                  width: 170,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Text(
                        'Petugas Pemeriksa,',
                        style: const pw.TextStyle(
                          color: _textDarkColor,
                          fontSize: 9,
                        ),
                      ),
                      pw.SizedBox(height: 38),
                      pw.Text(
                        namaPetugas,
                        style: pw.TextStyle(
                          color: _maroonColor,
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 9.5,
                        ),
                        textAlign: pw.TextAlign.center,
                      ),
                      pw.Container(
                        width: 140,
                        height: 0.8,
                        color: _maroonColor,
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Petugas B-CARE',
                        style: const pw.TextStyle(
                          color: _textMutedColor,
                          fontSize: 7.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ];
        },
      ),
    );

    // 5. Simpan file PDF ke direktori sementara
    final cleanKey = periodeKey.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final fileName = 'Laporan_Skrining_$cleanKey.pdf';
    final outputDir = await getTemporaryDirectory();
    final file = File('${outputDir.path}/$fileName');

    final bytes = await doc.save();
    await file.writeAsBytes(bytes);

    // 6. Buka sheet share_plus bawaan perangkat
    final xFile = XFile(
      file.path,
      name: fileName,
      mimeType: 'application/pdf',
    );

    await Share.shareXFiles(
      [xFile],
      subject: 'Laporan Skrining B-CARE ($periodeLabel)',
      text: 'Laporan Hasil Skrining Kanker Payudara - Sistem B-CARE ($periodeLabel)',
    );
  }

  static pw.Widget _buildCell(
    String text, {
    bool isHeader = false,
    bool alignCenter = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 8 : 7.5,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? _maroonColor : _textDarkColor,
        ),
        textAlign: alignCenter ? pw.TextAlign.center : pw.TextAlign.left,
      ),
    );
  }
}
