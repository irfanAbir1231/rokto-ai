import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_config.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page_app_bar.dart';
import '../../widgets/state_widgets.dart' hide ErrorWidget;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/async_providers.dart';
import '../../providers/filter_providers.dart';
import '../../providers/workflow_provider.dart';
import '../../widgets/notification_icon_button.dart';

class ManageRequestsScreen extends ConsumerWidget {
  const ManageRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(hospitalBloodRequestsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageAppBar.drawer(
        title: AppConfig.appName,
        actions: const [NotificationIconButton()],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPageHeader(context),
            const SizedBox(height: 24),
            _buildFilters(ref),
            const SizedBox(height: 24),
            requestsAsync.when(
              data: (requests) => _buildRequestsGrid(context, requests, ref),
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Failed to load requests: $e'),
              ),
            ),
            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/hospital/create-request'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildPageHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Active Requests',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Manage and track urgent blood requirements.',
          style: TextStyle(fontSize: 16, color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () => context.push('/hospital/create-request'),
            icon: const Icon(Icons.add, size: 20),
            label: const Text('Create New Request'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 4,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
              ),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters(WidgetRef ref) {
    final status = ref.watch(hospitalStatusFilterProvider);
    final bloodGroup = ref.watch(hospitalBloodGroupFilterProvider);
    final filtersActive =
        status != HospitalStatusFilter.all || bloodGroup != null;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _StatusDropdownChip(current: status),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => ref
                .read(hospitalStatusFilterProvider.notifier)
                .set(status == HospitalStatusFilter.critical
                    ? HospitalStatusFilter.all
                    : HospitalStatusFilter.critical),
            child: _buildFilterChip(
              'Critical',
              status == HospitalStatusFilter.critical,
            ),
          ),
          const SizedBox(width: 8),
          _BloodGroupDropdownChip(current: bloodGroup),
          if (filtersActive) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () => resetHospitalRequestFilters(ref),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Reset'),
            ),
          ],
        ],
      ),
    );
  }

  static Widget _buildFilterChip(
    String label,
    bool isSelected, {
    bool hasArrow = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryContainer : Colors.white,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: isSelected
              ? AppColors.primaryContainer
              : AppColors.surfaceVariant,
        ),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isSelected
                  ? AppColors.onPrimaryContainer
                  : AppColors.onSurfaceVariant,
            ),
          ),
          if (hasArrow) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              size: 16,
              color: isSelected
                  ? AppColors.onPrimaryContainer
                  : AppColors.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRequestsGrid(
    BuildContext context,
    List<WorkflowRequest> requests,
    WidgetRef ref,
  ) {
    final statusFilter = ref.watch(hospitalStatusFilterProvider);
    final bloodGroupFilter = ref.watch(hospitalBloodGroupFilterProvider);
    bool matches(WorkflowRequest r) {
      if (bloodGroupFilter != null && r.bloodGroup != bloodGroupFilter) {
        return false;
      }
      switch (statusFilter) {
        case HospitalStatusFilter.all:
          return true;
        case HospitalStatusFilter.critical:
          return r.urgency == 'Critical' || r.urgency == 'Urgent';
        case HospitalStatusFilter.inProgress:
          return r.progress.index < RequestProgress.fulfilled.index;
        case HospitalStatusFilter.fulfilled:
          return r.progress.index >= RequestProgress.fulfilled.index;
      }
    }

    final filtered = requests.where(matches).toList();
    if (requests.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.surfaceVariant),
        ),
        child: const Column(
          children: [
            Icon(Icons.assignment_outlined, color: AppColors.primary, size: 40),
            SizedBox(height: 12),
            Text(
              'No requests yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 4),
            Text(
              'Create a request to start tracking blood requirements.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    if (filtered.isEmpty) {
      return EmptyStateWidget(
        title: 'No matches',
        message: 'No requests match your filters.',
        icon: Icons.search_off,
        actionLabel: 'Reset filters',
        onAction: () => resetHospitalRequestFilters(ref),
      );
    }
    return Column(
      children: filtered.map((request) {
        final isCritical =
            request.urgency == 'Critical' || request.urgency == 'Urgent';
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildRequestCard(
            bloodGroup: request.bloodGroup,
            patientId: '#${request.id}',
            time: request.deadline,
            status: WorkflowState.statusLabel(request.progress),
            statusColor: isCritical ? AppColors.primary : AppColors.tertiary,
            statusBg: isCritical
                ? AppColors.errorContainer
                : AppColors.tertiary.withOpacity(0.1),
            statusIcon: isCritical ? Icons.warning : Icons.schedule,
            progress: request.unitsNeeded == 0
                ? 0
                : request.unitsSecured / request.unitsNeeded,
            currentUnits: request.unitsSecured,
            totalUnits: request.unitsNeeded,
            borderColor: isCritical ? AppColors.primary : AppColors.tertiary,
            isComplete:
                request.progress.index >= RequestProgress.fulfilled.index,
            onView: () {
              ref.read(workflowProvider.notifier).cacheRequest(request);
              context.push('/hospital/request-detail?id=${request.id}');
            },
            onEdit: () {
              ref.read(workflowProvider.notifier).cacheRequest(request);
              context.push('/hospital/update-request?id=${request.id}');
            },
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRequestCard({
    required String bloodGroup,
    required String patientId,
    required String time,
    required String status,
    required Color statusColor,
    required Color statusBg,
    required IconData statusIcon,
    required double progress,
    required int currentUnits,
    required int totalUnits,
    required Color borderColor,
    bool isComplete = false,
    VoidCallback? onView,
    VoidCallback? onEdit,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: borderColor, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, size: 12, color: statusColor),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    status,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (time.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              time,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bloodGroup,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Patient ID',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    patientId,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Collection Progress',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '$currentUnits / $totalUnits Units',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isComplete
                          ? const Color(0xFF10B981)
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppColors.surfaceVariant,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isComplete ? const Color(0xFF10B981) : borderColor,
                  ),
                  minHeight: 8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.surfaceVariant),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onView,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.surfaceVariant),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'View Details',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onEdit,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.surfaceVariant),
                  ),
                  child: const Icon(
                    Icons.edit,
                    size: 20,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusDropdownChip extends ConsumerWidget {
  const _StatusDropdownChip({required this.current});
  final HospitalStatusFilter current;

  static String _label(HospitalStatusFilter f) {
    switch (f) {
      case HospitalStatusFilter.all:
        return 'All Status';
      case HospitalStatusFilter.critical:
        return 'Critical';
      case HospitalStatusFilter.inProgress:
        return 'In Progress';
      case HospitalStatusFilter.fulfilled:
        return 'Fulfilled';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected = current != HospitalStatusFilter.all;
    return PopupMenuButton<HospitalStatusFilter>(
      onSelected: (v) =>
          ref.read(hospitalStatusFilterProvider.notifier).set(v),
      itemBuilder: (_) => HospitalStatusFilter.values
          .map((f) =>
              PopupMenuItem(value: f, child: Text(_label(f))))
          .toList(),
      child: ManageRequestsScreen._buildFilterChip(
        _label(current),
        isSelected,
        hasArrow: true,
      ),
    );
  }
}

class _BloodGroupDropdownChip extends ConsumerWidget {
  const _BloodGroupDropdownChip({required this.current});
  final String? current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = current ?? 'Blood Group';
    return PopupMenuButton<String?>(
      onSelected: (v) =>
          ref.read(hospitalBloodGroupFilterProvider.notifier).set(v),
      itemBuilder: (_) => [
        const PopupMenuItem<String?>(value: null, child: Text('All groups')),
        ...AppConfig.bloodGroups
            .map((g) => PopupMenuItem<String?>(value: g, child: Text(g))),
      ],
      child: ManageRequestsScreen._buildFilterChip(
        label,
        current != null,
        hasArrow: true,
      ),
    );
  }
}
