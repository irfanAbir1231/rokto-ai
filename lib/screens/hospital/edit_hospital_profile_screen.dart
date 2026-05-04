import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/process_page_components.dart';

class HospitalEditProfileScreen extends ConsumerStatefulWidget {
  const HospitalEditProfileScreen({super.key});

  @override
  ConsumerState<HospitalEditProfileScreen> createState() => _HospitalEditProfileScreenState();
}

class _HospitalEditProfileScreenState extends ConsumerState<HospitalEditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _wardController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(workflowProvider).hospitalProfile;
    _nameController = TextEditingController(text: profile.name);
    _addressController = TextEditingController(text: profile.address);
    _wardController = TextEditingController(text: profile.ward);
    _phoneController = TextEditingController(text: profile.phone);
    _emailController = TextEditingController(text: profile.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _wardController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProcessScaffold(
      title: 'Edit Hospital',
      subtitle: 'Facility profile',
      icon: Icons.local_hospital,
      children: [
        _Field(label: 'Hospital name', controller: _nameController),
        _Field(label: 'Address', controller: _addressController),
        _Field(label: 'Blood bank ward', controller: _wardController),
        _Field(label: 'Phone', controller: _phoneController),
        _Field(label: 'Email', controller: _emailController),
      ],
      bottomAction: ProcessBottomAction(
        label: 'Save Profile',
        icon: Icons.save,
        onPressed: () {
          ref.read(workflowProvider.notifier).saveHospitalProfile(
                HospitalProfileDraft(
                  name: _nameController.text.trim(),
                  address: _addressController.text.trim(),
                  ward: _wardController.text.trim(),
                  phone: _phoneController.text.trim(),
                  email: _emailController.text.trim(),
                ),
              );
        },
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.surfaceContainerLowest,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
