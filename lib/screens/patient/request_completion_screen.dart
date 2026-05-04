import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class PatientRequestCompletionScreen extends ConsumerWidget {
  const PatientRequestCompletionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;
    final canClose = WorkflowState.canCloseRequest(request);
    return ProcessScaffold(
      title: 'Close Request',
      subtitle: 'Confirm fulfillment',
      icon: Icons.task_alt,
      children: [
        ProcessStatusCard(
          title: workflow.requestClosed ? 'Request closed' : 'Ready to close',
          value: '${request.unitsSecured}/${request.unitsNeeded} units fulfilled',
          detail: workflow.requestClosed
              ? 'The closed request now appears in patient history.'
              : canClose
                  ? 'Hospital staff marked this request fulfilled. You can now close it.'
                  : 'This request can close after the hospital issues the blood and marks it fulfilled.',
        ),
        const SizedBox(height: 16),
        const ProcessInfoCard(
          title: 'Closure checklist',
          children: [
            ProcessChecklistItem(text: 'Hospital staff confirmed collection.'),
            ProcessChecklistItem(text: 'Patient or attendant received update.'),
            ProcessChecklistItem(text: 'Donors will receive history records.'),
          ],
        ),
      ],
      bottomAction: ProcessBottomAction(
        label: 'Confirm Closed',
        icon: Icons.check,
        onPressed: () {
          if (!canClose) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Wait for hospital fulfillment before closing this request.')),
            );
            return;
          }
          ref.read(workflowProvider.notifier).closeRequest();
          context.go('/history');
        },
      ),
    );
  }
}
