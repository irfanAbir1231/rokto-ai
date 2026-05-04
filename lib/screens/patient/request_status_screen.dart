import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/donor_home_app_bar.dart';
import '../../widgets/process_page_components.dart';

class RequestStatusScreen extends ConsumerWidget {
  const RequestStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const DonorHomeAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(
              'Request Status',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
            ),
            const SizedBox(height: 16),
            ProcessStatusCard(
              title: workflow.requestStatusLabel,
              value: '${workflow.unitsSecured}/${request.unitsNeeded} units',
              detail:
                  '${request.patientName} at ${request.ward}. This is the same request shown on home, AI matching, and hospital screens.',
            ),
            const SizedBox(height: 24),
            ProcessTimeline(
              steps: const [
                'Request created',
                'Donors notified',
                'Donor accepted',
                'Donor arrived',
                'Units fulfilled',
                'Request closed',
              ],
              activeIndex: workflow.requestProgress.index > 5 ? 5 : workflow.requestProgress.index,
            ),
            const SizedBox(height: 24),
            Text(
              'Accepted Donors',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (workflow.donorAccepted)
              ProcessActionTile(
                icon: Icons.person_pin_circle,
                title: 'Assigned donor',
                subtitle: workflow.donorCheckedIn
                    ? 'Checked in at blood bank'
                    : 'Accepted and preparing to arrive',
                route: '/patient/donor-tracking',
              )
            else
              const ProcessStaticTile(
                icon: Icons.hourglass_empty,
                title: 'Waiting for acceptance',
                subtitle: 'Notify top AI matches or send a hospital broadcast to move this forward.',
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
