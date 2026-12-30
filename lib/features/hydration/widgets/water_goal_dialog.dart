import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../providers/water_provider.dart';

class WaterGoalDialog extends ConsumerStatefulWidget {
  const WaterGoalDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const WaterGoalDialog(),
    );
  }

  @override
  ConsumerState<WaterGoalDialog> createState() => _WaterGoalDialogState();
}

class _WaterGoalDialogState extends ConsumerState<WaterGoalDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _controller;

  bool _isSaving = false;
  String? _errorMessage;

  static const List<int> _presets = [1500, 2000, 2500, 3000];

  @override
  void initState() {
    super.initState();

    final currentGoal = ref.read(waterGoalProvider);

    _controller = TextEditingController(text: currentGoal.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectGoal(int goal) {
    setState(() {
      _controller.text = goal.toString();
      _errorMessage = null;
    });
  }

  String? _validateGoal(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Masukkan target konsumsi air.';
    }

    final goal = int.tryParse(text);

    if (goal == null) {
      return 'Masukkan angka yang valid.';
    }

    if (goal < 250 || goal > 10000) {
      return 'Masukkan target antara 250–10.000 ml.';
    }

    return null;
  }

  Future<void> _saveGoal() async {
    if (_isSaving) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final goal = int.parse(_controller.text.trim());

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await ref.read(waterGoalSettingsProvider.notifier).setGoal(goal);

      if (!mounted) return;

      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          content: Text('Target konsumsi air berhasil diperbarui.'),
        ),
      );

      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Gagal menyimpan target. Silakan coba lagi.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final selectedGoal = int.tryParse(_controller.text.trim());

    return PopScope(
      canPop: !_isSaving,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      Icons.flag_outlined,
                      color: colors.primary,
                      size: 28,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Target konsumsi air',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Sesuaikan target pencatatan air '
                    'harian dengan kebutuhanmu.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Target harian',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextFormField(
                    controller: _controller,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.number,
                    validator: _validateGoal,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    onChanged: (_) {
                      setState(() {
                        _errorMessage = null;
                      });
                    },
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
                    decoration: InputDecoration(
                      hintText: '2000',
                      suffixText: 'ml',
                      prefixIcon: const Icon(Icons.water_drop_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Pilihan cepat',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 12),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = 10.0;

                      final width = (constraints.maxWidth - spacing) / 2;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: _presets.map((goal) {
                          final selected = selectedGoal == goal;

                          return SizedBox(
                            width: width,
                            child: Material(
                              color: selected
                                  ? colors.primary.withValues(alpha: 0.12)
                                  : colors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: _isSaving
                                    ? null
                                    : () => _selectGoal(goal),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selected
                                          ? colors.primary
                                          : colors.outlineVariant,
                                    ),
                                  ),
                                  child: Text(
                                    '$goal ml',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: selected
                                          ? colors.primary
                                          : colors.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  Center(
                    child: TextButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => _selectGoal(AppConstants.defaultWaterGoal),
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('Kembalikan ke target awal'),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          color: colors.onSurfaceVariant,
                          size: 20,
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            'Kebutuhan cairan setiap orang '
                            'berbeda. Ikuti anjuran tenaga '
                            'kesehatan apabila memiliki '
                            'pembatasan konsumsi cairan.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),

                    Text(_errorMessage!, style: TextStyle(color: colors.error)),
                  ],

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _saveGoal,
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Simpan target',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
