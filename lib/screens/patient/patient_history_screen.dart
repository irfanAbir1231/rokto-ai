import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class PatientHistoryScreen extends ConsumerWidget {
  const PatientHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final requests = workflow.requests;
    final isThalassemiaPatient =
        ref.watch(patientProfileProvider).value?['isThalassemiaPatient']
            as bool? ??
        false;

    return ProcessScaffold(
      title: 'Patient History',
      subtitle: 'Requests and transfusions',
      icon: Icons.history,
      children: [
        for (final request in requests) ...[
          ProcessActionTile(
            icon: request.progress == RequestProgress.closed
                ? Icons.check_circle
                : Icons.bloodtype,
            title: request.id,
            subtitle:
                '${request.bloodGroup} ${request.urgency.toLowerCase()} request, ${request.unitsSecured} of ${request.unitsNeeded} units secured. ${WorkflowState.statusLabel(request.progress)}.',
            onTap: () {
              ref.read(workflowProvider.notifier).selectRequest(request.id);
              context.push('/patient/active-request');
            },
          ),
          const SizedBox(height: 12),
        ],
        const ProcessStaticTile(
          icon: Icons.check_circle,
          title: 'REQ-8120',
          subtitle: 'Closed on Feb 12, 2026 with 2 units collected.',
        ),
        if (isThalassemiaPatient) ...[
          const SizedBox(height: 12),
          const ProcessActionTile(
            icon: Icons.calendar_month,
            title: 'Recurring care',
            subtitle: 'Monthly transfusion plan is active.',
            route: '/patient/thalassemia-care',
          ),
        ],
      ],
    );
  }
}
