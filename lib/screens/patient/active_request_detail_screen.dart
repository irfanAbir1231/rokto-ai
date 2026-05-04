import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class PatientActiveRequestDetailScreen extends ConsumerWidget {
  const PatientActiveRequestDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;
    return ProcessScaffold(
      title: 'Active Request',
      subtitle: request.id,
      icon: Icons.bloodtype,
      children: [
        ProcessStatusCard(
          title: 'Collection progress',
          value: '${request.unitsSecured}/${request.unitsNeeded} units',
          detail: workflow.requestClosed
              ? 'This request is closed and archived in patient history.'
              : '${WorkflowState.statusLabel(request.progress)}. ${request.patientName} needs ${request.bloodGroup} blood at ${request.ward}.',
        ),
        const SizedBox(height: 16),
        ProcessTimeline(
          steps: ['Request created', 'Hospital verified', 'Donor accepted', 'Donation pending'],
          activeIndex: request.progress.index > 3 ? 3 : request.progress.index,
        ),
        const SizedBox(height: 16),
        const ProcessActionTile(
          icon: Icons.location_on,
          title: 'Track accepted donor',
          subtitle: 'Contact donor and follow arrival status.',
          route: '/patient/donor-tracking',
        ),
      ],
      bottomAction: const ProcessBottomAction(
        label: 'Close Request',
        icon: Icons.task_alt,
        route: '/patient/complete-request',
      ),
    );
  }
}
