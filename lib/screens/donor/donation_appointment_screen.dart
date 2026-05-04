import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class DonorAppointmentScreen extends ConsumerWidget {
  const DonorAppointmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;
    return ProcessScaffold(
      title: 'Donation Check-in',
      subtitle: 'Arrival and eligibility',
      icon: Icons.fact_check,
      children: [
        ProcessInfoCard(
          title: 'Appointment',
          children: [
            const ProcessMetricRow(label: 'Time', value: 'Today, 12:30 PM'),
            ProcessMetricRow(label: 'Counter', value: request.ward),
            const ProcessMetricRow(label: 'Token', value: 'DN-1024-A'),
            ProcessMetricRow(label: 'Status', value: WorkflowState.statusLabel(request.progress)),
          ],
        ),
        const SizedBox(height: 16),
        ProcessTimeline(
          steps: [
            'Arrive at emergency blood bank',
            'Verify donor ID and vitals',
            'Complete blood screening',
            'Donate and rest for 15 minutes',
          ],
          activeIndex: workflow.donorCheckedIn ? 1 : 0,
        ),
      ],
      bottomAction: ProcessBottomAction(
        label: 'Mark Check-in Complete',
        icon: Icons.login,
        onPressed: () {
          ref.read(workflowProvider.notifier).checkInDonor();
          context.push('/donor/completion');
        },
      ),
    );
  }
}
