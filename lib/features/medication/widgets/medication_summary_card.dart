import 'package:material_ui/material_ui.dart';

class MedicationSummaryCard extends StatelessWidget {
  final int activeCount;

  final int inactiveCount;

  const MedicationSummaryCard({
    super.key,
    required this.activeCount,
    required this.inactiveCount,
  });

  static const Color _forest = Color(0xFF24473E);

  static const Color _softSage = Color(0xFFDCE6DF);

  int get _totalCount => activeCount + inactiveCount;

  @override
  Widget build(BuildContext context) {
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
              Container(
                width: 48,
                height: 48,

                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: const Icon(
                  Icons.event_note_rounded,

                  color: _softSage,

                  size: 28,
                ),
              ),

              const SizedBox(width: 14),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Ringkasan jadwal',

                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),

                    SizedBox(height: 4),

                    Text(
                      'Jadwal obat pribadi',

                      style: TextStyle(color: _softSage, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          LayoutBuilder(
            builder: (context, constraints) {
              final items = [
                _buildMetric('Total jadwal', _totalCount),

                _buildMetric('Aktif', activeCount),

                _buildMetric('Nonaktif', inactiveCount),
              ];

              if (constraints.maxWidth < 250) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    items[0],

                    const SizedBox(height: 8),

                    items[1],

                    const SizedBox(height: 8),

                    items[2],
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: items[0]),

                  const SizedBox(width: 8),

                  Expanded(child: items[1]),

                  const SizedBox(width: 8),

                  Expanded(child: items[2]),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String label, int value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),

      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.09),

        borderRadius: BorderRadius.circular(14),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            '$value',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 5),

          Text(label, style: const TextStyle(color: _softSage, fontSize: 12)),
        ],
      ),
    );
  }
}
