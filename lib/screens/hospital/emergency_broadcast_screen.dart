import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class HospitalEmergencyBroadcastScreen extends ConsumerWidget {
  const HospitalEmergencyBroadcastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;
    final donorCount = workflow.donorRegistration == null ? 0 : 1;
    return ProcessScaffold(
      title: 'Emergency Broadcast',
      subtitle: workflow.broadcastCount == 0 ? 'Rapid donor outreach' : '${workflow.broadcastCount} broadcast sent',
      icon: Icons.campaign,
      children: [
        ProcessStatusCard(
          title: request.bloodGroup.isEmpty
              ? 'No request selected'
              : '${request.bloodGroup} ${request.urgency.toLowerCase()} alert',
          value: '$donorCount donor${donorCount == 1 ? '' : 's'}',
          detail:
              'Registered compatible donors in local storage will receive the broadcast state update.',
        ),
        const SizedBox(height: 16),
        ProcessFormFieldCard(
          label: 'Message',
          value: request.id.isEmpty
              ? 'Create or select a request before broadcasting.'
              : '${request.urgency} ${request.bloodGroup} blood needed at ${request.ward} before ${request.deadline}.',
        ),
        const ProcessFormFieldCard(label: 'Escalation', value: 'Repeat alert after 15 minutes if under-filled.'),
      ],
      bottomAction: ProcessBottomAction(
        label: 'Send Broadcast',
        icon: Icons.campaign,
        onPressed: () => ref.read(workflowProvider.notifier).notifyDonors(),
      ),
    );
  }
}
