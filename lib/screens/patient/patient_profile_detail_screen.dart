import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class PatientProfileScreen extends ConsumerWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = ref.watch(workflowProvider).activeRequest;
    final hasRequest = ref.watch(workflowProvider).hasActiveRequest;
    final account = ref.watch(userProfileProvider).value;
    final profile = ref.watch(patientProfileProvider).value;
    final name =
        profile?['fullName'] as String? ??
        account?.displayName ??
        (hasRequest ? request.patientName : 'Patient');
    final bloodGroup =
        profile?['bloodGroup'] as String? ??
        (hasRequest ? request.bloodGroup : 'Not set');
    final location =
        profile?['address'] as String? ??
        (hasRequest ? request.ward : 'No location set');
    final hospital =
        profile?['primaryHospital'] as String? ??
        (hasRequest ? request.ward : 'Not set');
    final isThalassemiaPatient =
        profile?['isThalassemiaPatient'] as bool? ?? false;
    final notes =
        profile?['medicalNotes'] as String? ??
        (hasRequest ? request.notes : 'No medical notes set');
    return ProcessScaffold(
      title: 'Patient Profile',
      subtitle:
          account?.email ?? (hasRequest ? request.id : 'No active request'),
      icon: Icons.person,
      bottomAction: ProcessBottomAction(
        label: 'Edit Profile',
        icon: Icons.edit,
        onPressed: () => context.push('/patient/profile-setup?return=/profile'),
      ),
      children: [
        ProcessProfileHeader(
          name: name,
          bloodGroup: bloodGroup,
          location: location,
        ),
        const SizedBox(height: 16),
        ProcessInfoCard(
          title: 'Medical profile',
          children: [
            ProcessMetricRow(label: 'Blood group', value: bloodGroup),
            ProcessMetricRow(
              label: 'Thalassemia',
              value: isThalassemiaPatient ? 'Enabled' : 'Not enabled',
            ),
            ProcessMetricRow(
              label: 'Condition',
              value: notes.trim().isEmpty ? 'No medical notes set' : notes,
            ),
            ProcessMetricRow(label: 'Primary hospital', value: hospital),
          ],
        ),
        if (isThalassemiaPatient) ...[
          const SizedBox(height: 16),
          ProcessActionTile(
            icon: Icons.repeat,
            title: 'Thalassemia recurring blood',
            subtitle:
                'Create a five-donor pool for scheduled transfusion support.',
            route: '/patient/thalassemia-groups',
          ),
        ],
      ],
    );
  }
}
