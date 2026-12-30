import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/health_record.dart';
import '../providers/report_provider.dart';
import '../providers/statistics_provider.dart';

class PdfReportService {
  PdfReportService._();

  static final PdfColor _forest = PdfColor.fromInt(0xFF24473E);

  static final PdfColor _sage = PdfColor.fromInt(0xFF789487);

  static final PdfColor _lightSage = PdfColor.fromInt(0xFFEDF3EF);

  static final PdfColor _textDark = PdfColor.fromInt(0xFF26352F);

  static final PdfColor _muted = PdfColor.fromInt(0xFF697970);

  static final PdfColor _border = PdfColor.fromInt(0xFFDCE5DF);

  // ==========================================
  // GENERATE PDF
  // ==========================================

  static Future<Uint8List> generate(
    HealthReportData report, {
    PdfPageFormat format = PdfPageFormat.a4,
  }) async {
    final pdf = pw.Document(
      title: 'Laporan Kesehatan Yuk Sehat',
      author: 'Yuk Sehat',
    );

    final statistics = report.statistics;

    final dailyRecords = _getLatestDailyRecords(report.healthRecords);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: format,

        margin: const pw.EdgeInsets.all(36),

        footer: (context) => _buildFooter(context, report),

        build: (context) => [
          _buildHeader(report),

          pw.SizedBox(height: 24),

          _buildSectionTitle('Ringkasan kesehatan mingguan'),

          pw.SizedBox(height: 6),

          pw.Text(
            'Rata-rata dihitung dari hari yang memiliki '
            'catatan pada masing-masing metrik.',
            style: pw.TextStyle(color: _muted, fontSize: 10),
          ),

          pw.SizedBox(height: 14),

          pw.Row(
            children: [
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'Hidrasi',
                  metric: statistics.water,
                  unit: 'ml',
                  decimals: 0,
                ),
              ),

              pw.SizedBox(width: 12),

              pw.Expanded(
                child: _buildMetricCard(
                  title: 'Durasi tidur',
                  metric: statistics.sleep,
                  unit: 'jam',
                  decimals: 1,
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 12),

          pw.Row(
            children: [
              pw.Expanded(
                child: _buildMetricCard(
                  title: 'Langkah kaki',
                  metric: statistics.steps,
                  unit: 'langkah',
                  decimals: 0,
                ),
              ),

              pw.SizedBox(width: 12),

              pw.Expanded(
                child: _buildMetricCard(
                  title: 'Aktivitas fisik',
                  metric: statistics.activity,
                  unit: 'menit',
                  decimals: 0,
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 24),

          _buildSectionTitle('Riwayat pengukuran kesehatan'),

          pw.SizedBox(height: 6),

          pw.Text(
            'Jumlah pengukuran: '
            '${report.healthRecords.length} catatan.',
            style: pw.TextStyle(fontSize: 10, color: _muted),
          ),

          pw.SizedBox(height: 4),

          pw.Text(
            'Tabel menampilkan pengukuran terakhir '
            'yang dicatat pada setiap hari.',
            style: pw.TextStyle(fontSize: 9, color: _muted),
          ),

          pw.SizedBox(height: 12),

          if (dailyRecords.isEmpty)
            _buildEmptyState(
              'Belum ada pengukuran kesehatan '
              'pada periode ini.',
            )
          else
            _buildHealthTable(dailyRecords),

          pw.SizedBox(height: 8),

          pw.Text(
            'BB: berat badan. TB: tinggi badan. '
            'TD: tekanan darah. '
            'Tanda (-) berarti data tidak tersedia.',
            style: pw.TextStyle(fontSize: 8, color: _muted),
          ),

          pw.SizedBox(height: 24),

          _buildSectionTitle('Catatan kesejahteraan'),

          pw.SizedBox(height: 12),

          pw.Row(
            children: [
              pw.Expanded(
                child: _buildCountCard(
                  title: 'Catatan mood',
                  count: report.moodCount,
                ),
              ),

              pw.SizedBox(width: 12),

              pw.Expanded(
                child: _buildCountCard(
                  title: 'Catatan gejala',
                  count: report.symptomCount,
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 16),

          _buildDisclaimer(),
        ],
      ),
    );

    return pdf.save();
  }

  // ==========================================
  // HEADER
  // ==========================================

  static pw.Widget _buildHeader(HealthReportData report) {
    final statistics = report.statistics;

    final dateFormat = DateFormat('dd/MM/yyyy');

    final start = dateFormat.format(statistics.periodStart);

    final end = dateFormat.format(statistics.periodEnd);

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: double.infinity,

          padding: const pw.EdgeInsets.all(20),

          decoration: pw.BoxDecoration(
            color: _forest,

            borderRadius: pw.BorderRadius.circular(12),
          ),

          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,

            children: [
              pw.Text(
                'Yuk Sehat',
                style: pw.TextStyle(
                  color: PdfColors.white,

                  fontSize: 26,

                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 6),

              pw.Text(
                'Laporan kesehatan pribadi',
                style: pw.TextStyle(color: PdfColors.white, fontSize: 12),
              ),

              pw.SizedBox(height: 16),

              pw.Text(
                'Periode: $start - $end',
                style: pw.TextStyle(color: PdfColors.white, fontSize: 10),
              ),
            ],
          ),
        ),

        pw.SizedBox(height: 10),

        pw.Text(
          'Dibuat pada: '
          '${DateFormat('dd/MM/yyyy HH:mm').format(report.generatedAt)}',
          style: pw.TextStyle(fontSize: 9, color: _muted),
        ),
      ],
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  static pw.Widget _buildSectionTitle(String title) {
    return pw.Row(
      children: [
        pw.Container(
          width: 4,
          height: 19,

          decoration: pw.BoxDecoration(
            color: _sage,

            borderRadius: pw.BorderRadius.circular(2),
          ),
        ),

        pw.SizedBox(width: 8),

        pw.Expanded(
          child: pw.Text(
            title,
            style: pw.TextStyle(
              color: _forest,

              fontSize: 15,

              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // METRIC CARD
  // ==========================================

  static pw.Widget _buildMetricCard({
    required String title,
    required WeeklyMetric metric,
    required String unit,
    required int decimals,
  }) {
    final average = metric.average;

    final hasData = average != null && average.isFinite;

    final value = hasData
        ? '${_formatNumber(average, decimals)} $unit'
        : 'Belum ada data';

    return pw.Container(
      padding: const pw.EdgeInsets.all(14),

      decoration: pw.BoxDecoration(
        color: _lightSage,

        borderRadius: pw.BorderRadius.circular(8),

        border: pw.Border.all(color: _border, width: 0.5),
      ),

      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,

        children: [
          pw.Text(title, style: pw.TextStyle(color: _muted, fontSize: 10)),

          pw.SizedBox(height: 8),

          pw.Text(
            value,
            style: pw.TextStyle(
              color: _forest,

              fontSize: hasData ? 18 : 12,

              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.SizedBox(height: 6),

          pw.Text(
            '${metric.recordedDays} dari 7 hari tercatat',
            style: pw.TextStyle(color: _muted, fontSize: 9),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HEALTH TABLE
  // ==========================================

  static pw.Widget _buildHealthTable(List<HealthRecord> records) {
    final rows = records.map((record) {
      return [
        DateFormat('dd/MM/yyyy\nHH:mm').format(record.recordedAt.toLocal()),

        _formatNumber(record.weight, 1),

        _formatNumber(record.height, 1),

        _formatNumber(record.bmi, 1),

        _formatBloodPressure(record),

        _formatNumber(record.heartRate, 0),

        _formatNumber(record.temperature, 1),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: [
        'Tanggal',
        'BB (kg)',
        'TB (cm)',
        'BMI',
        'TD (mmHg)',
        'Nadi (bpm)',
        'Suhu (C)',
      ],

      data: rows,

      headerDecoration: pw.BoxDecoration(color: _forest),

      headerStyle: pw.TextStyle(
        color: PdfColors.white,

        fontSize: 8,

        fontWeight: pw.FontWeight.bold,
      ),

      cellStyle: pw.TextStyle(color: _textDark, fontSize: 8),

      cellAlignment: pw.Alignment.center,

      cellPadding: const pw.EdgeInsets.all(7),

      oddRowDecoration: pw.BoxDecoration(color: _lightSage),

      border: pw.TableBorder.all(color: _border, width: 0.5),
    );
  }

  // ==========================================
  // LATEST DAILY RECORDS
  // ==========================================

  static List<HealthRecord> _getLatestDailyRecords(List<HealthRecord> records) {
    final byDate = <DateTime, HealthRecord>{};

    for (final record in records) {
      final localDate = record.recordedAt.toLocal();

      final date = DateTime(localDate.year, localDate.month, localDate.day);

      final existing = byDate[date];

      if (existing == null || record.recordedAt.isAfter(existing.recordedAt)) {
        byDate[date] = record;
      }
    }

    final result = byDate.values.toList();

    result.sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

    return result;
  }

  // ==========================================
  // COUNT CARD
  // ==========================================

  static pw.Widget _buildCountCard({
    required String title,
    required int count,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),

      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _border),

        borderRadius: pw.BorderRadius.circular(8),
      ),

      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,

        children: [
          pw.Text(title, style: pw.TextStyle(fontSize: 10, color: _muted)),

          pw.SizedBox(height: 8),

          pw.Text(
            '$count',
            style: pw.TextStyle(
              fontSize: 22,

              color: _forest,

              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.SizedBox(height: 4),

          pw.Text(
            'catatan tercatat',
            style: pw.TextStyle(fontSize: 9, color: _muted),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  static pw.Widget _buildEmptyState(String message) {
    return pw.Container(
      width: double.infinity,

      padding: const pw.EdgeInsets.all(16),

      decoration: pw.BoxDecoration(
        color: _lightSage,

        borderRadius: pw.BorderRadius.circular(8),
      ),

      child: pw.Text(
        message,

        textAlign: pw.TextAlign.center,

        style: pw.TextStyle(color: _muted, fontSize: 10),
      ),
    );
  }

  // ==========================================
  // DISCLAIMER
  // ==========================================

  static pw.Widget _buildDisclaimer() {
    return pw.Container(
      width: double.infinity,

      padding: const pw.EdgeInsets.all(12),

      decoration: pw.BoxDecoration(
        color: _lightSage,

        borderRadius: pw.BorderRadius.circular(8),
      ),

      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,

        children: [
          pw.Text(
            'Catatan penting',
            style: pw.TextStyle(
              color: _forest,

              fontSize: 10,

              fontWeight: pw.FontWeight.bold,
            ),
          ),

          pw.SizedBox(height: 6),

          pw.Text(
            'Laporan ini dibuat berdasarkan data '
            'yang dicatat pengguna. Informasi ini '
            'bukan hasil diagnosis medis dan tidak '
            'menggantikan pemeriksaan oleh tenaga '
            'kesehatan. Jumlah catatan yang kosong '
            'tidak menunjukkan kondisi kesehatan '
            'tertentu.',
            style: pw.TextStyle(color: _muted, fontSize: 9),
          ),

          pw.SizedBox(height: 6),

          pw.Text(
            'Dokumen berisi data kesehatan pribadi. '
            'Bagikan hanya kepada pihak yang '
            'Anda percayai.',
            style: pw.TextStyle(color: _muted, fontSize: 9),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // FOOTER
  // ==========================================

  static pw.Widget _buildFooter(pw.Context context, HealthReportData report) {
    return pw.Column(
      children: [
        pw.Divider(color: _border, thickness: 0.7),

        pw.SizedBox(height: 6),

        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,

          children: [
            pw.Text(
              'Yuk Sehat | Laporan pribadi',
              style: pw.TextStyle(fontSize: 8, color: _muted),
            ),

            pw.Text(
              'Halaman ${context.pageNumber} '
              'dari ${context.pagesCount}',
              style: pw.TextStyle(fontSize: 8, color: _muted),
            ),
          ],
        ),
      ],
    );
  }

  // ==========================================
  // NUMBER FORMATTER
  // ==========================================

  static String _formatNumber(num? value, int decimals) {
    if (value == null || !value.isFinite) {
      return '-';
    }

    return NumberFormat.decimalPatternDigits(
      locale: 'id_ID',
      decimalDigits: decimals,
    ).format(value);
  }

  static String _formatBloodPressure(HealthRecord record) {
    if (record.systolic == null && record.diastolic == null) {
      return '-';
    }

    return '${_formatNumber(record.systolic, 0)}'
        '/'
        '${_formatNumber(record.diastolic, 0)}';
  }

  // ==========================================
  // FILE NAME
  // ==========================================

  static String fileName(HealthReportData report) {
    final date = DateFormat('yyyyMMdd').format(report.statistics.periodEnd);

    return 'YukSehat_Laporan_$date.pdf';
  }
}
