import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/async_providers.dart';
import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class HospitalUpdateRequestStatusScreen extends ConsumerWidget {
  const HospitalUpdateRequestStatusScreen({super.key, this.requestId});

  final String? requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final id = requestId ?? workflow.activeRequestId;
    if (id.isNotEmpty) {
      final requestAsync = ref.watch(bloodRequestByIdProvider(id));
      return requestAsync.when(
        loading: () => const ProcessScaffold(
          title: 'Update Status',
          subtitle: 'Loading',
          icon: Icons.edit_note,
          children: [Center(child: CircularProgressIndicator())],
        ),
        error: (e, _) => ProcessScaffold(
          title: 'Update Status',
          subtitle: 'Unavailable',
          icon: Icons.edit_note,
          children: [Text('Failed to load request: $e')],
        ),
        data: (json) => _buildStatusEditor(
          context,
          ref,
          WorkflowRequest.fromJson(json),
        ),
      );
    }
    return _buildStatusEditor(
      context,
      ref,
      workflow.requestById(id),
    );
  }

  Widget _buildStatusEditor(
    BuildContext context,
    WidgetRef ref,
    WorkflowRequest request,
  ) {
    final notifier = ref.read(workflowProvider.notifier);
    final activeIndex = _timelineIndex(request.progress);

    return ProcessScaffold(
      title: 'Update Status',
      subtitle: request.id,
      icon: Icons.edit_note,
      children: [
        ProcessTimeline(
          steps: const [
            'Published',
            'Donors notified',
            'Donor accepted',
            'Donor arrived',
            'Screening decision',
            'Unit collected',
            'Issued to patient',
            'Fulfilled',
            'Closed',
          ],
          activeIndex: activeIndex,
        ),
        const SizedBox(height: 16),
        ProcessInfoCard(
          title: 'Hospital actions',
          children: [
            ProcessMetricRow(label: 'Current', value: WorkflowState.statusLabel(request.progress)),
            ProcessMetricRow(label: 'Blood', value: '${request.bloodGroup}, ${request.unitsNeeded} unit(s)'),
            ProcessMetricRow(label: 'Ward', value: request.ward),
          ],
        ),
        const SizedBox(height: 16),
        _StatusAction(
          icon: Icons.campaign,
          title: 'Broadcast to donors',
          enabled: request.progress.index <= RequestProgress.published.index,
          onTap: () {
            notifier.cacheRequest(request);
            notifier.notifyDonors();
          },
        ),
        _StatusAction(
          icon: Icons.how_to_reg,
          title: 'Mark donor arrived',
          enabled: request.progress == RequestProgress.accepted,
          onTap: () {
            notifier.cacheRequest(request);
            notifier.checkInDonor();
          },
        ),
        _StatusAction(
          icon: Icons.health_and_safety,
          title: 'Confirm donor eligible',
          enabled: request.progress == RequestProgress.donorArrived,
          onTap: () {
            notifier.cacheRequest(request);
            notifier.passScreening();
          },
        ),
        _StatusAction(
          icon: Icons.block,
          title: 'Mark screening failed',
          enabled: request.progress == RequestProgress.donorArrived,
          onTap: () {
            notifier.cacheRequest(request);
            notifier.failScreening();
          },
        ),
        _StatusAction(
          icon: Icons.bloodtype,
          title: 'Confirm blood collection completed',
          enabled: request.progress == RequestProgress.screeningPassed,
          onTap: () {
            notifier.cacheRequest(request);
            notifier.collectUnit();
          },
        ),
        _StatusAction(
          icon: Icons.local_hospital,
          title: 'Issue blood to patient',
          enabled: request.progress == RequestProgress.unitCollected,
          onTap: () {
            notifier.cacheRequest(request);
            notifier.issueBloodToPatient();
          },
        ),
        _StatusAction(
          icon: Icons.task_alt,
          title: 'Approve patient request closure',
          enabled: request.progress == RequestProgress.issuedToPatient,
          onTap: () {
            notifier.cacheRequest(request);
            notifier.markFulfilled();
          },
        ),
      ],
      bottomAction: ProcessBottomAction(
        label: 'Close Request',
        icon: Icons.check_circle,
        onPressed: () {
          notifier.cacheRequest(request);
          if (!WorkflowState.canCloseRequest(request)) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Approve fulfillment before closing this request.'),
              ),
            );
            return;
          }
          notifier.closeRequest();
          context.go('/requests');
        },
      ),
    );
  }

  int _timelineIndex(RequestProgress progress) {
    switch (progress) {
      case RequestProgress.draft:
      case RequestProgress.published:
        return 0;
      case RequestProgress.notified:
        return 1;
      case RequestProgress.accepted:
        return 2;
      case RequestProgress.donorArrived:
        return 3;
      case RequestProgress.screeningFailed:
      case RequestProgress.screeningPassed:
        return 4;
      case RequestProgress.unitCollected:
        return 5;
      case RequestProgress.issuedToPatient:
        return 6;
      case RequestProgress.fulfilled:
        return 7;
      case RequestProgress.closed:
        return 8;
    }
  }
}

class _StatusAction extends StatelessWidget {
  const _StatusAction({
    required this.icon,
    required this.title,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: enabled ? 1 : 0.45,
        child: ProcessActionTile(
          icon: icon,
          title: title,
          subtitle: enabled ? 'Tap to record this hospital step.' : 'Already completed or not needed.',
          onTap: enabled ? onTap : null,
        ),
      ),
    );
  }
}
