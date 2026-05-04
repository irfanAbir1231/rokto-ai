import 'package:flutter/material.dart' hide ErrorWidget;
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_config.dart';
import '../../providers/async_providers.dart';
import '../../providers/navigation_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/notification_icon_button.dart';
import '../../widgets/state_widgets.dart';

class HospitalDashboardScreen extends ConsumerWidget {
  const HospitalDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventoryAsync = ref.watch(hospitalInventoryDetailsProvider);
    final requestsAsync = ref.watch(bloodRequestsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            ref.read(rootScaffoldKeyProvider).currentState?.openDrawer();
          },
          icon: const Icon(Icons.menu, color: AppColors.primary),
        ),
        title: const Text(
          AppConfig.appName,
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: const [NotificationIconButton(color: AppColors.secondary)],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.withOpacity(0.1), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEmergencyBanner(context, inventoryAsync),
            const SizedBox(height: 40),
            _buildOverview(context, requestsAsync),
            const SizedBox(height: 40),
            _buildActiveRequests(context, requestsAsync),
            const SizedBox(height: 40),
            _buildAvailableDonors(context, inventoryAsync),
            const SizedBox(height: 100), // Space for bottom nav
          ],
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
            border: Border.all(color: AppColors.error.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.04),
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
    AsyncValue<List<Map<String, dynamic>>> requestsAsync,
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
                      ? '${requests.where((r) => r['urgency'] == 'Urgent').length} urgent'
                      : 'none',
                  valueColor: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                icon: Icons.water_drop,
                label: 'Blood Units',
                value: '32',
                subtext: 'in stock',
                valueColor: AppColors.tertiary,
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceContainerLow),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
    AsyncValue<List<Map<String, dynamic>>> requestsAsync,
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
                      bloodGroup: requests[i]['bloodGroup'] ?? 'O+',
                      title: requests[i]['patientName'] ?? 'Patient',
                      subtitle: '${requests[i]['unitsNeeded']} Units needed',
                      isUrgent: requests[i]['urgency'] == 'Urgent',
                      matchStatus: requests[i]['status'] ?? 'Processing',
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceContainerLow),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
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
                      ? AppColors.error.withOpacity(0.1)
                      : AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: isUrgent
                        ? AppColors.error.withOpacity(0.2)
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
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.surfaceContainerLow),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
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
            ? AppColors.error.withOpacity(0.1)
            : AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
        border: isCritical
            ? Border.all(color: AppColors.error.withOpacity(0.2))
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
