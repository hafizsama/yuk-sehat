import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/water_provider.dart';

class CustomWaterDialog extends ConsumerStatefulWidget {
  const CustomWaterDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const CustomWaterDialog(),
    );
  }

  @override
  ConsumerState<CustomWaterDialog> createState() => _CustomWaterDialogState();
}

class _CustomWaterDialogState extends ConsumerState<CustomWaterDialog> {
  final _formKey = GlobalKey<FormState>();

  final _controller = TextEditingController();

  bool _isSaving = false;
  String? _errorMessage;

  static const Color _blue = Color(0xFF638C9C);

  static const List<int> _presets = [150, 250, 350, 500];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectAmount(int amount) {
    setState(() {
      _controller.text = amount.toString();
      _errorMessage = null;
    });
  }

  String? _validateAmount(String? value) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return 'Masukkan jumlah konsumsi air.';
    }

    final amount = int.tryParse(text);

    if (amount == null) {
      return 'Masukkan angka yang valid.';
    }

    if (amount <= 0) {
      return 'Jumlah air harus lebih dari 0 ml.';
    }

    if (amount > 5000) {
      return 'Jumlah maksimal pencatatan adalah 5.000 ml.';
    }

    return null;
  }

  Future<void> _saveWater() async {
    if (_isSaving) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final amount = int.parse(_controller.text.trim());

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await ref.read(waterLogsProvider.notifier).addWater(amount);

      if (!mounted) return;

      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text('$amount ml air berhasil dicatat.')),
      );

      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Gagal mencatat konsumsi air. Silakan coba lagi.';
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

    final selectedAmount = int.tryParse(_controller.text.trim());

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
                  // HEADER ICON
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: _blue.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.water_drop_outlined,
                      color: _blue,
                      size: 28,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // TITLE
                  Text(
                    'Catat konsumsi air',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Masukkan jumlah air yang telah '
                    'kamu konsumsi.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // INPUT LABEL
                  Text(
                    'Jumlah konsumsi',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // INPUT FIELD
                  TextFormField(
                    controller: _controller,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.number,
                    validator: _validateAmount,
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
                      hintText: '250',
                      suffixText: 'ml',
                      prefixIcon: const Icon(Icons.water_drop_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // QUICK PRESETS
                  Text(
                    'Pilihan jumlah',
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
                        children: _presets.map((amount) {
                          final selected = selectedAmount == amount;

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
                                    : () => _selectAmount(amount),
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
                                    '$amount ml',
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

                  const SizedBox(height: 20),

                  // INFORMATION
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
                            'Catat jumlah air yang benar-benar '
                            'telah kamu konsumsi. Data akan '
                            'ditambahkan ke riwayat hari ini.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ERROR MESSAGE
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),

                    Text(_errorMessage!, style: TextStyle(color: colors.error)),
                  ],

                  const SizedBox(height: 24),

                  // SAVE BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _saveWater,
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
                              'Simpan catatan',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // CANCEL BUTTON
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
