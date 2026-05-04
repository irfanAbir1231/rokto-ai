import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/navigation_provider.dart';
import '../../providers/workflow_provider.dart';

class HospitalInventoryScreen extends ConsumerWidget {
  const HospitalInventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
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
          'Blood Inventory',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/hospital/inventory-movement'),
            icon: const Icon(Icons.refresh, color: AppColors.primary),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            color: Colors.grey.withOpacity(0.1),
            height: 1,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLiveInventory(workflow),
            const SizedBox(height: 32),
            _buildInventoryHistory(workflow),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveInventory(WorkflowState workflow) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Live Status',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            Text(
              'Current blood bank stock levels',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (workflow.inventory.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceVariant),
            ),
            child: const Text(
              'No inventory has been recorded yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.onSurfaceVariant),
            ),
          )
        else
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 0.75,
            children: [
              for (final item in workflow.inventory.entries)
                _buildInventoryCard(
                  item.key,
                  item.value,
                  (item.value / 30).clamp(0.0, 1.0),
                  item.value <= 3 ? 'Critical Shortage' : 'Adequate',
                  item.value <= 3 ? AppColors.error : Colors.green,
                  item.value <= 3 ? Icons.warning : Icons.trending_up,
                  isCritical: item.value <= 3,
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildInventoryCard(String bloodGroup, int units, double progress, String status, Color statusColor, IconData icon, {bool isCritical = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCritical ? AppColors.error : AppColors.surfaceVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                bloodGroup,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: isCritical ? AppColors.error : AppColors.primary,
                ),
              ),
              Icon(icon, size: 20, color: statusColor),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'UNITS AVAILABLE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          Text(
            '$units',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: isCritical ? AppColors.error : AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: isCritical ? AppColors.errorContainer : AppColors.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryHistory(WorkflowState workflow) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Movements',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 16),
        if (workflow.inventoryMovements.isEmpty)
          _buildHistoryItem('No movement', 'Pending', '0 Units', 'Now', AppColors.secondary)
        else
          for (final movement in workflow.inventoryMovements.take(5))
            _buildHistoryItem(
              movement.bloodGroup,
              movement.type,
              '${movement.units > 0 ? '+' : ''}${movement.units} Unit',
              movement.linkedRequestId,
              movement.units < 0 ? AppColors.error : Colors.green,
            ),
      ],
    );
  }

  Widget _buildHistoryItem(String group, String type, String units, String time, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(type == 'Incoming' ? Icons.add : Icons.remove, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                Text(
                  '$type • $units',
                  style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
