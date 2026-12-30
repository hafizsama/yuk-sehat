import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';

class BmiCard extends StatelessWidget {
  final double? bmi;

  const BmiCard({super.key, required this.bmi});

  bool get _hasValidBmi => bmi != null && bmi!.isFinite && bmi! > 0;

  String get _category {
    if (!_hasValidBmi) return 'Belum ada data';

    if (bmi! < 18.5) return 'Berat badan kurang';
    if (bmi! < 25) return 'Berat badan normal';
    if (bmi! < 30) return 'Berat badan berlebih';

    return 'Obesitas';
  }

  Color _categoryColor(BuildContext context) {
    if (!_hasValidBmi) {
      return Theme.of(context).colorScheme.onSurfaceVariant;
    }

    if (bmi! < 18.5) return const Color(0xFF527DA5);
    if (bmi! < 25) return const Color(0xFF527D65);
    if (bmi! < 30) return const Color(0xFFB58A42);

    return const Color(0xFFB85C5C);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _categoryColor(context);

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                  Icons.monitor_weight_outlined,
                  color: color,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Indeks Massa Tubuh',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Body Mass Index (BMI)',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Text(
            _hasValidBmi ? bmi!.toStringAsFixed(1) : '--',
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _category,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              _buildSegment(const Color(0xFF527DA5)),
              const SizedBox(width: 4),
              _buildSegment(const Color(0xFF527D65)),
              const SizedBox(width: 4),
              _buildSegment(const Color(0xFFB58A42)),
              const SizedBox(width: 4),
              _buildSegment(const Color(0xFFB85C5C)),
            ],
          ),

          const SizedBox(height: 12),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [Text('18.5'), Text('25.0'), Text('30.0')],
          ),

          const SizedBox(height: 20),

          Text(
            'BMI merupakan indikator umum untuk orang '
            'dewasa dan bukan diagnosis medis.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(Color color) {
    return Expanded(
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
