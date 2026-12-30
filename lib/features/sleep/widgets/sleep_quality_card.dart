import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../providers/sleep_provider.dart';

class SleepQualityCard extends ConsumerWidget {
  const SleepQualityCard({super.key});

  static const List<String> _qualityLabels = [
    'Sangat buruk',
    'Buruk',
    'Cukup',
    'Baik',
    'Sangat baik',
  ];

  static const List<IconData> _qualityIcons = [
    Icons.sentiment_very_dissatisfied_rounded,
    Icons.sentiment_dissatisfied_rounded,
    Icons.sentiment_neutral_rounded,
    Icons.sentiment_satisfied_rounded,
    Icons.sentiment_very_satisfied_rounded,
  ];

  Color _qualityColor(int quality) {
    switch (quality) {
      case 1:
        return const Color(0xFFB76E79);
      case 2:
        return const Color(0xFFBE8D70);
      case 3:
        return const Color(0xFFB58A42);
      case 4:
        return const Color(0xFF789487);
      case 5:
        return const Color(0xFF527D65);
      default:
        return const Color(0xFF789487);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final logsAsync = ref.watch(sleepLogsProvider);

    final latest = ref.watch(latestSleepProvider);

    final quality = latest?.quality;

    final hasData = quality != null && quality >= 1 && quality <= 5;

    final color = hasData ? _qualityColor(quality) : colors.onSurfaceVariant;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  hasData
                      ? _qualityIcons[quality - 1]
                      : Icons.sentiment_neutral_rounded,
                  color: color,
                  size: 26,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kualitas tidur',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Catatan terakhir',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          if (logsAsync.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else if (logsAsync.hasError)
            const Text('Kualitas tidur belum dapat dimuat.')
          else if (!hasData)
            Text(
              'Belum ada catatan kualitas tidur.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            )
          else ...[
            Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '$quality/5',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _qualityLabels[quality - 1],
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Quality indicator
            Row(
              children: List.generate(5, (index) {
                final active = index < quality;

                return Expanded(
                  child: Container(
                    height: 8,
                    margin: EdgeInsets.only(right: index == 4 ? 0 : 5),
                    decoration: BoxDecoration(
                      color: active ? color : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              }),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Sangat buruk', style: theme.textTheme.bodySmall),

                Text('Sangat baik', style: theme.textTheme.bodySmall),
              ],
            ),

            const SizedBox(height: 16),

            const Divider(),

            const SizedBox(height: 8),

            Text(
              'Dicatat pada '
              '${DateFormat('dd/MM/yyyy').format(latest!.wakeTime.toLocal())}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
