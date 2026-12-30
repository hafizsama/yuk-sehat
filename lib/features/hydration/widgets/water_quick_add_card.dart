import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_button.dart';

class WaterQuickAddCard extends StatelessWidget {
  final ValueChanged<int> onAddWater;
  final VoidCallback onCustomAmount;
  final bool isLoading;

  const WaterQuickAddCard({
    super.key,
    required this.onAddWater,
    required this.onCustomAmount,
    this.isLoading = false,
  });

  static const Color _forest = Color(0xFF24473E);
  static const Color _sage = Color(0xFF789487);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _sage.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.water_drop_outlined,
                  color: _sage,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catat konsumsi air',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'Tambahkan air yang kamu minum.',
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

          _buildQuickOptions(context),

          const SizedBox(height: 16),

          AppButton(
            label: 'Masukkan jumlah lainnya',
            icon: Icons.add_rounded,
            type: AppButtonType.secondary,
            onPressed: isLoading ? null : onCustomAmount,
          ),

          if (isLoading) ...[
            const SizedBox(height: 16),

            const LinearProgressIndicator(),

            const SizedBox(height: 8),

            Center(
              child: Text(
                'Menyimpan catatan...',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===================================================
  // RESPONSIVE QUICK OPTIONS
  // ===================================================

  Widget _buildQuickOptions(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 12.0;

        final columns = constraints.maxWidth >= 560 ? 4 : 2;

        final itemWidth =
            (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: itemWidth,
              child: _buildWaterOption(
                context,
                amount: 150,
                label: 'Gelas kecil',
                icon: Icons.local_drink_outlined,
              ),
            ),

            SizedBox(
              width: itemWidth,
              child: _buildWaterOption(
                context,
                amount: 250,
                label: 'Gelas sedang',
                icon: Icons.local_drink_rounded,
              ),
            ),

            SizedBox(
              width: itemWidth,
              child: _buildWaterOption(
                context,
                amount: 500,
                label: 'Botol kecil',
                icon: Icons.water_drop_outlined,
              ),
            ),

            SizedBox(
              width: itemWidth,
              child: _buildWaterOption(
                context,
                amount: 750,
                label: 'Botol besar',
                icon: Icons.water_drop_rounded,
              ),
            ),
          ],
        );
      },
    );
  }

  // ===================================================
  // WATER OPTION ITEM
  // ===================================================

  Widget _buildWaterOption(
    BuildContext context, {
    required int amount,
    required String label,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final isDark = theme.brightness == Brightness.dark;

    final foreground = isDark ? const Color(0xFFA9C9B7) : _forest;

    return AnimatedOpacity(
      opacity: isLoading ? 0.5 : 1.0,
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : () => onAddWater(amount),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: _sage.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 30, color: foreground),
                ),

                const SizedBox(height: 12),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$amount ml',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 12),

                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: foreground.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add_rounded, size: 20, color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
