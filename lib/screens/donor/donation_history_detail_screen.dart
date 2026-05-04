import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class DonorHistoryDetailScreen extends ConsumerWidget {
  const DonorHistoryDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;
    final hasCurrentDonation = workflow.donationComplete;

    return ProcessScaffold(
      title: 'Donation Record',
      subtitle: hasCurrentDonation ? request.deadline : 'No donation selected',
      icon: Icons.description,
      children: [
        ProcessInfoCard(
          title: hasCurrentDonation ? request.ward : 'Donation details',
          children: [
            ProcessMetricRow(
              label: 'Patient',
              value: hasCurrentDonation ? request.patientName : 'No record',
            ),
            ProcessMetricRow(
              label: 'Location',
              value: hasCurrentDonation ? request.ward : 'No record',
            ),
            ProcessMetricRow(
              label: 'Blood group',
              value: hasCurrentDonation ? request.bloodGroup : 'No record',
            ),
            ProcessMetricRow(
              label: 'Certificate',
              value: hasCurrentDonation ? 'Locally verified' : 'Unavailable',
            ),
          ],
        ),
        const SizedBox(height: 16),
        const ProcessTimeline(
          steps: ['Donor checked in', 'Screening passed', 'Donation collected', 'History updated'],
          activeIndex: 3,
        ),
      ],
    );
  }
}
