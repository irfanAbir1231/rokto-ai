import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class HospitalDonorPoolScreen extends ConsumerWidget {
  const HospitalDonorPoolScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registeredDonor = ref.watch(workflowProvider).donorRegistration;

    return ProcessScaffold(
      title: 'Donor Pool',
      subtitle: 'Available compatible donors',
      icon: Icons.groups,
      children: [
        ProcessInfoCard(
          title: 'Registered donor pool',
          children: [
            if (registeredDonor != null)
              ProcessMetricRow(
                label: registeredDonor.name,
                value:
                    '${registeredDonor.bloodGroup}, ${registeredDonor.location}, ${registeredDonor.available ? 'available now' : 'currently unavailable'}',
              )
            else
              const ProcessMetricRow(
                label: 'Donors',
                value: 'No registered donors yet',
              ),
          ],
        ),
        const SizedBox(height: 16),
        const ProcessActionTile(
          icon: Icons.campaign,
          title: 'Send emergency broadcast',
          subtitle: 'Alert all verified compatible donors nearby.',
          route: '/hospital/emergency-broadcast',
        ),
      ],
    );
  }
}
