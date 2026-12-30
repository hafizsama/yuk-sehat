import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';

import '../../models/medication.dart';
import '../../providers/medication_provider.dart';

class MedicationFormScreen extends ConsumerStatefulWidget {
  final Medication? medication;

  const MedicationFormScreen({super.key, this.medication});

  @override
  ConsumerState<MedicationFormScreen> createState() =>
      _MedicationFormScreenState();
}

class _MedicationFormScreenState extends ConsumerState<MedicationFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();

  final _dosageController = TextEditingController();

  final _frequencyController = TextEditingController();

  final _instructionsController = TextEditingController();

  TimeOfDay? _scheduleTime;

  String? _frequencyType;

  bool _isActive = true;

  bool _isSaving = false;

  static const Color _sage = Color(0xFF789487);

  bool get _isEditing => widget.medication != null;

  bool get _isCustomFrequency => _frequencyType == 'Lainnya';

  // =====================================================
  // INITIAL STATE
  // =====================================================

  @override
  void initState() {
    super.initState();

    final medication = widget.medication;

    if (medication != null) {
      _nameController.text = medication.name;

      _dosageController.text = medication.dosage;

      _instructionsController.text = medication.instructions ?? '';

      _isActive = medication.isActive;

      _scheduleTime = _parseTime(medication.scheduleTime);

      if (medication.frequency == 'Setiap hari') {
        _frequencyType = 'Setiap hari';
      } else {
        _frequencyType = 'Lainnya';

        _frequencyController.text = medication.frequency;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dosageController.dispose();
    _frequencyController.dispose();
    _instructionsController.dispose();

    super.dispose();
  }

  // =====================================================
  // PARSE SCHEDULE TIME
  // =====================================================

  TimeOfDay? _parseTime(String value) {
    final parts = value.split(':');

    if (parts.length != 2) {
      return null;
    }

    final hour = int.tryParse(parts[0]);

    final minute = int.tryParse(parts[1]);

    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }

    return TimeOfDay(hour: hour, minute: minute);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');

    final minute = time.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }

  // =====================================================
  // TIME PICKER
  // =====================================================

  Future<void> _selectTime() async {
    final selectedTime = await showTimePicker(
      context: context,

      initialTime: _scheduleTime ?? TimeOfDay.now(),

      helpText: 'Pilih waktu jadwal obat',

      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),

          child: child!,
        );
      },
    );

    if (selectedTime == null || !mounted) {
      return;
    }

    setState(() {
      _scheduleTime = selectedTime;
    });
  }

  // =====================================================
  // VALIDATE REQUIRED FIELD
  // =====================================================

  String? _validateRequired(
    String? value,
    String label, {
    int maxLength = 150,
  }) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return '$label tidak boleh kosong.';
    }

    if (text.length > maxLength) {
      return '$label maksimal $maxLength karakter.';
    }

    return null;
  }

  // =====================================================
  // SHOW MESSAGE
  // =====================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  // =====================================================
  // SAVE MEDICATION
  // =====================================================

  Future<void> _saveMedication() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final scheduleTime = _scheduleTime;

    if (scheduleTime == null) {
      _showMessage('Pilih waktu jadwal terlebih dahulu.');

      return;
    }

    if (_frequencyType == null) {
      _showMessage('Pilih frekuensi sesuai petunjuk obat.');

      return;
    }

    final frequency = _isCustomFrequency
        ? _frequencyController.text.trim()
        : _frequencyType!;

    final instructions = _instructionsController.text.trim();

    final medication = Medication(
      id: widget.medication?.id,

      name: _nameController.text.trim(),

      dosage: _dosageController.text.trim(),

      scheduleTime: _formatTime(scheduleTime),

      frequency: frequency,

      instructions: instructions.isEmpty ? null : instructions,

      isActive: _isActive,

      createdAt: widget.medication?.createdAt ?? DateTime.now(),
    );

    setState(() {
      _isSaving = true;
    });

    try {
      final notifier = ref.read(medicationsProvider.notifier);

      if (_isEditing) {
        final id = widget.medication?.id;

        if (id == null) {
          throw StateError('ID jadwal obat tidak tersedia.');
        }

        await notifier.updateMedication(id, medication);
      } else {
        await notifier.addMedication(medication);
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      _showMessage('Jadwal gagal disimpan. Silakan coba kembali.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // =====================================================
  // BUILD SCREEN
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit jadwal obat' : 'Tambah jadwal obat'),

        centerTitle: false,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,

          padding: const EdgeInsets.all(20),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    Text(
                      'Catat jadwal sesuai petunjuk '
                      'penggunaan obat yang kamu terima.',

                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 24),

                    _buildMedicationInfoCard(context),

                    const SizedBox(height: 16),

                    _buildScheduleCard(context),

                    const SizedBox(height: 16),

                    _buildInstructionsCard(context),

                    const SizedBox(height: 16),

                    _buildDisclaimer(context),

                    const SizedBox(height: 24),

                    AppButton(
                      label: _isEditing ? 'Simpan perubahan' : 'Simpan jadwal',

                      icon: Icons.save_outlined,

                      isLoading: _isSaving,

                      onPressed: _saveMedication,
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // MEDICATION INFORMATION CARD
  // =====================================================

  Widget _buildMedicationInfoCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              const Icon(Icons.medication_outlined, color: _sage, size: 26),

              const SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Informasi obat',

                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          AppTextField(
            controller: _nameController,

            label: 'Nama obat',

            hint: 'Masukkan nama obat',

            prefixIcon: Icons.medication_outlined,

            enabled: !_isSaving,

            validator: (value) =>
                _validateRequired(value, 'Nama obat', maxLength: 100),
          ),

          const SizedBox(height: 16),

          AppTextField(
            controller: _dosageController,

            label: 'Petunjuk dosis',

            hint: 'Salin dari petunjuk penggunaan obat',

            prefixIcon: Icons.description_outlined,

            enabled: !_isSaving,

            validator: (value) => _validateRequired(value, 'Petunjuk dosis'),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // SCHEDULE CARD
  // =====================================================

  Widget _buildScheduleCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Pengaturan jadwal',

            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 20),

          _buildTimeField(context),

          const SizedBox(height: 12),

          Text(
            'Satu catatan mewakili satu waktu jadwal. '
            'Tambahkan catatan terpisah jika diperlukan '
            'sesuai petunjuk penggunaan obat.',

            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            'Frekuensi',

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,

            children: [
              ChoiceChip(
                label: const Text('Setiap hari'),

                selected: _frequencyType == 'Setiap hari',

                onSelected: _isSaving
                    ? null
                    : (_) {
                        setState(() {
                          _frequencyType = 'Setiap hari';
                        });
                      },
              ),

              ChoiceChip(
                label: const Text('Lainnya'),

                selected: _isCustomFrequency,

                onSelected: _isSaving
                    ? null
                    : (_) {
                        setState(() {
                          _frequencyType = 'Lainnya';
                        });
                      },
              ),
            ],
          ),

          if (_isCustomFrequency) ...[
            const SizedBox(height: 16),

            AppTextField(
              controller: _frequencyController,

              label: 'Frekuensi penggunaan',

              hint: 'Sesuai petunjuk penggunaan obat',

              enabled: !_isSaving,

              validator: (value) =>
                  _validateRequired(value, 'Frekuensi', maxLength: 100),
            ),
          ],

          const SizedBox(height: 16),

          const Divider(),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,

            title: const Text('Jadwal aktif'),

            subtitle: const Text('Tampilkan dalam daftar jadwal aktif.'),

            value: _isActive,

            onChanged: _isSaving
                ? null
                : (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
          ),
        ],
      ),
    );
  }

  // =====================================================
  // SCHEDULE TIME FIELD
  // =====================================================

  Widget _buildTimeField(BuildContext context) {
    final theme = Theme.of(context);

    final time = _scheduleTime;

    return Material(
      color: theme.colorScheme.surface,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),

        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: _isSaving ? null : _selectTime,

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,

                decoration: BoxDecoration(
                  color: _sage.withValues(alpha: 0.12),

                  borderRadius: BorderRadius.circular(14),
                ),

                child: const Icon(
                  Icons.access_time_rounded,
                  color: _sage,
                  size: 26,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text('Waktu jadwal', style: theme.textTheme.bodySmall),

                    const SizedBox(height: 4),

                    Text(
                      time == null ? 'Pilih waktu' : _formatTime(time),

                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,

                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // INSTRUCTIONS CARD
  // =====================================================

  Widget _buildInstructionsCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Petunjuk tambahan',

            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 16),

          AppTextField(
            controller: _instructionsController,

            label: 'Catatan (opsional)',

            hint: 'Catat petunjuk penggunaan yang diberikan',

            prefixIcon: Icons.notes_rounded,

            maxLines: 4,

            enabled: !_isSaving,

            validator: (value) {
              if ((value?.length ?? 0) > 500) {
                return 'Catatan maksimal 500 karakter.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  // =====================================================
  // DISCLAIMER
  // =====================================================

  Widget _buildDisclaimer(BuildContext context) {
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
              'Fitur ini hanya membantu pencatatan jadwal. '
              'Jangan mengubah dosis atau menghentikan obat '
              'berdasarkan pengaturan di aplikasi.',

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
