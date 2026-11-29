import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;

import 'skrining_statistik_service.dart';

/// Service untuk membuat dan membagikan dokumen Excel (.xlsx) Laporan Skrining B-CARE
class LaporanExcelService {
  LaporanExcelService._();

  /// Membuat dokumen Excel Laporan Skrining dan membuka dialog share / simpan
  static Future<void> unduhDanBagikanExcel({
    required List<LaporanKasusModel> semuaKasus,
    required String periodeLabel,
    required String periodeKey,
  }) async {
    if (semuaKasus.isEmpty) {
      throw Exception('Belum ada data pada periode ini');
    }

    final workbook = xlsio.Workbook();
    final worksheet = workbook.worksheets[0];
    worksheet.name = 'Laporan Skrining';

    final now = DateTime.now();
    final tanggalCetak = DateFormat('dd/MM/yyyy HH:mm').format(now);

    // 1. Header Judul & Metadata Laporan
    worksheet.getRangeByName('A1:H1').merge();
    final titleCell = worksheet.getRangeByName('A1');
    titleCell.setText('LAPORAN HASIL SKRINING KANKER PAYUDARA - B-CARE');
    titleCell.cellStyle.fontSize = 13;
    titleCell.cellStyle.bold = true;
    titleCell.cellStyle.fontColor = '#7A2A45';
    titleCell.cellStyle.hAlign = xlsio.HAlignType.center;

    worksheet.getRangeByName('A2:H2').merge();
    final subCell = worksheet.getRangeByName('A2');
    subCell.setText('Periode: $periodeLabel | Tanggal Cetak: $tanggalCetak WIB');
    subCell.cellStyle.fontSize = 10;
    subCell.cellStyle.fontColor = '#666666';
    subCell.cellStyle.hAlign = xlsio.HAlignType.center;

    // 2. Tabel Ringkasan (Keterangan, Jumlah, Persen)
    final totalKasus = semuaKasus.length;
    final stadiumAwalCount = semuaKasus.where((k) => !k.berisiko).length;
    final stadiumLanjutCount = semuaKasus.where((k) => k.berisiko).length;

    final persenAwal = totalKasus > 0
        ? (stadiumAwalCount / totalKasus * 100).toStringAsFixed(1)
        : '0.0';
    final persenLanjut = totalKasus > 0
        ? (stadiumLanjutCount / totalKasus * 100).toStringAsFixed(1)
        : '0.0';

    worksheet.getRangeByName('A4').setText('Ringkasan Skrining');
    worksheet.getRangeByName('A4').cellStyle.bold = true;
    worksheet.getRangeByName('A4').cellStyle.fontColor = '#7A2A45';

    final ringkasanHeaders = ['Keterangan', 'Jumlah', 'Persen'];
    for (int col = 0; col < ringkasanHeaders.length; col++) {
      final cell = worksheet.getRangeByIndex(5, col + 1);
      cell.setText(ringkasanHeaders[col]);
      cell.cellStyle.bold = true;
      cell.cellStyle.fontColor = '#7A2A45';
      cell.cellStyle.backColor = '#FCE4EA';
      cell.cellStyle.hAlign = col == 0 ? xlsio.HAlignType.left : xlsio.HAlignType.center;
    }

    final ringkasanData = [
      ['Total Skrining', '$totalKasus Kasus', '100%'],
      ['Stadium Awal (Aman)', '$stadiumAwalCount Kasus', '$persenAwal%'],
      ['Stadium Lanjut (Risiko)', '$stadiumLanjutCount Kasus', '$persenLanjut%'],
    ];

    for (int r = 0; r < ringkasanData.length; r++) {
      final rowIdx = 6 + r;
      for (int c = 0; c < 3; c++) {
        final cell = worksheet.getRangeByIndex(rowIdx, c + 1);
        cell.setText(ringkasanData[r][c]);
        cell.cellStyle.fontSize = 10;
        cell.cellStyle.hAlign = c == 0 ? xlsio.HAlignType.left : xlsio.HAlignType.center;
      }
    }

    final summaryRange = worksheet.getRangeByName('A5:C8');
    summaryRange.cellStyle.borders.all.lineStyle = xlsio.LineStyle.thin;
    summaryRange.cellStyle.borders.all.color = '#F3C6D2';

    // 3. Tabel Rincian Kasus
    const detailStartRow = 10;
    worksheet.getRangeByIndex(detailStartRow, 1).setText('Rincian Kasus Pasien ($totalKasus Data)');
    worksheet.getRangeByIndex(detailStartRow, 1).cellStyle.bold = true;
    worksheet.getRangeByIndex(detailStartRow, 1).cellStyle.fontColor = '#7A2A45';

    final detailHeaders = [
      'No',
      'Nama',
      'Usia',
      'Jenis Kelamin',
      'Alamat',
      'No HP',
      'Tgl Skrining',
      'Hasil'
    ];

    final headerRow = detailStartRow + 1;
    for (int col = 0; col < detailHeaders.length; col++) {
      final cell = worksheet.getRangeByIndex(headerRow, col + 1);
      cell.setText(detailHeaders[col]);
      cell.cellStyle.bold = true;
      cell.cellStyle.fontColor = '#7A2A45';
      cell.cellStyle.backColor = '#FCE4EA';
      cell.cellStyle.hAlign = (col == 0 || col == 2 || col == 6 || col == 7)
          ? xlsio.HAlignType.center
          : xlsio.HAlignType.left;
    }

    for (int i = 0; i < semuaKasus.length; i++) {
      final item = semuaKasus[i];
      final rIdx = headerRow + 1 + i;
      final tglStr = DateFormat('dd/MM/yy').format(item.tanggalSkrining);

      final rowValues = [
        '${i + 1}',
        item.namaDisplay,
        item.usiaDisplay,
        item.jenisKelaminDisplay,
        item.alamatDisplay,
        item.noHpDisplay,
        tglStr,
        item.hasilLabel,
      ];

      for (int c = 0; c < rowValues.length; c++) {
        final cell = worksheet.getRangeByIndex(rIdx, c + 1);
        cell.setText(rowValues[c]);
        cell.cellStyle.fontSize = 9.5;
        cell.cellStyle.hAlign = (c == 0 || c == 2 || c == 6 || c == 7)
            ? xlsio.HAlignType.center
            : xlsio.HAlignType.left;
        if (c == 7) {
          cell.cellStyle.bold = true;
          cell.cellStyle.fontColor = item.berisiko ? '#7A2A45' : '#9E314D';
        }
      }
    }

    final detailRange = worksheet.getRangeByIndex(
      headerRow,
      1,
      headerRow + semuaKasus.length,
      detailHeaders.length,
    );
    detailRange.cellStyle.borders.all.lineStyle = xlsio.LineStyle.thin;
    detailRange.cellStyle.borders.all.color = '#F3C6D2';

    // 4. Penyesuaian Lebar Kolom
    worksheet.setColumnWidthInPixels(1, 45);  // No
    worksheet.setColumnWidthInPixels(2, 160); // Nama
    worksheet.setColumnWidthInPixels(3, 60);  // Usia
    worksheet.setColumnWidthInPixels(4, 110); // Jenis Kelamin
    worksheet.setColumnWidthInPixels(5, 230); // Alamat
    worksheet.setColumnWidthInPixels(6, 120); // No HP
    worksheet.setColumnWidthInPixels(7, 95);  // Tgl Skrining
    worksheet.setColumnWidthInPixels(8, 85);  // Hasil

    // 5. Simpan dan bagikan file .xlsx
    final List<int> bytes = workbook.saveAsStream();
    workbook.dispose();

    final cleanKey = periodeKey.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
    final fileName = 'Laporan_Skrining_$cleanKey.xlsx';
    final outputDir = await getTemporaryDirectory();
    final file = File('${outputDir.path}/$fileName');

    await file.writeAsBytes(bytes, flush: true);

    final xFile = XFile(
      file.path,
      name: fileName,
      mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );

    await Share.shareXFiles(
      [xFile],
      subject: 'Laporan Skrining B-CARE ($periodeLabel)',
      text: 'Laporan Hasil Skrining Kanker Payudara - Sistem B-CARE ($periodeLabel)',
    );
  }
}
