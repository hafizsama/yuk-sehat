import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_text_field.dart';

import '../../models/symptom_log.dart';
import '../../providers/symptom_provider.dart';

class SymptomFormScreen extends ConsumerStatefulWidget {
  final SymptomLog? symptom;

  const SymptomFormScreen({super.key, this.symptom});

  @override
  ConsumerState<SymptomFormScreen> createState() => _SymptomFormScreenState();
}

class _SymptomFormScreenState extends ConsumerState<SymptomFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _symptomController = TextEditingController();

  final _notesController = TextEditingController();

  int? _severity;

  DateTime _recordedAt = DateTime.now();

  bool _isSaving = false;

  String? _errorMessage;

  bool get _isEditing => widget.symptom != null;

  static const Color _sage = Color(0xFF789487);

  static const Color _forest = Color(0xFF24473E);

  // =====================================================
  // SYMPTOM SUGGESTIONS
  // =====================================================

  static const List<String> _symptomSuggestions = [
    'Sakit kepala',
    'Batuk',
    'Pilek',
    'Mual',
    'Nyeri otot',
    'Nyeri tenggorokan',
    'Pusing',
    'Kelelahan',
  ];

  static const List<Color> _severityColors = [
    Color(0xFFA9C9B7),
    Color(0xFF789487),
    Color(0xFFB5A16B),
    Color(0xFFBD9474),
    Color(0xFFB76E79),
  ];

  // =====================================================
  // INITIALIZATION
  // =====================================================

  @override
  void initState() {
    super.initState();

    final symptom = widget.symptom;

    if (symptom != null) {
      _symptomController.text = symptom.symptom;

      _notesController.text = symptom.notes ?? '';

      _severity = symptom.severity;

      _recordedAt = symptom.recordedAt.toLocal();
    }
  }

  @override
  void dispose() {
    _symptomController.dispose();

    _notesController.dispose();

    super.dispose();
  }

  // =====================================================
  // SELECT SUGGESTION
  // =====================================================

  void _selectSymptom(String symptom) {
    setState(() {
      _symptomController.text = symptom;

      _errorMessage = null;
    });
  }

  // =====================================================
  // SELECT DATE
  // =====================================================

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,

      initialDate: _recordedAt.isAfter(now) ? now : _recordedAt,

      firstDate: DateTime(2000),

      lastDate: now,
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _recordedAt = DateTime(
        selected.year,
        selected.month,
        selected.day,
        _recordedAt.hour,
        _recordedAt.minute,
      );

      _errorMessage = null;
    });
  }

  // =====================================================
  // SELECT TIME
  // =====================================================

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,

      initialTime: TimeOfDay.fromDateTime(_recordedAt),
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _recordedAt = DateTime(
        _recordedAt.year,
        _recordedAt.month,
        _recordedAt.day,
        selected.hour,
        selected.minute,
      );

      _errorMessage = null;
    });
  }

  // =====================================================
  // SAVE SYMPTOM
  // =====================================================

  Future<void> _saveSymptom() async {
    if (_isSaving) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final severity = _severity;

    if (severity == null) {
      setState(() {
        _errorMessage = 'Pilih tingkat keparahan yang kamu rasakan.';
      });

      return;
    }

    if (_recordedAt.isAfter(DateTime.now())) {
      setState(() {
        _errorMessage = 'Waktu pencatatan tidak boleh di masa depan.';
      });

      return;
    }

    setState(() {
      _isSaving = true;

      _errorMessage = null;
    });

    try {
      final notes = _notesController.text.trim();

      final symptom = SymptomLog(
        id: widget.symptom?.id,

        symptom: _symptomController.text.trim(),

        severity: severity,

        notes: notes.isEmpty ? null : notes,

        recordedAt: _recordedAt,
      );

      final notifier = ref.read(symptomLogsProvider.notifier);

      if (_isEditing) {
        final id = widget.symptom?.id;

        if (id == null) {
          throw StateError('ID catatan tidak tersedia.');
        }

        await notifier.updateSymptom(id, symptom);
      } else {
        await notifier.addSymptom(symptom);
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Catatan gagal disimpan. Silakan coba kembali.';
      });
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
        title: Text(_isEditing ? 'Edit catatan gejala' : 'Catat gejala'),

        centerTitle: false,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,

                  children: [
                    Text(
                      'Apa yang kamu rasakan?',

                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Catat gejala dan tingkat keparahan '
                      'berdasarkan pengalamanmu.',

                      style: theme.textTheme.bodyMedium,
                    ),

                    const SizedBox(height: 24),

                    _buildSymptomCard(context),

                    const SizedBox(height: 20),

                    _buildSeverityCard(context),

                    const SizedBox(height: 20),

                    _buildDateTimeCard(context),

                    const SizedBox(height: 20),

                    _buildNotesCard(context),

                    const SizedBox(height: 20),

                    _buildInformationCard(context),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),

                      Text(
                        _errorMessage!,

                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],

                    const SizedBox(height: 24),

                    AppButton(
                      label: _isEditing ? 'Simpan perubahan' : 'Simpan catatan',

                      icon: Icons.check_rounded,

                      onPressed: _saveSymptom,

                      isLoading: _isSaving,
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
  // SYMPTOM CARD
  // =====================================================

  Widget _buildSymptomCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Nama gejala',

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 16),

          AppTextField(
            controller: _symptomController,

            label: 'Gejala',

            hint: 'Masukkan gejala yang dirasakan',

            prefixIcon: Icons.healing_outlined,

            enabled: !_isSaving,

            onChanged: (_) {
              setState(() {
                _errorMessage = null;
              });
            },

            validator: (value) {
              final text = value?.trim() ?? '';

              if (text.isEmpty) {
                return 'Nama gejala tidak boleh kosong.';
              }

              if (text.length > 100) {
                return 'Nama gejala maksimal 100 karakter.';
              }

              return null;
            },
          ),

          const SizedBox(height: 18),

          Text('Pilihan cepat', style: theme.textTheme.bodySmall),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,

            children: _symptomSuggestions.map((symptom) {
              return ChoiceChip(
                label: Text(symptom),

                selected: _symptomController.text == symptom,

                onSelected: _isSaving
                    ? null
                    : (_) {
                        _selectSymptom(symptom);
                      },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // SEVERITY CARD
  // =====================================================

  Widget _buildSeverityCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Tingkat keparahan',

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Pilih berdasarkan tingkat gejala '
            'yang kamu rasakan.',

            style: theme.textTheme.bodySmall,
          ),

          const SizedBox(height: 16),

          for (int level = 1; level <= 5; level++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),

              child: _buildSeverityOption(context, level),
            ),
        ],
      ),
    );
  }

  Widget _buildSeverityOption(BuildContext context, int level) {
    final theme = Theme.of(context);

    final selected = _severity == level;

    final color = _severityColors[level - 1];

    return Material(
      color: selected
          ? color.withValues(alpha: 0.14)
          : theme.colorScheme.surfaceContainerLow,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),

        side: BorderSide(
          color: selected ? color : theme.colorScheme.outlineVariant,
        ),
      ),

      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: _isSaving
            ? null
            : () {
                setState(() {
                  _severity = level;

                  _errorMessage = null;
                });
              },

        child: Padding(
          padding: const EdgeInsets.all(14),

          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,

                alignment: Alignment.center,

                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.22),

                  borderRadius: BorderRadius.circular(10),
                ),

                child: Text(
                  '$level',

                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Text(
                  symptomSeverityLabel(level),

                  style: theme.textTheme.titleSmall,
                ),
              ),

              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked,

                color: selected ? color : theme.colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // DATE AND TIME CARD
  // =====================================================

  Widget _buildDateTimeCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Waktu pencatatan',

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 12),

          ListTile(
            contentPadding: EdgeInsets.zero,

            leading: const Icon(Icons.calendar_today_outlined, color: _sage),

            title: const Text('Tanggal'),

            subtitle: Text(DateFormat('dd/MM/yyyy').format(_recordedAt)),

            trailing: const Icon(Icons.chevron_right_rounded, color: _forest),

            onTap: _isSaving ? null : _pickDate,
          ),

          const Divider(),

          ListTile(
            contentPadding: EdgeInsets.zero,

            leading: const Icon(Icons.access_time_rounded, color: _sage),

            title: const Text('Waktu'),

            subtitle: Text(DateFormat('HH:mm').format(_recordedAt)),

            trailing: const Icon(Icons.chevron_right_rounded, color: _forest),

            onTap: _isSaving ? null : _pickTime,
          ),
        ],
      ),
    );
  }

  // =====================================================
  // NOTES CARD
  // =====================================================

  Widget _buildNotesCard(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(20),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            'Catatan tambahan',

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 16),

          AppTextField(
            controller: _notesController,

            label: 'Catatan (opsional)',

            hint:
                'Tulis informasi tambahan '
                'mengenai gejala yang dirasakan.',

            prefixIcon: Icons.notes_rounded,

            maxLines: 5,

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
  // INFORMATION CARD
  // =====================================================

  Widget _buildInformationCard(BuildContext context) {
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
              'Pencatatan ini tidak menghasilkan diagnosis. '
              'Penilaian tingkat keparahan bersifat pribadi. '
              'Jika gejala mengkhawatirkan atau memburuk, '
              'hubungi tenaga kesehatan.',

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
