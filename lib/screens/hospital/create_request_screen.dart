import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../models/hospital_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/process_page_components.dart';

class HospitalCreateRequestScreen extends ConsumerStatefulWidget {
  const HospitalCreateRequestScreen({super.key});

  @override
  ConsumerState<HospitalCreateRequestScreen> createState() => _HospitalCreateRequestScreenState();
}

class _HospitalCreateRequestScreenState extends ConsumerState<HospitalCreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientController = TextEditingController();
  final _unitsController = TextEditingController();
  final _deadlineController = TextEditingController();
  final _wardController = TextEditingController();
  final _notesController = TextEditingController();
  String _bloodGroup = AppConfig.bloodGroups.first;
  String _urgency = 'Urgent';

  @override
  void dispose() {
    _patientController.dispose();
    _unitsController.dispose();
    _deadlineController.dispose();
    _wardController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProcessScaffold(
      title: 'Create Request',
      subtitle: 'Hospital blood need',
      icon: Icons.add_circle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              _TextInput(label: 'Patient name', controller: _patientController),
              _PickerInput(
                label: 'Blood group',
                value: _bloodGroup,
                values: AppConfig.bloodGroups,
                onChanged: (value) => setState(() => _bloodGroup = value),
              ),
              _TextInput(
                label: 'Units needed',
                controller: _unitsController,
                keyboardType: TextInputType.number,
                validator: (value) {
                  final units = int.tryParse(value ?? '');
                  if (units == null || units < 1) return 'Enter at least 1 unit';
                  return null;
                },
              ),
              _PickerInput(
                label: 'Urgency',
                value: _urgency,
                values: const ['Critical', 'Urgent', 'High Priority', 'Routine'],
                onChanged: (value) => setState(() => _urgency = value),
              ),
              _TextInput(label: 'Deadline', controller: _deadlineController),
              _TextInput(label: 'Ward / counter', controller: _wardController),
              _TextInput(label: 'Clinical notes', controller: _notesController, maxLines: 3),
            ],
          ),
        ),
      ],
      bottomAction: ProcessBottomAction(
        label: 'Publish Request',
        icon: Icons.campaign,
        onPressed: _publish,
      ),
    );
  }

  void _publish() {
    if (!_formKey.currentState!.validate()) return;
    final nextId = 'REQ-${DateTime.now().millisecondsSinceEpoch}';
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final rawProfile = ref.read(hospitalProfileFirestoreProvider).value;
    final profile = rawProfile == null
        ? null
        : HospitalProfile.fromMap(rawProfile['id'] as String? ?? '', rawProfile);
    final hospitalName = profile?.hospitalName ?? '';
    final request = WorkflowRequest(
      id: nextId,
      patientName: _patientController.text.trim(),
      bloodGroup: _bloodGroup,
      unitsNeeded: int.parse(_unitsController.text.trim()),
      urgency: _urgency,
      deadline: _deadlineController.text.trim(),
      ward: _wardController.text.trim(),
      notes: _notesController.text.trim(),
      hospitalId: uid,
      hospitalName: hospitalName,
      isPublic: false,
      createdBy: uid,
      createdByRole: 'hospital',
    );
    ref.read(workflowProvider.notifier).publishRequest(request);
    context.push('/hospital/request-detail?id=$nextId');
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({
    required this.label,
    required this.controller,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator ?? (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.surfaceContainerLowest,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      ),
    );
  }
}

class _PickerInput extends StatelessWidget {
  const _PickerInput({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        items: values.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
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
