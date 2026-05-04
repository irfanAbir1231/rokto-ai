import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/process_page_components.dart';

class HospitalStaffManagementScreen extends ConsumerStatefulWidget {
  const HospitalStaffManagementScreen({super.key});

  @override
  ConsumerState<HospitalStaffManagementScreen> createState() => _HospitalStaffManagementScreenState();
}

class _HospitalStaffManagementScreenState extends ConsumerState<HospitalStaffManagementScreen> {
  final _nameController = TextEditingController();
  final _roleController = TextEditingController(text: 'Blood Bank Staff');
  String _permission = 'Donor check-in';

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workflow = ref.watch(workflowProvider);
    return ProcessScaffold(
      title: 'Staff Management',
      subtitle: '${workflow.staffCount} blood bank staff',
      icon: Icons.badge,
      children: [
        ...workflow.staff.map(
          (member) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProcessStaticTile(
              icon: member.active ? Icons.verified_user : Icons.person_off,
              title: member.name,
              subtitle: '${member.role} • ${member.permission}',
            ),
          ),
        ),
        const SizedBox(height: 8),
        ProcessInfoCard(
          title: 'Add staff member',
          children: [
            _Field(label: 'Name', controller: _nameController),
            _Field(label: 'Role', controller: _roleController),
            DropdownButtonFormField<String>(
              value: _permission,
              items: const [
                DropdownMenuItem(value: 'Full access', child: Text('Full access')),
                DropdownMenuItem(value: 'Donor check-in', child: Text('Donor check-in')),
                DropdownMenuItem(value: 'Inventory updates', child: Text('Inventory updates')),
                DropdownMenuItem(value: 'Request management', child: Text('Request management')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _permission = value);
              },
              decoration: InputDecoration(
                labelText: 'Permission',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ],
      bottomAction: ProcessBottomAction(
        label: 'Add Staff Member',
        icon: Icons.person_add,
        onPressed: () {
          if (_nameController.text.trim().isEmpty) return;
          ref.read(workflowProvider.notifier).addStaffMember(
                StaffMember(
                  name: _nameController.text.trim(),
                  role: _roleController.text.trim(),
                  permission: _permission,
                ),
              );
          _nameController.clear();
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
