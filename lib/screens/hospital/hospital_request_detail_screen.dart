import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/async_providers.dart';
import '../../providers/workflow_provider.dart';
import '../../widgets/process_page_components.dart';

class HospitalRequestDetailScreen extends ConsumerWidget {
  const HospitalRequestDetailScreen({super.key, this.requestId});

  final String? requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final id = requestId ?? workflow.activeRequestId;
    if (id.isNotEmpty) {
      final requestAsync = ref.watch(bloodRequestByIdProvider(id));
      return requestAsync.when(
        loading: () => const ProcessScaffold(
          title: 'Request Detail',
          subtitle: 'Loading',
          icon: Icons.assignment,
          children: [Center(child: CircularProgressIndicator())],
        ),
        error: (e, _) => ProcessScaffold(
          title: 'Request Detail',
          subtitle: 'Unavailable',
          icon: Icons.assignment,
          children: [Text('Failed to load request: $e')],
        ),
        data: (json) => _buildDetail(
          context,
          ref,
          WorkflowRequest.fromJson(json),
          workflow,
        ),
      );
    }
    final request = workflow.requestById(id);
    return _buildDetail(context, ref, request, workflow);
  }

  Widget _buildDetail(
    BuildContext context,
    WidgetRef ref,
    WorkflowRequest request,
    WorkflowState workflow,
  ) {
    return ProcessScaffold(
      title: 'Request Detail',
      subtitle: request.id,
      icon: Icons.assignment,
      children: [
        ProcessStatusCard(
          title: '${request.patientName} - ${WorkflowState.statusLabel(request.progress)}',
          value: '${request.unitsSecured}/${request.unitsNeeded} secured',
          detail: '${request.bloodGroup} ${request.urgency.toLowerCase()} request due ${request.deadline}.',
        ),
        const SizedBox(height: 16),
        ProcessInfoCard(
          title: 'Request data',
          children: [
            ProcessMetricRow(label: 'Patient', value: request.patientName),
            ProcessMetricRow(label: 'Blood group', value: request.bloodGroup),
            ProcessMetricRow(label: 'Ward', value: request.ward),
            ProcessMetricRow(label: 'Notes', value: request.notes),
          ],
        ),
        const SizedBox(height: 16),
        ProcessInfoCard(
          title: 'Matched donors',
          children: [
            if (workflow.donorRegistration == null)
              const ProcessMetricRow(
                label: 'Eligible donors',
                value: 'No registered donors yet',
              )
            else
              ProcessMetricRow(
                label: workflow.donorRegistration!.name,
                value: workflow.donorAccepted ? 'Accepted' : 'Available',
              ),
          ],
        ),
        const SizedBox(height: 16),
        ProcessActionTile(
          icon: Icons.edit,
          title: 'Update request status',
          subtitle: 'Screen donor, collect unit, issue blood, and close.',
          onTap: () {
            ref.read(workflowProvider.notifier).cacheRequest(request);
            context.push('/hospital/update-request?id=${request.id}');
          },
        ),
      ],
    );
  }
}
