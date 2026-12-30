import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../providers/report_provider.dart';
import '../../services/pdf_report_service.dart';

class HealthReportScreen extends ConsumerWidget {
  const HealthReportScreen({super.key});

  static const Color _forest = Color(0xFF24473E);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final reportAsync = ref.watch(healthReportProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan kesehatan'),

        centerTitle: false,
      ),

      body: SafeArea(
        child: reportAsync.when(
          loading: () => const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                CircularProgressIndicator(),

                SizedBox(height: 16),

                Text('Menyiapkan laporan kesehatan...'),
              ],
            ),
          ),

          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Icon(
                    Icons.error_outline_rounded,

                    size: 54,

                    color: theme.colorScheme.error,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    'Laporan belum dapat dibuat',

                    style: theme.textTheme.titleLarge,

                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Terjadi kendala saat mengambil '
                    'data kesehatan. Silakan coba lagi.',

                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  FilledButton.icon(
                    onPressed: () {
                      ref.invalidate(healthReportProvider);
                    },

                    icon: const Icon(Icons.refresh_rounded),

                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          ),

          data: (report) {
            return Column(
              children: [
                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),

                  color: theme.colorScheme.surfaceContainerHighest,

                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      const Icon(
                        Icons.privacy_tip_outlined,
                        color: _forest,
                        size: 22,
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          'Periksa laporan sebelum '
                          'mencetak atau membagikannya. '
                          'Dokumen berisi data '
                          'kesehatan pribadi.',

                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: PdfPreview(
                    build: (format) =>
                        PdfReportService.generate(report, format: format),

                    initialPageFormat: PdfPageFormat.a4,

                    pdfFileName: PdfReportService.fileName(report),

                    allowPrinting: true,

                    allowSharing: true,

                    canChangePageFormat: false,

                    canChangeOrientation: false,

                    canDebug: false,

                    maxPageWidth: 760,

                    onError: (context, error) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),

                          child: Text(
                            'Dokumen PDF tidak dapat '
                            'ditampilkan. Silakan kembali '
                            'dan buka laporan kembali.',

                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
