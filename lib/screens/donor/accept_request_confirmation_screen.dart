import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class DonorAcceptConfirmationScreen extends ConsumerWidget {
  const DonorAcceptConfirmationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;
    final selectedUnits =
        int.tryParse(
          GoRouterState.of(context).uri.queryParameters['units'] ?? '',
        ) ??
        workflow.donorCommittedUnits;
    final committedUnits = selectedUnits.clamp(1, request.unitsNeeded).toInt();

    if (!workflow.isDonorRegistered) {
      return const ProcessScaffold(
        title: 'Register Required',
        subtitle: 'Register as a donor before accepting requests',
        icon: Icons.how_to_reg,
        bottomAction: ProcessBottomAction(
          label: 'Register as Donor',
          icon: Icons.arrow_forward,
          route: '/donor/register',
        ),
        children: [
          ProcessStatusCard(
            title: 'Donor profile missing',
            value: 'Registration needed',
            detail:
                'Complete your donor information so patients and hospitals can verify and contact you.',
          ),
        ],
      );
    }

    return ProcessScaffold(
      title: 'Confirm Donation',
      subtitle: 'Commit to ${request.id}',
      icon: Icons.volunteer_activism,
      bottomAction: ProcessBottomAction(
        label: 'Confirm and Continue',
        icon: Icons.check_circle,
        onPressed: () {
          ref
              .read(workflowProvider.notifier)
              .acceptDonation(committedUnits: committedUnits);
          context.push('/donor/appointment');
        },
      ),
      children: [
        ProcessStatusCard(
          title: 'You are accepting',
          value:
              '$committedUnits ${request.bloodGroup} unit${committedUnits == 1 ? '' : 's'}',
          detail:
              '${request.patientName} needs ${request.unitsNeeded} unit${request.unitsNeeded == 1 ? '' : 's'} at ${request.ward}.',
        ),
        const SizedBox(height: 16),
        const ProcessInfoCard(
          title: 'Before you commit',
          children: [
            ProcessChecklistItem(text: 'I am feeling healthy today.'),
            ProcessChecklistItem(text: 'I have eaten and had water recently.'),
            ProcessChecklistItem(
              text: 'I can reach the blood bank before 2:00 PM.',
            ),
          ],
        ),
      ],
    );
  }
}
