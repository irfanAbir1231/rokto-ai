import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class PatientThalassemiaCarePlanScreen extends ConsumerWidget {
  const PatientThalassemiaCarePlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donor = ref.watch(workflowProvider).donorRegistration;
    final request = ref.watch(workflowProvider).activeRequest;
    return ProcessScaffold(
      title: 'Care Plan',
      subtitle: 'Recurring donor pool',
      icon: Icons.calendar_month,
      children: [
        ProcessStatusCard(
          title: 'Monthly transfusion plan',
          value: request.deadline.isEmpty ? 'Next session not scheduled' : 'Next: ${request.deadline}',
          detail: 'Rokto AI will notify the standing donor pool 72 hours before each session.',
        ),
        const SizedBox(height: 16),
        ProcessInfoCard(
          title: 'Preferred donor pool',
          children: [
            if (donor == null)
              const ProcessMetricRow(
                label: 'Donors',
                value: 'No preferred donors saved yet',
              )
            else
              ProcessMetricRow(
                label: donor.name,
                value: '${donor.bloodGroup}, ${donor.location}',
              ),
          ],
        ),
      ],
    );
  }
}
