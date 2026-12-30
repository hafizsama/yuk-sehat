import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/user_profile.dart';
import '../../providers/profile_provider.dart';

class ProfileFormScreen extends ConsumerStatefulWidget {
  final UserProfile? profile;

  const ProfileFormScreen({super.key, this.profile});

  @override
  ConsumerState<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends ConsumerState<ProfileFormScreen> {
  static const Color _forest = Color(0xFF24473E);

  static const Color _sage = Color(0xFF789487);

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;

  late final TextEditingController _heightController;

  late final TextEditingController _weightController;

  String? _gender;

  DateTime? _birthDate;

  bool _isSaving = false;

  // ==========================================
  // INITIALIZATION
  // ==========================================

  @override
  void initState() {
    super.initState();

    final profile = widget.profile;

    _nameController = TextEditingController(text: profile?.name ?? '');

    _heightController = TextEditingController(
      text: profile?.height?.toString() ?? '',
    );

    _weightController = TextEditingController(
      text: profile?.weight?.toString() ?? '',
    );

    _gender = profile?.gender;

    _birthDate = profile?.birthDate;
  }

  @override
  void dispose() {
    _nameController.dispose();

    _heightController.dispose();

    _weightController.dispose();

    super.dispose();
  }

  // ==========================================
  // DATE PICKER
  // ==========================================

  Future<void> _selectBirthDate() async {
    final now = DateTime.now();

    final firstDate = DateTime(1900);

    final lastDate = DateTime(now.year, now.month, now.day);

    var initialDate = _birthDate ?? DateTime(now.year - 20);

    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }

    if (initialDate.isAfter(lastDate)) {
      initialDate = lastDate;
    }

    final selected = await showDatePicker(
      context: context,

      initialDate: initialDate,

      firstDate: firstDate,

      lastDate: lastDate,

      helpText: 'Pilih tanggal lahir',

      cancelText: 'Batal',

      confirmText: 'Pilih',
    );

    if (!mounted || selected == null) {
      return;
    }

    setState(() {
      _birthDate = selected;
    });
  }

  // ==========================================
  // VALIDATION
  // ==========================================

  double? _parseNumber(String value) {
    final normalized = value.trim().replaceAll(',', '.');

    return double.tryParse(normalized);
  }

  String? _validateMeasurement(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    final number = _parseNumber(value);

    if (number == null || !number.isFinite || number <= 0) {
      return 'Masukkan angka yang valid.';
    }

    return null;
  }

  // ==========================================
  // SAVE PROFILE
  // ==========================================

  Future<void> _saveProfile() async {
    if (_isSaving) {
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      final profile = UserProfile(
        id: widget.profile?.id,

        name: _nameController.text.trim(),

        gender: _gender,

        birthDate: _birthDate,

        height: _parseNumber(_heightController.text),

        weight: _parseNumber(_weightController.text),

        createdAt: widget.profile?.createdAt ?? DateTime.now(),
      );

      await ref.read(profileProvider.notifier).saveProfile(profile);

      if (!mounted) {
        return;
      }

      final result = ref.read(profileProvider);

      if (result.hasError || result.asData?.value == null) {
        throw StateError('Profil belum berhasil disimpan.');
      }

      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal menyimpan profil. '
            'Silakan coba kembali.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.profile == null ? 'Lengkapi profil' : 'Edit profil'),

        centerTitle: false,
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth >= 600;

            return SingleChildScrollView(
              padding: EdgeInsets.all(isTablet ? 32 : 20),

              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),

                  child: Form(
                    key: _formKey,

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        _buildHeader(context),

                        const SizedBox(height: 24),

                        _buildPersonalSection(context),

                        const SizedBox(height: 20),

                        _buildMeasurementSection(context),

                        const SizedBox(height: 20),

                        _buildPrivacyNotice(context),

                        const SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,

                          height: 52,

                          child: FilledButton.icon(
                            onPressed: _isSaving ? null : _saveProfile,

                            icon: _isSaving
                                ? const SizedBox(
                                    width: 18,

                                    height: 18,

                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.check_rounded),

                            label: Text(
                              _isSaving ? 'Menyimpan...' : 'Simpan profil',
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,

                          child: TextButton(
                            onPressed: _isSaving
                                ? null
                                : () {
                                    Navigator.of(context).pop();
                                  },

                            child: Text(
                              'Batal',

                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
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

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: _forest,

        borderRadius: BorderRadius.circular(22),
      ),

      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,

            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),

              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.person_outline_rounded,

              size: 32,

              color: Colors.white,
            ),
          ),

          const SizedBox(width: 16),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  'Informasi pribadi',

                  style: TextStyle(
                    color: Colors.white,

                    fontSize: 20,

                    fontWeight: FontWeight.w700,
                  ),
                ),

                SizedBox(height: 6),

                Text(
                  'Kelola informasi profil '
                  'kesehatanmu.',

                  style: TextStyle(fontSize: 13, color: Color(0xFFDCE5DF)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PERSONAL SECTION
  // ==========================================

  Widget _buildPersonalSection(BuildContext context) {
    final theme = Theme.of(context);

    final genders = <String>{
      'Laki-laki',
      'Perempuan',
      ?_gender,
    }.toList();

    return _buildSection(
      context: context,

      title: 'Identitas pengguna',

      children: [
        TextFormField(
          controller: _nameController,

          enabled: !_isSaving,

          textCapitalization: TextCapitalization.words,

          textInputAction: TextInputAction.next,

          maxLength: 80,

          decoration: const InputDecoration(
            labelText: 'Nama lengkap',

            hintText: 'Masukkan nama lengkap',

            prefixIcon: Icon(Icons.person_outline_rounded),
          ),

          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Nama tidak boleh kosong.';
            }

            if (value.trim().length > 80) {
              return 'Nama maksimal 80 karakter.';
            }

            return null;
          },
        ),

        const SizedBox(height: 16),

        Text('Jenis kelamin (opsional)', style: theme.textTheme.titleSmall),

        const SizedBox(height: 12),

        Wrap(
          spacing: 8,

          runSpacing: 8,

          children: [
            for (final gender in genders)
              ChoiceChip(
                label: Text(gender),

                selected: _gender == gender,

                onSelected: _isSaving
                    ? null
                    : (selected) {
                        setState(() {
                          _gender = selected ? gender : null;
                        });
                      },
              ),

            ChoiceChip(
              label: const Text('Tidak diisi'),

              selected: _gender == null,

              onSelected: _isSaving
                  ? null
                  : (_) {
                      setState(() {
                        _gender = null;
                      });
                    },
            ),
          ],
        ),

        const SizedBox(height: 24),

        Text('Tanggal lahir (opsional)', style: theme.textTheme.titleSmall),

        const SizedBox(height: 10),

        InkWell(
          borderRadius: BorderRadius.circular(14),

          onTap: _isSaving ? null : _selectBirthDate,

          child: Container(
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),

              border: Border.all(color: theme.colorScheme.outline),
            ),

            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined, color: _sage),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    _birthDate == null
                        ? 'Pilih tanggal lahir'
                        : DateFormat('dd/MM/yyyy').format(_birthDate!),
                  ),
                ),

                if (_birthDate != null)
                  IconButton(
                    tooltip: 'Hapus tanggal lahir',

                    onPressed: _isSaving
                        ? null
                        : () {
                            setState(() {
                              _birthDate = null;
                            });
                          },

                    icon: const Icon(Icons.close_rounded),
                  )
                else
                  const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // MEASUREMENT SECTION
  // ==========================================

  Widget _buildMeasurementSection(BuildContext context) {
    final theme = Theme.of(context);

    return _buildSection(
      context: context,

      title: 'Informasi tubuh',

      children: [
        Text(
          'Informasi ini bersifat opsional dan '
          'dapat diperbarui kapan saja.',

          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 20),

        TextFormField(
          controller: _heightController,

          enabled: !_isSaving,

          keyboardType: const TextInputType.numberWithOptions(decimal: true),

          textInputAction: TextInputAction.next,

          decoration: const InputDecoration(
            labelText: 'Tinggi badan',

            hintText: 'Contoh: 170',

            suffixText: 'cm',

            prefixIcon: Icon(Icons.height_rounded),
          ),

          validator: _validateMeasurement,
        ),

        const SizedBox(height: 18),

        TextFormField(
          controller: _weightController,

          enabled: !_isSaving,

          keyboardType: const TextInputType.numberWithOptions(decimal: true),

          textInputAction: TextInputAction.done,

          decoration: const InputDecoration(
            labelText: 'Berat badan',

            hintText: 'Contoh: 65.5',

            suffixText: 'kg',

            prefixIcon: Icon(Icons.monitor_weight_outlined),
          ),

          validator: _validateMeasurement,
        ),
      ],
    );
  }

  // ==========================================
  // SECTION CONTAINER
  // ==========================================

  Widget _buildSection({
    required BuildContext context,

    required String title,

    required List<Widget> children,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: theme.colorScheme.surface,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            title,

            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 20),

          ...children,
        ],
      ),
    );
  }

  // ==========================================
  // PRIVACY NOTICE
  // ==========================================

  Widget _buildPrivacyNotice(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: _sage.withValues(alpha: 0.1),

        borderRadius: BorderRadius.circular(14),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.privacy_tip_outlined, color: _sage, size: 22),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              'Informasi profil disimpan pada '
              'perangkat melalui database lokal. '
              'Perubahan informasi tubuh pada '
              'profil tidak mengubah riwayat '
              'pengukuran kesehatan sebelumnya.',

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
