import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';
import '../../models/health_record.dart';
import '../../providers/health_provider.dart';

class HealthFormScreen extends ConsumerStatefulWidget {
  final HealthRecord? record;

  const HealthFormScreen({super.key, this.record});

  @override
  ConsumerState<HealthFormScreen> createState() => _HealthFormScreenState();
}

class _HealthFormScreenState extends ConsumerState<HealthFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _temperatureController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _recordedAt = DateTime.now();

  bool _isSaving = false;

  bool get _isEditing => widget.record != null;

  @override
  void initState() {
    super.initState();

    final record = widget.record;

    if (record != null) {
      _weightController.text = record.weight?.toString() ?? '';

      _heightController.text = record.height?.toString() ?? '';

      _systolicController.text = record.systolic?.toString() ?? '';

      _diastolicController.text = record.diastolic?.toString() ?? '';

      _heartRateController.text = record.heartRate?.toString() ?? '';

      _temperatureController.text = record.temperature?.toString() ?? '';

      _notesController.text = record.notes ?? '';

      _recordedAt = record.recordedAt;
    }

    _weightController.addListener(_refreshBmi);
    _heightController.addListener(_refreshBmi);
  }

  void _refreshBmi() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _weightController.removeListener(_refreshBmi);
    _heightController.removeListener(_refreshBmi);

    _weightController.dispose();
    _heightController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    _heartRateController.dispose();
    _temperatureController.dispose();
    _notesController.dispose();

    super.dispose();
  }

  double? _parseDouble(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  int? _parseInt(String value) {
    return int.tryParse(value.trim());
  }

  double? get _bmi {
    final weight = _parseDouble(_weightController.text);
    final height = _parseDouble(_heightController.text);

    if (weight == null ||
        height == null ||
        !weight.isFinite ||
        !height.isFinite ||
        weight <= 0 ||
        height <= 0) {
      return null;
    }

    final heightInMeter = height / 100;

    final result = weight / (heightInMeter * heightInMeter);

    return result.isFinite ? result : null;
  }

  String? _validateNumber(String? value, {bool integer = false}) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final number = integer ? _parseInt(value) : _parseDouble(value);

    if (number == null || !number.isFinite || number <= 0) {
      return 'Masukkan angka yang valid';
    }

    return null;
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _recordedAt,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (selected == null || !mounted) return;

    setState(() {
      _recordedAt = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _recordedAt.hour,
        _recordedAt.minute,
      );
    });
  }

  Future<void> _selectTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_recordedAt),
    );

    if (selected == null || !mounted) return;

    setState(() {
      _recordedAt = DateTime(
        _recordedAt.year,
        _recordedAt.month,
        _recordedAt.day,
        selected.hour,
        selected.minute,
      );
    });
  }

  Future<void> _saveRecord() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final weight = _parseDouble(_weightController.text);
    final height = _parseDouble(_heightController.text);

    final systolic = _parseInt(_systolicController.text);

    final diastolic = _parseInt(_diastolicController.text);

    final heartRate = _parseInt(_heartRateController.text);

    final temperature = _parseDouble(_temperatureController.text);

    final notes = _notesController.text.trim();

    if (weight == null &&
        height == null &&
        systolic == null &&
        diastolic == null &&
        heartRate == null &&
        temperature == null &&
        notes.isEmpty) {
      _showMessage('Isi minimal satu pengukuran atau catatan.');
      return;
    }

    if ((systolic == null) != (diastolic == null)) {
      _showMessage('Lengkapi kedua angka tekanan darah.');
      return;
    }

    if (systolic != null && diastolic != null && systolic <= diastolic) {
      _showMessage('Periksa kembali angka tekanan darah.');
      return;
    }

    if (_recordedAt.isAfter(DateTime.now())) {
      _showMessage('Waktu pengukuran tidak boleh di masa depan.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      final record = HealthRecord(
        id: widget.record?.id,
        weight: weight,
        height: height,
        systolic: systolic,
        diastolic: diastolic,
        heartRate: heartRate,
        temperature: temperature,
        notes: notes.isEmpty ? null : notes,
        recordedAt: _recordedAt,
      );

      final notifier = ref.read(healthRecordsProvider.notifier);

      if (_isEditing) {
        final id = widget.record?.id;

        if (id == null) {
          throw StateError('ID catatan tidak ditemukan');
        }

        await notifier.updateRecord(id, record);
      } else {
        await notifier.addRecord(record);
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;

      _showMessage('Gagal menyimpan catatan. Silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit catatan' : 'Catatan kesehatan'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 600;

            return SingleChildScrollView(
              padding: EdgeInsets.all(isTablet ? 32 : 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEditing
                              ? 'Perbarui pengukuran'
                              : 'Catat kesehatanmu',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Pantau perubahan kondisi tubuh '
                          'melalui pencatatan rutin.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 24),

                        _buildDateCard(),

                        const SizedBox(height: 20),

                        _buildSection(
                          title: 'Pengukuran tubuh',
                          subtitle: 'Berat dan tinggi badan',
                          icon: Icons.monitor_weight_outlined,
                          children: [
                            _buildFieldPair(
                              _numberField(
                                controller: _weightController,
                                label: 'Berat badan (kg)',
                                hint: 'Contoh: 65',
                              ),
                              _numberField(
                                controller: _heightController,
                                label: 'Tinggi badan (cm)',
                                hint: 'Contoh: 170',
                              ),
                            ),

                            const SizedBox(height: 16),

                            _buildBmiPreview(),
                          ],
                        ),

                        const SizedBox(height: 20),

                        _buildSection(
                          title: 'Tanda vital',
                          subtitle: 'Catat hasil pengukuran manual',
                          icon: Icons.favorite_border,
                          children: [
                            _buildFieldPair(
                              _numberField(
                                controller: _systolicController,
                                label: 'Sistolik (mmHg)',
                                hint: 'Contoh: 120',
                                integer: true,
                              ),
                              _numberField(
                                controller: _diastolicController,
                                label: 'Diastolik (mmHg)',
                                hint: 'Contoh: 80',
                                integer: true,
                              ),
                            ),

                            const SizedBox(height: 16),

                            _buildFieldPair(
                              _numberField(
                                controller: _heartRateController,
                                label: 'Detak jantung (bpm)',
                                hint: 'Contoh: 75',
                                integer: true,
                              ),
                              _numberField(
                                controller: _temperatureController,
                                label: 'Suhu tubuh (°C)',
                                hint: 'Contoh: 36.5',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        _buildSection(
                          title: 'Catatan tambahan',
                          subtitle: 'Opsional',
                          icon: Icons.notes_outlined,
                          children: [
                            AppTextField(
                              controller: _notesController,
                              label: 'Catatan',
                              hint:
                                  'Tuliskan kondisi atau '
                                  'informasi tambahan...',
                              maxLines: 4,
                              enabled: !_isSaving,
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        _buildInformation(),

                        const SizedBox(height: 24),

                        AppButton(
                          label: _isEditing
                              ? 'Simpan perubahan'
                              : 'Simpan catatan',
                          icon: Icons.check_rounded,
                          isLoading: _isSaving,
                          onPressed: _saveRecord,
                        ),

                        const SizedBox(height: 12),

                        AppButton(
                          label: 'Batal',
                          type: AppButtonType.secondary,
                          onPressed: _isSaving
                              ? null
                              : () {
                                  Navigator.of(context).pop();
                                },
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDateCard() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Waktu pengukuran',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 12),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.calendar_today_outlined, color: colors.primary),
            title: const Text('Tanggal'),
            subtitle: Text(DateFormat('dd/MM/yyyy').format(_recordedAt)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _isSaving ? null : _selectDate,
          ),

          Divider(color: colors.outlineVariant),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.access_time, color: colors.primary),
            title: const Text('Waktu'),
            subtitle: Text(DateFormat('HH:mm').format(_recordedAt)),
            trailing: const Icon(Icons.chevron_right),
            onTap: _isSaving ? null : _selectTime,
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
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
                  color: colors.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: colors.primary),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      subtitle,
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

          ...children,
        ],
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool integer = false,
  }) {
    return AppTextField(
      controller: controller,
      label: label,
      hint: hint,
      enabled: !_isSaving,
      keyboardType: TextInputType.numberWithOptions(decimal: !integer),
      validator: (value) => _validateNumber(value, integer: integer),
    );
  }

  Widget _buildFieldPair(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 420) {
          return Column(children: [first, const SizedBox(height: 16), second]);
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: 16),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  Widget _buildBmiPreview() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bmi = _bmi;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Estimasi indeks massa tubuh',
            style: theme.textTheme.labelLarge,
          ),

          const SizedBox(height: 8),

          Text(
            bmi == null ? '--' : '${bmi.toStringAsFixed(1)} kg/m²',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            bmi == null
                ? 'Isi berat dan tinggi badan untuk '
                      'menghitung BMI.'
                : 'Dihitung otomatis dari berat '
                      'dan tinggi badan.',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildInformation() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: colors.primary, size: 22),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              'Data kesehatan ini merupakan hasil '
              'pencatatan mandiri dan bukan diagnosis '
              'medis. Konsultasikan kondisi kesehatan '
              'dengan tenaga medis profesional.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
