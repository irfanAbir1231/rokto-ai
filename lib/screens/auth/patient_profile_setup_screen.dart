import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';

class PatientProfileSetupScreen extends ConsumerStatefulWidget {
  const PatientProfileSetupScreen({super.key, this.returnPath = '/home'});

  final String returnPath;

  @override
  ConsumerState<PatientProfileSetupScreen> createState() =>
      _PatientProfileSetupScreenState();
}

class _PatientProfileSetupScreenState
    extends ConsumerState<PatientProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(
    text: FirebaseAuth.instance.currentUser?.displayName ?? '',
  );
  final _contactController = TextEditingController();
  final _addressController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _notesController = TextEditingController();

  String? _bloodGroup;
  bool _isThalassemiaPatient = false;
  bool _isSaving = false;
  bool _didPrefill = false;

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _addressController.dispose();
    _hospitalController.dispose();
    _emergencyContactController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(authServiceProvider)
          .savePatientProfile(
            fullName: _nameController.text.trim(),
            bloodGroup: _bloodGroup!,
            contactNumber: _contactController.text.trim(),
            address: _addressController.text.trim(),
            primaryHospital: _hospitalController.text.trim(),
            emergencyContact: _emergencyContactController.text.trim(),
            isThalassemiaPatient: _isThalassemiaPatient,
            medicalNotes: _notesController.text,
          );
      if (mounted) context.go(widget.returnPath);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save patient profile: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    _prefillFromExistingProfile();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primaryFixed,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.personal_injury,
                    color: AppColors.primary,
                    size: 34,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _didPrefill
                      ? 'Edit patient profile'
                      : 'Create patient profile',
                  style: textTheme.headlineLarge?.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'This information helps hospitals and donors respond with the right blood group and contact details.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                _TextInput(
                  controller: _nameController,
                  label: 'Full name',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _bloodGroup,
                  decoration: _inputDecoration(
                    label: 'Blood group',
                    icon: Icons.bloodtype_outlined,
                  ),
                  items: AppConfig.bloodGroups
                      .map(
                        (group) =>
                            DropdownMenuItem(value: group, child: Text(group)),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _bloodGroup = value),
                  validator: (value) =>
                      value == null ? 'Blood group is required' : null,
                ),
                const SizedBox(height: 16),
                _TextInput(
                  controller: _contactController,
                  label: 'Contact number',
                  icon: Icons.call_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                _TextInput(
                  controller: _addressController,
                  label: 'Current address',
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                _TextInput(
                  controller: _hospitalController,
                  label: 'Primary hospital',
                  icon: Icons.local_hospital_outlined,
                ),
                const SizedBox(height: 16),
                _TextInput(
                  controller: _emergencyContactController,
                  label: 'Emergency contact',
                  icon: Icons.contact_emergency_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                _ThalassemiaToggle(
                  value: _isThalassemiaPatient,
                  onChanged: (value) {
                    setState(() => _isThalassemiaPatient = value);
                  },
                ),
                const SizedBox(height: 16),
                _TextInput(
                  controller: _notesController,
                  label: 'Medical notes',
                  icon: Icons.description_outlined,
                  maxLines: 3,
                  required: false,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.onPrimary,
                            ),
                          )
                        : const Text('Save profile'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _prefillFromExistingProfile() {
    if (_didPrefill) return;
    final profile = ref.watch(patientProfileProvider).value;
    if (profile == null) return;

    _nameController.text =
        profile['fullName'] as String? ?? _nameController.text;
    _contactController.text = profile['contactNumber'] as String? ?? '';
    _addressController.text = profile['address'] as String? ?? '';
    _hospitalController.text = profile['primaryHospital'] as String? ?? '';
    _emergencyContactController.text =
        profile['emergencyContact'] as String? ?? '';
    _notesController.text = profile['medicalNotes'] as String? ?? '';
    _isThalassemiaPatient = profile['isThalassemiaPatient'] as bool? ?? false;
    final existingBloodGroup = profile['bloodGroup'] as String?;
    if (existingBloodGroup != null &&
        AppConfig.bloodGroups.contains(existingBloodGroup)) {
      _bloodGroup = existingBloodGroup;
    }
    _didPrefill = true;
  }
}

class _ThalassemiaToggle extends StatelessWidget {
  const _ThalassemiaToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primaryFixed,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.repeat, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thalassemia patient',
                  style: TextStyle(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Enable recurring blood pool features.',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeThumbColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.required = true,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: _inputDecoration(label: label, icon: icon),
      validator: (value) {
        if (!required) return null;
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }
        return null;
      },
    );
  }
}

InputDecoration _inputDecoration({
  required String label,
  required IconData icon,
}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: AppColors.surfaceContainerLowest,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.outlineVariant),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.outlineVariant),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
  );
}
