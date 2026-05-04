import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class PatientDonorTrackingScreen extends ConsumerWidget {
  const PatientDonorTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donor = ref.watch(workflowProvider).donorRegistration;
    return ProcessScaffold(
      title: 'Donor Tracking',
      subtitle: 'Accepted donor arrival',
      icon: Icons.near_me,
      children: [
        if (donor == null)
          const ProcessInfoCard(
            title: 'Donor',
            children: [
              ProcessMetricRow(label: 'Status', value: 'No donor accepted yet'),
            ],
          )
        else
          ProcessProfileHeader(
            name: donor.name,
            bloodGroup: donor.bloodGroup,
            location: donor.location,
          ),
        const SizedBox(height: 16),
        const ProcessInfoCard(
          title: 'Live status',
          children: [
            ProcessMetricRow(label: 'ETA', value: 'Pending check-in'),
            ProcessMetricRow(label: 'Distance', value: 'Not available'),
            ProcessMetricRow(label: 'Status', value: 'Awaiting donor update'),
          ],
        ),
        const SizedBox(height: 16),
        ProcessActionTile(
          icon: Icons.call,
          title: 'Call donor',
          subtitle: donor?.phone ?? 'No donor contact available',
        ),
      ],
    );
  }
}
