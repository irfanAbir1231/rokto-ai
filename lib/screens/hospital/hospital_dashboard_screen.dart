import 'package:flutter/material.dart' hide ErrorWidget;
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_config.dart';
import '../../models/hospital_profile.dart';
import '../../providers/async_providers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page_app_bar.dart';
import '../../widgets/app_card.dart';
import '../../widgets/notification_icon_button.dart';
import '../../widgets/state_widgets.dart';

class HospitalDashboardScreen extends ConsumerWidget {
  const HospitalDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryAsync = ref.watch(hospitalInventoryDetailsProvider);
    final requestsAsync = ref.watch(hospitalBloodRequestsProvider);
    final hospitalProfileAsync = ref.watch(hospitalProfileFirestoreProvider);

    return hospitalProfileAsync.when(
      loading: () => _buildShell(context, body: const _DashboardLoading()),
      error: (err, _) => _buildShell(
        context,
        body: _DashboardError(
          message: err.toString(),
          onRetry: () => ref.invalidate(hospitalProfileFirestoreProvider),
        ),
      ),
      data: (raw) {
        if (raw == null) return const _RegistrationPrompt();
        final profile = HospitalProfile.fromMap(raw['id'] as String? ?? '', raw);
        return _buildDashboard(context, ref, profile, inventoryAsync, requestsAsync);
      },
    );
  }

  Scaffold _buildShell(BuildContext context, {required Widget body}) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageAppBar.drawer(
        title: AppConfig.appName,
        actions: const [NotificationIconButton(color: AppColors.secondary)],
      ),
      body: body,
    );
  }

  Widget _buildDashboard(
    BuildContext context,
    WidgetRef ref,
    HospitalProfile profile,
    AsyncValue<List<Map<String, dynamic>>> inventoryAsync,
    AsyncValue<List<WorkflowRequest>> requestsAsync,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageAppBar.drawer(
        title: AppConfig.appName,
        actions: const [NotificationIconButton(color: AppColors.secondary)],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          ref.invalidate(hospitalProfileFirestoreProvider);
          ref.invalidate(hospitalInventoryDetailsProvider);
          ref.invalidate(hospitalBloodRequestsProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HospitalHero(profile: profile),
              const SizedBox(height: 24),
              _buildEmergencyBanner(context, inventoryAsync),
              const SizedBox(height: 32),
              _buildOverview(context, inventoryAsync, requestsAsync),
              const SizedBox(height: 32),
              _buildActiveRequests(context, requestsAsync),
              const SizedBox(height: 32),
              _buildAvailableDonors(context, inventoryAsync),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyBanner(
    BuildContext context,
    AsyncValue<List<Map<String, dynamic>>> inventoryAsync,
  ) {
    return inventoryAsync.when(
      loading: () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const LoadingWidget(message: 'Loading inventory...'),
      ),
      error: (error, st) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text('Unable to load inventory data'),
      ),
      data: (inventory) {
        Map<String, dynamic>? criticalItem;
        for (final item in inventory) {
          final units = item['units'] as int? ?? 0;
          final minimumUnits = item['minimumUnits'] as int? ?? 0;
          if (units <= minimumUnits) {
            criticalItem = item;
            break;
          }
        }

        if (criticalItem == null) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.errorContainer,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning, color: AppColors.error, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Critical Shortage: ${criticalItem['bloodGroup']}',
                      style: const TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Current inventory level is below minimum threshold (${criticalItem['units']} units remaining).',
                      style: const TextStyle(
                        color: AppColors.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () =>
                          context.push('/hospital/emergency-broadcast'),
                      icon: const Icon(Icons.campaign, size: 18),
                      label: const Text('Broadcast Urgent Need'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverview(
    BuildContext context,
    AsyncValue<List<Map<String, dynamic>>> inventoryAsync,
    AsyncValue<List<WorkflowRequest>> requestsAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: requestsAsync.when(
                loading: () => _buildStatCard(
                  icon: Icons.assignment_late,
                  label: 'Active Requests',
                  value: '--',
                  subtext: 'loading',
                  valueColor: AppColors.primary,
                ),
                error: (error, st) => _buildStatCard(
                  icon: Icons.assignment_late,
                  label: 'Active Requests',
                  value: '0',
                  subtext: 'error',
                  valueColor: AppColors.primary,
                ),
                data: (requests) => _buildStatCard(
                  icon: Icons.assignment_late,
                  label: 'Active Requests',
                  value: '${requests.length}',
                  subtext: requests.isNotEmpty
                      ? '${requests.where((r) => r.urgency == 'Urgent').length} urgent'
                      : 'none',
                  valueColor: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: inventoryAsync.when(
                loading: () => _buildStatCard(
                  icon: Icons.water_drop,
                  label: 'Blood Units',
                  value: '--',
                  subtext: 'loading',
                  valueColor: AppColors.tertiary,
                ),
                error: (_, __) => _buildStatCard(
                  icon: Icons.water_drop,
                  label: 'Blood Units',
                  value: '0',
                  subtext: 'in stock',
                  valueColor: AppColors.tertiary,
                ),
                data: (inventory) {
                  final total = inventory.fold<int>(
                    0,
                    (sum, item) => sum + ((item['units'] as int?) ?? 0),
                  );
                  return _buildStatCard(
                    icon: Icons.water_drop,
                    label: 'Blood Units',
                    value: '$total',
                    subtext: 'in stock',
                    valueColor: AppColors.tertiary,
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required String subtext,
    required Color valueColor,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.onSurfaceVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: valueColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                subtext,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActiveRequests(
    BuildContext context,
    AsyncValue<List<WorkflowRequest>> requestsAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Active Requests',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/requests'),
              child: const Text(
                'View All',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        requestsAsync.when(
          loading: () => const LoadingWidget(message: 'Loading requests...'),
          error: (error, st) =>
              ErrorWidget(message: error.toString(), onRetry: () {}),
          data: (requests) {
            if (requests.isEmpty) {
              return const EmptyStateWidget(
                title: 'No Active Requests',
                message: 'All blood requests have been fulfilled',
                icon: Icons.check_circle_outline,
              );
            }

            return Column(
              children: [
                for (
                  var i = 0;
                  i < (requests.length > 2 ? 2 : requests.length);
                  i++
                )
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: _buildRequestCard(
                      bloodGroup: requests[i].bloodGroup,
                      title: requests[i].patientName,
                      subtitle: '${requests[i].unitsNeeded} Units needed',
                      isUrgent: requests[i].urgency == 'Urgent',
                      matchStatus: WorkflowState.statusLabel(
                        requests[i].progress,
                      ),
                      matchStatusIcon: Icons.info,
                      matchStatusColor: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildRequestCard({
    required String bloodGroup,
    required String title,
    required String subtitle,
    required bool isUrgent,
    required String matchStatus,
    required IconData matchStatusIcon,
    required Color matchStatusColor,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isUrgent
                            ? AppColors.errorContainer
                            : AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        bloodGroup,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isUrgent
                              ? AppColors.error
                              : AppColors.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.onSurface,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isUrgent
                      ? AppColors.error.withValues(alpha: 0.1)
                      : AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: isUrgent
                        ? AppColors.error.withValues(alpha: 0.2)
                        : AppColors.surfaceDim,
                  ),
                ),
                child: Text(
                  isUrgent ? 'Immediate' : 'Standard',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: isUrgent
                        ? AppColors.error
                        : AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Status:',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                Row(
                  children: [
                    Icon(matchStatusIcon, size: 16, color: matchStatusColor),
                    const SizedBox(width: 4),
                    Text(
                      matchStatus,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: matchStatusColor,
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

  Widget _buildAvailableDonors(
    BuildContext context,
    AsyncValue<List<Map<String, dynamic>>> inventoryAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Blood Inventory',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: inventoryAsync.when(
            loading: () => const LoadingWidget(message: 'Loading inventory...'),
            error: (error, st) => const Text('Failed to load inventory'),
            data: (inventory) {
              if (inventory.isEmpty) {
                return const EmptyStateWidget(
                  title: 'No Inventory',
                  message: 'No blood inventory data available',
                  icon: Icons.water_drop_outlined,
                );
              }

              return Column(
                children: [
                  GridView.count(
                    crossAxisCount: 4,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    children: [
                      for (final item in inventory)
                        _buildInventoryItem(
                          item['bloodGroup'] ?? '?',
                          '${item['units'] ?? 0}',
                          ((item['units'] ?? 0) as int) <=
                                  ((item['minimumUnits'] ?? 0) as int)
                              ? AppColors.error
                              : AppColors.primary,
                          ((item['units'] ?? 0) as int) <=
                              ((item['minimumUnits'] ?? 0) as int),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(
                    height: 1,
                    color: AppColors.surfaceContainerLow,
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () => context.push('/hospital/inventory'),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View Full Inventory',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInventoryItem(
    String bloodGroup,
    String count,
    Color color,
    bool isCritical,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: isCritical
            ? AppColors.error.withValues(alpha: 0.1)
            : AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: isCritical
            ? Border.all(color: AppColors.error.withValues(alpha: 0.2))
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            bloodGroup,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          Text(
            count,
            style: TextStyle(
              fontSize: 12,
              color: isCritical ? AppColors.error : AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardLoading extends StatelessWidget {
  const _DashboardLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}

class _DashboardError extends StatelessWidget {
  const _DashboardError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 56, color: AppColors.error),
            const SizedBox(height: 16),
            const Text(
              'Could not load hospital data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegistrationPrompt extends StatelessWidget {
  const _RegistrationPrompt();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageAppBar.drawer(
        title: AppConfig.appName,
        actions: const [NotificationIconButton(color: AppColors.secondary)],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppColors.primaryFixed,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_hospital,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Register Your Hospital',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Complete your hospital profile to access the dashboard, manage inventory, and respond to blood requests.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => context.push('/hospital/register'),
                  icon: const Icon(Icons.app_registration),
                  label: const Text('Register Hospital'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HospitalHero extends StatelessWidget {
  const _HospitalHero({required this.profile});

  final HospitalProfile profile;

  @override
  Widget build(BuildContext context) {
    final initials = profile.hospitalName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryContainer],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials.isEmpty ? 'H' : initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.hospitalName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.place,
                            size: 14, color: Colors.white70),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${profile.city}${profile.division.isNotEmpty ? ', ${profile.division}' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _VerificationChip(status: profile.verificationStatus),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _HeroAction(
                  icon: Icons.add_circle_outline,
                  label: 'New Request',
                  onTap: () => context.push('/hospital/create-request'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HeroAction(
                  icon: Icons.edit_outlined,
                  label: 'Edit Profile',
                  onTap: () => context.push('/hospital/register'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerificationChip extends StatelessWidget {
  const _VerificationChip({required this.status});

  final HospitalVerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (status) {
      HospitalVerificationStatus.verified => (
          'Verified',
          Icons.verified,
          Colors.greenAccent,
        ),
      HospitalVerificationStatus.rejected => (
          'Rejected',
          Icons.block,
          Colors.orangeAccent,
        ),
      HospitalVerificationStatus.pending => (
          'Pending',
          Icons.hourglass_top,
          Colors.white,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroAction extends StatelessWidget {
  const _HeroAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
