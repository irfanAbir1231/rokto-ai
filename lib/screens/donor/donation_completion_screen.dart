import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class DonorCompletionScreen extends ConsumerWidget {
  const DonorCompletionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;
    return ProcessScaffold(
      title: 'Donation Complete',
      subtitle: 'Post-donation confirmation',
      icon: Icons.verified,
      children: [
        ProcessStatusCard(
          title:
              'Thank you, ${workflow.donorRegistration?.name ?? 'donor'}',
          value: _statusValue(workflow),
          detail: _statusDetail(workflow, request),
        ),
        const SizedBox(height: 16),
        const ProcessInfoCard(
          title: 'Hospital confirmation steps',
          children: [
            ProcessChecklistItem(text: 'Hospital confirms donor screening result.'),
            ProcessChecklistItem(text: 'Hospital records collection after donation.'),
            ProcessChecklistItem(text: 'Hospital issues blood and approves request closure.'),
          ],
        ),
        const SizedBox(height: 16),
        const ProcessActionTile(
          icon: Icons.receipt_long,
          title: 'View donation record',
          subtitle: 'See hospital confirmation and patient request details.',
          route: '/donor/history-detail',
        ),
      ],
      bottomAction: ProcessBottomAction(
        label: workflow.donationComplete ? 'Go to History' : 'Check Current Status',
        icon: workflow.donationComplete ? Icons.history : Icons.refresh,
        onPressed: () {
          if (workflow.donationComplete) {
            context.go('/history');
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Waiting for hospital confirmation. Check again after staff update it.'),
            ),
          );
          context.go('/requests');
        },
      ),
    );
  }

  String _statusValue(WorkflowState workflow) {
    if (workflow.screeningFailed) return 'Screening not approved';
    if (workflow.donationComplete) return '1 unit recorded';
    if (workflow.requestProgress == RequestProgress.screeningPassed) {
      return 'Eligible, waiting collection';
    }
    return 'Waiting for hospital';
  }

  String _statusDetail(WorkflowState workflow, WorkflowRequest request) {
    if (workflow.screeningFailed) {
      return 'Hospital staff marked screening failed for request ${request.id}. You cannot continue this donation.';
    }
    if (workflow.donationComplete) {
      return 'Hospital staff confirmed collection and attached your unit to request ${request.id}.';
    }
    if (workflow.requestProgress == RequestProgress.screeningPassed) {
      return 'Hospital staff marked you eligible. Collection still needs hospital confirmation.';
    }
    return 'You are checked in. Hospital staff must confirm screening before collection can be recorded.';
  }
}
