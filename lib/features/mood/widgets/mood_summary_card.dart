import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../providers/mood_provider.dart';

// =====================================================
// MOOD APPEARANCE
// =====================================================

class MoodAppearance {
  MoodAppearance._();

  static IconData icon(int level) {
    switch (level) {
      case 1:
        return Icons.sentiment_very_dissatisfied_rounded;
      case 2:
        return Icons.sentiment_dissatisfied_rounded;
      case 3:
        return Icons.sentiment_neutral_rounded;
      case 4:
        return Icons.sentiment_satisfied_rounded;
      case 5:
        return Icons.sentiment_very_satisfied_rounded;
      default:
        return Icons.favorite_border_rounded;
    }
  }

  static Color color(int level) {
    switch (level) {
      case 1:
        return const Color(0xFFB76E79);
      case 2:
        return const Color(0xFFBD9474);
      case 3:
        return const Color(0xFFB5A16B);
      case 4:
        return const Color(0xFF789487);
      case 5:
        return const Color(0xFF527D65);
      default:
        return const Color(0xFF789487);
    }
  }
}

// =====================================================
// MOOD SUMMARY CARD
// =====================================================

class MoodSummaryCard extends ConsumerWidget {
  const MoodSummaryCard({super.key});

  static const Color _forest = Color(0xFF24473E);
  static const Color _softSage = Color(0xFFDCE6DF);
  static const Color _sage = Color(0xFFA9C9B7);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(moodLogsProvider);

    final mood = ref.watch(todayMoodProvider);

    final todayLogs = ref.watch(todayMoodLogsProvider);

    final average = ref.watch(todayMoodAverageProvider);

    final date = DateFormat('dd/MM/yyyy').format(DateTime.now());

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: _forest,
        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Suasana hati hari ini',

                  style: TextStyle(
                    color: _softSage,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              Text(
                date,

                style: const TextStyle(color: _softSage, fontSize: 12),
              ),
            ],
          ),

          const SizedBox(height: 24),

          if (logsAsync.isLoading)
            const Center(child: CircularProgressIndicator(color: _sage))
          else if (logsAsync.hasError)
            const Text(
              'Data suasana hati belum dapat dimuat.',

              style: TextStyle(color: Colors.white),
            )
          else ...[
            Row(
              children: [
                Container(
                  width: 76,
                  height: 76,

                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.10),

                    borderRadius: BorderRadius.circular(22),
                  ),

                  child: Icon(
                    MoodAppearance.icon(mood?.moodLevel ?? 0),

                    color: _sage,

                    size: 48,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        mood == null
                            ? 'Belum ada catatan'
                            : moodLabel(mood.moodLevel),

                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        mood == null
                            ? 'Catat perasaanmu hari ini.'
                            : 'Catatan terakhir pukul '
                                  '${DateFormat('HH:mm').format(mood.recordedAt.toLocal())}',

                        style: const TextStyle(color: _softSage, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Divider(color: Colors.white.withValues(alpha: 0.15)),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildStatistic(
                    'Catatan hari ini',
                    '${todayLogs.length}',
                  ),
                ),

                Expanded(
                  child: _buildStatistic(
                    'Rata-rata hari ini',
                    average == null ? '--' : '${average.toStringAsFixed(1)}/5',
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatistic(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(label, style: const TextStyle(color: _softSage, fontSize: 12)),

        const SizedBox(height: 6),

        Text(
          value,

          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
