import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../providers/symptom_provider.dart';

// =====================================================
// SEVERITY APPEARANCE
// =====================================================

class SymptomAppearance {
  SymptomAppearance._();

  static Color color(int severity) {
    switch (severity) {
      case 1:
        return const Color(0xFFA9C9B7);
      case 2:
        return const Color(0xFF789487);
      case 3:
        return const Color(0xFFB5A16B);
      case 4:
        return const Color(0xFFBD9474);
      case 5:
        return const Color(0xFFB76E79);
      default:
        return const Color(0xFF789487);
    }
  }
}

// =====================================================
// SYMPTOM SUMMARY CARD
// =====================================================

class SymptomSummaryCard extends ConsumerWidget {
  const SymptomSummaryCard({super.key});

  static const Color _forest = Color(0xFF24473E);
  static const Color _softSage = Color(0xFFDCE6DF);
  static const Color _sage = Color(0xFFA9C9B7);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symptomsAsync = ref.watch(symptomLogsProvider);

    final todayCount = ref.watch(todaySymptomCountProvider);

    final totalCount = ref.watch(totalSymptomLogsProvider);

    final latest = ref.watch(latestSymptomProvider);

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
                  'Ringkasan pencatatan',

                  style: TextStyle(
                    color: _softSage,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              Container(
                width: 44,
                height: 44,

                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: const Icon(
                  Icons.assignment_outlined,
                  color: _sage,
                  size: 24,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          if (symptomsAsync.isLoading)
            const Center(child: CircularProgressIndicator(color: _sage))
          else if (symptomsAsync.hasError)
            const Text(
              'Data gejala belum dapat dimuat.',

              style: TextStyle(color: Colors.white),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _buildMetric('Catatan hari ini', '$todayCount'),
                ),

                Expanded(child: _buildMetric('Total catatan', '$totalCount')),
              ],
            ),

            const SizedBox(height: 20),

            Divider(color: Colors.white.withValues(alpha: 0.15)),

            const SizedBox(height: 14),

            const Text(
              'Catatan terakhir',

              style: TextStyle(color: _softSage, fontSize: 13),
            ),

            const SizedBox(height: 8),

            Text(
              latest?.symptom ?? 'Belum ada catatan',

              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            if (latest != null)
              Wrap(
                spacing: 8,
                runSpacing: 8,

                crossAxisAlignment: WrapCrossAlignment.center,

                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),

                      borderRadius: BorderRadius.circular(8),
                    ),

                    child: Text(
                      symptomSeverityLabel(latest.severity),

                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  Text(
                    DateFormat('dd/MM/yyyy HH:mm')
                        .format(latest.recordedAt.toLocal()),

                    style: const TextStyle(color: _softSage, fontSize: 12),
                  ),
                ],
              )
            else
              const Text(
                'Tambahkan catatan ketika diperlukan.',

                style: TextStyle(color: _softSage, fontSize: 13),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          value,

          style: const TextStyle(
            color: Colors.white,
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),

        const SizedBox(height: 6),

        Text(label, style: const TextStyle(color: _softSage, fontSize: 13)),
      ],
    );
  }
}
