import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class HospitalRequestDetailScreen extends ConsumerWidget {
  const HospitalRequestDetailScreen({super.key, this.requestId});

  final String? requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.requestById(requestId ?? workflow.activeRequestId);

    return ProcessScaffold(
      title: 'Request Detail',
      subtitle: request.id,
      icon: Icons.assignment,
      children: [
        ProcessStatusCard(
          title: '${request.patientName} - ${WorkflowState.statusLabel(request.progress)}',
          value: '${request.unitsSecured}/${request.unitsNeeded} secured',
          detail: '${request.bloodGroup} ${request.urgency.toLowerCase()} request due ${request.deadline}.',
        ),
        const SizedBox(height: 16),
        ProcessInfoCard(
          title: 'Request data',
          children: [
            ProcessMetricRow(label: 'Patient', value: request.patientName),
            ProcessMetricRow(label: 'Blood group', value: request.bloodGroup),
            ProcessMetricRow(label: 'Ward', value: request.ward),
            ProcessMetricRow(label: 'Notes', value: request.notes),
          ],
        ),
        const SizedBox(height: 16),
        ProcessInfoCard(
          title: 'Matched donors',
          children: [
            if (workflow.donorRegistration == null)
              const ProcessMetricRow(
                label: 'Eligible donors',
                value: 'No registered donors yet',
              )
            else
              ProcessMetricRow(
                label: workflow.donorRegistration!.name,
                value: workflow.donorAccepted ? 'Accepted' : 'Available',
              ),
          ],
        ),
        const SizedBox(height: 16),
        ProcessActionTile(
          icon: Icons.edit,
          title: 'Update request status',
          subtitle: 'Screen donor, collect unit, issue blood, and close.',
          route: '/hospital/update-request?id=${request.id}',
        ),
      ],
    );
  }
}
