import '../reports/health_report_screen.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/statistics_provider.dart';
import '../../providers/health_provider.dart';
import '../../providers/water_provider.dart';
import '../../providers/sleep_provider.dart';
import '../../providers/activity_provider.dart';
import '../../providers/mood_provider.dart';
import '../../providers/symptom_provider.dart';

import '../hydration/widgets/water_weekly_chart.dart';
import '../sleep/widgets/sleep_weekly_chart.dart';
import '../activity/widgets/activity_weekly_chart.dart';
import '../mood/widgets/mood_weekly_chart.dart';
import '../symptoms/widgets/symptom_weekly_chart.dart';

import 'widgets/statistics_summary_card.dart';
import 'widgets/health_trend_card.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  static const Color _sage = Color(0xFF789487);

  // =====================================================
  // REFRESH STATISTICS
  // =====================================================

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(healthRecordsProvider);

    ref.invalidate(weeklyWaterProvider);

    ref.invalidate(weeklySleepProvider);

    ref.invalidate(activityLogsProvider);

    ref.invalidate(moodLogsProvider);

    ref.invalidate(symptomLogsProvider);

    ref.invalidate(statisticsProvider);

    try {
      await ref.read(statisticsProvider.future);
    } catch (_) {
      // Pesan kegagalan ditampilkan oleh widget statistik.
    }
  }

  // =====================================================
  // BUILD SCREEN
  // =====================================================

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final statistics = ref.watch(statisticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik'),

        centerTitle: false,

        actions: [
          IconButton(
            onPressed: statistics.isLoading ? null : () => _refresh(ref),

            tooltip: 'Perbarui statistik',

            icon: const Icon(Icons.refresh_rounded),
          ),

          const SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),

          child: LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth >= 760;

              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),

                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 28 : 16,

                  vertical: 20,
                ),

                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,

                      children: [
                        const StatisticsSummaryCard(),

                        const SizedBox(height: 16),

                        Align(
                          alignment: Alignment.centerRight,

                          child: FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const HealthReportScreen(),
                                ),
                              );
                            },

                            icon: const Icon(Icons.picture_as_pdf_outlined),

                            label: const Text('Lihat laporan PDF'),
                          ),
                        ),

                        const SizedBox(height: 28),

                        Text(
                          'Perkembangan kesehatan',

                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 16),

                        const HealthTrendCard(),

                        const SizedBox(height: 28),

                        Text(
                          'Kebiasaan harian',

                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildChartGrid(
                          isTablet: isTablet,

                          charts: const [
                            WaterWeeklyChart(),
                            SleepWeeklyChart(),
                          ],
                        ),

                        const SizedBox(height: 20),

                        const ActivityWeeklyChart(),

                        const SizedBox(height: 28),

                        Text(
                          'Catatan pribadi',

                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildChartGrid(
                          isTablet: isTablet,

                          charts: const [
                            MoodWeeklyChart(),
                            SymptomWeeklyChart(),
                          ],
                        ),

                        const SizedBox(height: 24),

                        _buildInformationCard(context),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // =====================================================
  // RESPONSIVE CHART GRID
  // =====================================================

  Widget _buildChartGrid({
    required bool isTablet,
    required List<Widget> charts,
  }) {
    if (isTablet && charts.length == 2) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Expanded(child: charts[0]),

          const SizedBox(width: 16),

          Expanded(child: charts[1]),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,

      children: [
        for (int i = 0; i < charts.length; i++) ...[
          charts[i],

          if (i < charts.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }

  // =====================================================
  // INFORMATION CARD
  // =====================================================

  Widget _buildInformationCard(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.10),

        borderRadius: BorderRadius.circular(14),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.info_outline_rounded, color: _sage, size: 22),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              'Statistik ditampilkan berdasarkan '
              'catatan yang tersimpan pada perangkat. '
              'Data ini tidak digunakan untuk menentukan '
              'diagnosis atau kondisi kesehatan secara medis.',

              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
