import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/filter_providers.dart';
import '../../providers/workflow_provider.dart';
import '../../services/donor/donor_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/donor_home_app_bar.dart';
import '../../widgets/state_widgets.dart';

class RequestsListScreen extends ConsumerStatefulWidget {
  const RequestsListScreen({super.key});

  @override
  ConsumerState<RequestsListScreen> createState() => _RequestsListScreenState();
}

class _RequestsListScreenState extends ConsumerState<RequestsListScreen> {
  late final TextEditingController _searchController;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(donorRequestSearchProvider);
    _searchController = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 300),
      () =>
          ref.read(donorRequestSearchProvider.notifier).set(value.trim()),
    );
  }

  static void _showRequestMap(BuildContext context, WorkflowRequest request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _RequestMapSheet(request: request),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;
    final donorBloodGroup = workflow.donorRegistration?.bloodGroup;
    final searchQuery = ref.watch(donorRequestSearchProvider);
    final filterMode = ref.watch(donorRequestFilterProvider);

    if (workflow.donorAccepted || workflow.donationComplete) {
      return _CurrentDonationScreen(workflow: workflow, request: request);
    }

    bool matchesFilter(WorkflowRequest item) {
      if (searchQuery.isNotEmpty) {
        final q = searchQuery.toLowerCase();
        final hay = '${item.ward} ${item.patientName} ${item.bloodGroup}'
            .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      switch (filterMode) {
        case DonorRequestFilterMode.all:
        case DonorRequestFilterMode.near:
          return true;
        case DonorRequestFilterMode.myBloodGroup:
          if (donorBloodGroup == null) return false;
          return DonorService.compatibleDonorGroupsFor(item.bloodGroup)
              .contains(donorBloodGroup);
        case DonorRequestFilterMode.urgent:
          final u = item.urgency.toLowerCase();
          return u.contains('critical') || u.contains('urgent');
      }
    }

    final filtered = workflow.requests.where(matchesFilter).toList();
    final standardFiltered = filtered
        .where((item) => item.id != workflow.activeRequestId)
        .toList();
    final filtersActive = searchQuery.isNotEmpty ||
        filterMode != DonorRequestFilterMode.all;

    return Scaffold(
      appBar: const DonorHomeAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Active Requests',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Find patients matching your profile in your vicinity.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),

            // Search Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                    color: AppColors.outlineVariant.withOpacity(0.4)),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  icon: const Icon(Icons.search,
                      color: AppColors.onSurfaceVariant),
                  hintText: 'Search by hospital, location or patient...',
                  border: InputBorder.none,
                  hintStyle:
                      const TextStyle(color: AppColors.onSurfaceVariant),
                  suffixIcon: searchQuery.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _debounce?.cancel();
                            ref
                                .read(donorRequestSearchProvider.notifier)
                                .set('');
                          },
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => ref
                        .read(donorRequestFilterProvider.notifier)
                        .set(DonorRequestFilterMode.all),
                    child: _buildFilterChip(
                      context,
                      label: 'All Requests',
                      icon: Icons.tune,
                      isSelected: filterMode == DonorRequestFilterMode.all,
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => ref
                        .read(donorRequestFilterProvider.notifier)
                        .set(DonorRequestFilterMode.myBloodGroup),
                    child: _buildFilterChip(
                      context,
                      label: donorBloodGroup == null
                          ? 'My Blood Group'
                          : '$donorBloodGroup Group',
                      icon: Icons.bloodtype,
                      iconColor: AppColors.primary,
                      isSelected:
                          filterMode == DonorRequestFilterMode.myBloodGroup,
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => ref
                        .read(donorRequestFilterProvider.notifier)
                        .set(DonorRequestFilterMode.near),
                    child: _buildFilterChip(
                      context,
                      label: 'Under 5km',
                      icon: Icons.near_me,
                      iconColor: AppColors.tertiary,
                      isSelected: filterMode == DonorRequestFilterMode.near,
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => ref
                        .read(donorRequestFilterProvider.notifier)
                        .set(DonorRequestFilterMode.urgent),
                    child: _buildFilterChip(
                      context,
                      label: 'Urgent Only',
                      icon: Icons.emergency,
                      backgroundColor:
                          AppColors.errorContainer.withOpacity(0.3),
                      textColor: AppColors.onErrorContainer,
                      isSelected: filterMode == DonorRequestFilterMode.urgent,
                    ),
                  ),
                  if (filtersActive) ...[
                    const SizedBox(width: 12),
                    TextButton.icon(
                      onPressed: () {
                        _searchController.clear();
                        _debounce?.cancel();
                        resetDonorRequestFilters(ref);
                      },
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Reset'),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (workflow.requests.isEmpty)
              const EmptyStateWidget(
                title: 'No requests found',
                message: 'Patient and hospital requests will appear here.',
                icon: Icons.bloodtype_outlined,
              )
            else if (filtered.isEmpty)
              EmptyStateWidget(
                title: 'No matches',
                message:
                    'No requests match your filters. Reset to see all.',
                icon: Icons.search_off,
                actionLabel: 'Reset filters',
                onAction: () {
                  _searchController.clear();
                  _debounce?.cancel();
                  resetDonorRequestFilters(ref);
                },
              )
            else ...[
              if (filtered.contains(request)) ...[
                _FeaturedUrgentCard(
                  request: request,
                  donorBloodGroup: donorBloodGroup,
                  isDonorRegistered: workflow.isDonorRegistered,
                  onMapTap: () => _showRequestMap(context, request),
                ),
                const SizedBox(height: 16),
              ],
            ],

            // Map Context Card
            _MapContextCard(requestCount: filtered.length),
            const SizedBox(height: 16),

            // Standard Request Cards
            for (final item in standardFiltered) ...[
              _StandardRequestCard(
                hospitalName:
                    item.ward.isEmpty ? 'Request location' : item.ward,
                bloodType: item.bloodGroup,
                compatibilityLabel:
                    _compatibilityLabel(donorBloodGroup, item.bloodGroup),
                requirement:
                    '${item.unitsNeeded} Unit${item.unitsNeeded == 1 ? '' : 's'} Needed',
                distance: item.urgency,
                time: item.deadline,
                isDonorRegistered: workflow.isDonorRegistered,
                onMapTap: () => _showRequestMap(context, item),
              ),
              const SizedBox(height: 16),
            ],

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  String _compatibilityLabel(String? donorBloodGroup, String requestBloodGroup) {
    if (donorBloodGroup == null) return 'Register donor profile';
    final compatibleGroups =
        DonorService.compatibleDonorGroupsFor(requestBloodGroup);
    if (!compatibleGroups.contains(donorBloodGroup)) {
      return 'Not compatible';
    }
    return donorBloodGroup == requestBloodGroup
        ? 'Exact blood group'
        : 'Compatible blood group';
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required IconData icon,
    bool isSelected = false,
    Color? iconColor,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primaryContainer
            : backgroundColor ?? AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? AppColors.primaryContainer
              : AppColors.outlineVariant.withOpacity(0.6),
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppColors.primaryContainer.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: isSelected
                ? AppColors.onPrimaryContainer
                : iconColor ?? AppColors.onSurface,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: isSelected
                      ? AppColors.onPrimaryContainer
                      : textColor ?? AppColors.onSurface,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

class _RequestMapSheet extends StatelessWidget {
  const _RequestMapSheet({required this.request});
  final WorkflowRequest request;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: AppColors.outlineVariant.withOpacity(0.4)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.location_on,
                      color: AppColors.primary, size: 40),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    request.ward.isEmpty
                        ? 'Location unavailable'
                        : request.ward,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tap below to view on Google Maps',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${request.bloodGroup} · ${request.patientName}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            '${request.unitsNeeded} unit${request.unitsNeeded == 1 ? '' : 's'} needed · ${request.deadline}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final query = Uri.encodeComponent(
                  request.ward.isEmpty ? 'blood donation' : request.ward,
                );
                final url = Uri.parse(
                  'https://www.google.com/maps/search/?api=1&query=$query',
                );
                if (await canLaunchUrl(url)) {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                }
              },
              icon: const Icon(Icons.map),
              label: const Text('Open in Google Maps'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentDonationScreen extends StatelessWidget {
  const _CurrentDonationScreen({
    required this.workflow,
    required this.request,
  });

  final WorkflowState workflow;
  final WorkflowRequest request;

  @override
  Widget build(BuildContext context) {
    final nextAction = _nextAction;

    return Scaffold(
      appBar: const DonorHomeAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Donation',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Continue the request you already accepted.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                    color: AppColors.primaryContainer.withOpacity(0.5)),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            request.bloodGroup,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              request.id,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              request.patientName,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: AppColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              request.ward,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  LinearProgressIndicator(
                    value: _progressValue,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    backgroundColor: AppColors.surfaceVariant,
                    color: AppColors.tertiary,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _StatusChip(
                        icon: Icons.flag,
                        label: WorkflowState.statusLabel(request.progress),
                      ),
                      _StatusChip(
                        icon: Icons.water_drop,
                        label:
                            '${request.unitsSecured}/${request.unitsNeeded} units secured',
                      ),
                      _StatusChip(
                        icon: Icons.schedule,
                        label: request.deadline,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _stateTitle,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _stateDescription,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => context.push(nextAction.route),
                      icon: Icon(nextAction.icon),
                      label: Text(nextAction.label),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.push('/home/request-details'),
              icon: const Icon(Icons.description),
              label: const Text('Review request details'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  double get _progressValue {
    if (workflow.screeningFailed) return 0.7;
    if (workflow.donationComplete) return 1;
    if (workflow.donorCheckedIn) return 0.7;
    return 0.35;
  }

  String get _stateTitle {
    if (workflow.screeningFailed) return 'Screening not approved';
    if (workflow.donationComplete) return 'Donation recorded';
    if (workflow.requestProgress == RequestProgress.screeningPassed) {
      return 'Screening approved';
    }
    if (workflow.donorCheckedIn) return 'Check-in complete';
    return 'Request accepted';
  }

  String get _stateDescription {
    if (workflow.screeningFailed) {
      return 'Hospital staff marked you not eligible for this donation. Please do not continue collection.';
    }
    if (workflow.donationComplete) {
      return 'Your unit is attached to this request. You can review the record from here.';
    }
    if (workflow.requestProgress == RequestProgress.screeningPassed) {
      return 'Hospital staff marked you eligible. Wait for collection, then staff will record the collected unit.';
    }
    if (workflow.donorCheckedIn) {
      return 'You are checked in. Hospital staff must confirm whether screening passed or failed.';
    }
    return 'Go to the hospital counter and mark check-in once staff verify your arrival.';
  }

  _DonationAction get _nextAction {
    if (workflow.screeningFailed) {
      return const _DonationAction(
        label: 'View Screening Result',
        route: '/donor/completion',
        icon: Icons.block,
      );
    }
    if (workflow.donationComplete) {
      return const _DonationAction(
        label: 'View Donation Record',
        route: '/donor/history-detail',
        icon: Icons.receipt_long,
      );
    }
    if (workflow.donorCheckedIn) {
      return const _DonationAction(
        label: 'View Hospital Status',
        route: '/donor/completion',
        icon: Icons.fact_check,
      );
    }
    return const _DonationAction(
      label: 'Continue to Check-in',
      route: '/donor/appointment',
      icon: Icons.login,
    );
  }
}

class _DonationAction {
  const _DonationAction({
    required this.label,
    required this.route,
    required this.icon,
  });

  final String label;
  final String route;
  final IconData icon;
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedUrgentCard extends StatelessWidget {
  const _FeaturedUrgentCard({
    required this.request,
    required this.donorBloodGroup,
    required this.isDonorRegistered,
    required this.onMapTap,
  });

  final WorkflowRequest request;
  final String? donorBloodGroup;
  final bool isDonorRegistered;
  final VoidCallback onMapTap;

  @override
  Widget build(BuildContext context) {
    final compatibilityLabel = _compatibilityLabel;
    final compatibilityIcon = _isCompatible
        ? Icons.check_circle
        : Icons.info_outline;
    final compatibilityColor =
        _isCompatible ? AppColors.tertiary : AppColors.onSurfaceVariant;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.errorContainer.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE53935).withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    AppColors.errorContainer.withOpacity(0.3),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          request.bloodGroup,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.error,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.warning,
                                        size: 12, color: Colors.white),
                                    SizedBox(width: 4),
                                    Text(
                                      'CRITICAL',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.schedule,
                                      size: 14,
                                      color: AppColors.onSurfaceVariant),
                                  const SizedBox(width: 4),
                                  Text(
                                    '2 hrs left',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            request.ward,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: AppColors.onSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            request.deadline,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.outlineVariant.withOpacity(0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Icon(
                            compatibilityIcon,
                            color: compatibilityColor,
                            size: 22,
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 96,
                            child: Text(
                              compatibilityLabel,
                              textAlign: TextAlign.end,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: compatibilityColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          Text(
                            'Compatibility',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                  fontSize: 10,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    border: Border.symmetric(
                      horizontal: BorderSide(
                        color: AppColors.surfaceContainer.withOpacity(0.6),
                      ),
                    ),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      _buildDetailItem(
                        context,
                        label: 'Distance',
                        value: '3.2 km',
                        icon: Icons.location_on,
                        iconColor: AppColors.tertiary,
                      ),
                      _buildDetailItem(
                        context,
                        label: 'Requirement',
                        value:
                            '${request.unitsNeeded} Unit${request.unitsNeeded == 1 ? '' : 's'}',
                        icon: Icons.water_drop,
                        iconColor: AppColors.primary,
                      ),
                      _buildDetailItem(
                        context,
                        label: 'Patient',
                        value: request.patientName,
                        icon: Icons.person,
                        iconColor: AppColors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => context.push(
                          isDonorRegistered
                              ? '/home/request-details'
                              : '/donor/register',
                        ),
                        icon: const Icon(Icons.favorite, size: 20),
                        label: const Text('Respond to Request'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 8,
                          shadowColor: AppColors.primary.withOpacity(0.4),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filled(
                      onPressed: onMapTap,
                      icon: const Icon(Icons.map),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surfaceContainerHigh,
                        foregroundColor: AppColors.primary,
                        minimumSize: const Size(52, 52),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool get _isCompatible {
    if (donorBloodGroup == null) return false;
    return DonorService.compatibleDonorGroupsFor(request.bloodGroup)
        .contains(donorBloodGroup);
  }

  String get _compatibilityLabel {
    if (donorBloodGroup == null) return 'Register donor';
    if (!_isCompatible) return 'Not compatible';
    return donorBloodGroup == request.bloodGroup
        ? 'Exact blood group'
        : 'Compatible';
  }

  Widget _buildDetailItem(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(icon, size: 18, color: iconColor),
            const SizedBox(width: 6),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MapContextCard extends StatelessWidget {
  const _MapContextCard({required this.requestCount});

  final int requestCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.2)),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              AppColors.surfaceContainer,
              AppColors.surfaceContainer.withOpacity(0.8),
              Colors.transparent,
            ],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Explore Map View',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  '$requestCount request${requestCount == 1 ? '' : 's'} available',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.map, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _StandardRequestCard extends StatelessWidget {
  final String hospitalName;
  final String bloodType;
  final String compatibilityLabel;
  final String requirement;
  final String distance;
  final String time;
  final bool isDonorRegistered;
  final VoidCallback onMapTap;
  final Color? bloodTypeBgColor;
  final Color? bloodTypeTextColor;

  const _StandardRequestCard({
    required this.hospitalName,
    required this.bloodType,
    required this.compatibilityLabel,
    required this.requirement,
    required this.distance,
    required this.time,
    required this.isDonorRegistered,
    required this.onMapTap,
    this.bloodTypeBgColor,
    this.bloodTypeTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: bloodTypeBgColor ?? AppColors.primaryContainer,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.primary.withOpacity(0.1)),
                      ),
                      child: Center(
                        child: Text(
                          bloodType,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                color: bloodTypeTextColor ??
                                    AppColors.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hospitalName,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  color: AppColors.onSurface,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            time,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  compatibilityLabel,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceContainer),
            ),
            child: Wrap(
              spacing: 24,
              runSpacing: 8,
              children: [
                _buildSmallInfo(
                  context,
                  icon: Icons.water_drop,
                  label: requirement,
                  iconColor: AppColors.primary,
                ),
                _buildSmallInfo(
                  context,
                  icon: Icons.location_on,
                  label: distance,
                  iconColor: AppColors.tertiary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push(
                    isDonorRegistered
                        ? '/home/request-details'
                        : '/donor/register',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Review Details',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onMapTap,
                icon: const Icon(Icons.map_outlined),
                color: AppColors.primary,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primaryContainer.withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSmallInfo(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color iconColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
