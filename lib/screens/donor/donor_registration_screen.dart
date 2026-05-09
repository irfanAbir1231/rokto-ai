import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../utils/validators/validators.dart';
import '../../widgets/app_page_app_bar.dart';
import '../../widgets/user_avatar.dart';

class DonorRegistrationScreen extends ConsumerStatefulWidget {
  const DonorRegistrationScreen({super.key});

  @override
  ConsumerState<DonorRegistrationScreen> createState() =>
      _DonorRegistrationScreenState();
}

class _DonorRegistrationScreenState
    extends ConsumerState<DonorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _locationController;
  late final TextEditingController _ageController;
  DateTime? _lastDonationDate;
  late final TextEditingController _notesController;
  late String _bloodGroup;
  bool _available = true;

  @override
  void initState() {
    super.initState();
    final existing = ref.read(workflowProvider).donorRegistration;
    final accountName = ref.read(userProfileProvider).value?.accountName;
    _nameController = TextEditingController(
      text: existing?.name ?? accountName ?? '',
    );
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _locationController = TextEditingController(text: existing?.location ?? '');
    _ageController = TextEditingController(
      text: existing?.age.toString() ?? '',
    );
    final existingDateStr = existing?.lastDonationDate;
    if (existingDateStr != null &&
        existingDateStr.isNotEmpty &&
        existingDateStr != 'Never') {
      _lastDonationDate = DateTime.tryParse(existingDateStr);
    }
    _notesController = TextEditingController(
      text: existing?.medicalNotes ?? '',
    );
    _bloodGroup = existing?.bloodGroup ?? AppConfig.bloodGroups.first;
    _available = existing?.available ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _ageController.dispose();

    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = ref.watch(workflowProvider).isDonorRegistered;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageAppBar.back(
        title: isEditing ? 'Edit Donor Profile' : 'Register as Donor',
        onBack: () => context.canPop() ? context.pop() : context.go('/home'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.volunteer_activism,
                      color: Colors.white,
                      size: 36,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isEditing
                          ? 'Update your donor profile'
                          : 'Complete your donor profile',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Hospitals and patients will see this information in the donor pool after you register.',
                      style: TextStyle(color: Colors.white, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _ProfilePhotoPicker(nameController: _nameController),
              const SizedBox(height: 14),
              _textField(
                controller: _nameController,
                label: 'Full name',
                icon: Icons.person,
                validator: Validators.validateName,
              ),
              const SizedBox(height: 14),
              _textField(
                controller: _phoneController,
                label: 'Phone number',
                icon: Icons.call,
                keyboardType: TextInputType.phone,
                validator: Validators.validatePhoneNumber,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _bloodGroup,
                decoration: _inputDecoration('Blood group', Icons.bloodtype),
                items: AppConfig.bloodGroups
                    .map(
                      (group) =>
                          DropdownMenuItem(value: group, child: Text(group)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _bloodGroup = value ?? _bloodGroup),
                validator: (value) => Validators.validateBloodGroup(value),
              ),
              const SizedBox(height: 14),
              _textField(
                controller: _locationController,
                label: 'Current location',
                icon: Icons.location_on,
                validator: Validators.validateLocation,
              ),
              const SizedBox(height: 14),
              _textField(
                controller: _ageController,
                label: 'Age',
                icon: Icons.cake,
                keyboardType: TextInputType.number,
                validator: Validators.validateAge,
              ),
              const SizedBox(height: 14),
              _buildDatePickerField(context),
              const SizedBox(height: 14),
              _textField(
                controller: _notesController,
                label: 'Medical notes',
                icon: Icons.medical_information,
                minLines: 3,
                maxLines: 4,
              ),
              const SizedBox(height: 14),
              SwitchListTile.adaptive(
                value: _available,
                onChanged: (value) => setState(() => _available = value),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                tileColor: AppColors.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppColors.surfaceVariant),
                ),
                title: const Text('Available for urgent requests'),
                subtitle: const Text(
                  'Patients and hospitals can include you in matching results.',
                ),
                activeColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: SizedBox(
            height: 52,
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.how_to_reg),
              label: Text(
                isEditing ? 'Save Donor Profile' : 'Register as Donor',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _isoDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Widget _buildDatePickerField(BuildContext context) {
    final text = _lastDonationDate != null ? _isoDate(_lastDonationDate!) : '';
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _lastDonationDate ??
              DateTime.now().subtract(const Duration(days: 90)),
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
        );
        if (picked != null) setState(() => _lastDonationDate = picked);
      },
      child: AbsorbPointer(
        child: TextFormField(
          key: ValueKey(text),
          initialValue: text,
          decoration: _inputDecoration('Last donation date', Icons.calendar_today)
              .copyWith(
            hintText: 'Tap to select date',
            suffixIcon: const Icon(Icons.date_range, color: AppColors.primary),
          ),
          validator: (_) => null,
        ),
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? hintText,
    int minLines = 1,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      validator:
          validator ??
          (value) {
            if (value == null || value.trim().isEmpty)
              return '$label is required.';
            return null;
          },
      decoration: _inputDecoration(label, icon).copyWith(hintText: hintText),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primary),
      filled: true,
      fillColor: AppColors.surfaceContainerLowest,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.surfaceVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final wasEditing = ref.read(workflowProvider).isDonorRegistered;
    final registration = DonorRegistration(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      bloodGroup: _bloodGroup,
      location: _locationController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      lastDonationDate:
          _lastDonationDate != null ? _isoDate(_lastDonationDate!) : '',
      medicalNotes: _notesController.text.trim(),
      available: _available,
    );

    try {
      await ref.read(donorServiceProvider).saveDonorProfile(
            name: registration.name,
            phone: registration.phone,
            bloodGroup: registration.bloodGroup,
            location: registration.location,
            age: registration.age,
            available: registration.available,
            lastDonationDateStr:
                _lastDonationDate != null ? _isoDate(_lastDonationDate!) : null,
            medicalNotes: registration.medicalNotes,
          );
      ref.read(workflowProvider.notifier).registerDonor(registration);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save donor profile: $error')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasEditing ? 'Donor profile updated.' : 'Donor profile registered.',
        ),
      ),
    );
    context.go(wasEditing ? '/profile' : '/home');
  }
}

class _ProfilePhotoPicker extends StatelessWidget {
  const _ProfilePhotoPicker({required this.nameController});

  final TextEditingController nameController;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Row(
        children: [
          UserAvatar(
            name: nameController.text.isEmpty ? 'Donor' : nameController.text,
            radius: 32,
            backgroundColor: AppColors.surfaceContainerLow,
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Profile image',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'Upload a photo, or keep the default avatar.',
                  style: TextStyle(
                    color: AppColors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Image upload option selected.')),
              );
            },
            icon: const Icon(Icons.upload),
            label: const Text('Upload'),
          ),
        ],
      ),
    );
  }
}
