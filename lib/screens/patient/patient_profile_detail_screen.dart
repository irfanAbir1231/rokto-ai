import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class PatientProfileScreen extends ConsumerWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = ref.watch(workflowProvider).activeRequest;
    final hasRequest = ref.watch(workflowProvider).hasActiveRequest;
    return ProcessScaffold(
      title: 'Patient Profile',
      subtitle: hasRequest ? request.id : 'No active request',
      icon: Icons.person,
      children: [
        ProcessProfileHeader(
          name: hasRequest ? request.patientName : 'Patient',
          bloodGroup: hasRequest ? request.bloodGroup : 'Not set',
          location: hasRequest ? request.ward : 'No location set',
        ),
        const SizedBox(height: 16),
        ProcessInfoCard(
          title: 'Medical profile',
          children: [
            ProcessMetricRow(
              label: 'Blood group',
              value: hasRequest ? request.bloodGroup : 'Not set',
            ),
            ProcessMetricRow(
              label: 'Condition',
              value: hasRequest ? request.notes : 'No active request',
            ),
            ProcessMetricRow(
              label: 'Primary hospital',
              value: hasRequest ? request.ward : 'Not set',
            ),
          ],
        ),
      ],
    );
  }
}
