import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_config.dart';
import '../../models/hospital_profile.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page_app_bar.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/workflow_provider.dart';

class HospitalProfileScreen extends ConsumerWidget {
  const HospitalProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(hospitalProfileFirestoreProvider);
    final workflow = ref.watch(workflowProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageAppBar.drawer(
        title: AppConfig.appName,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined, color: AppColors.primary),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: profileAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Failed to load hospital profile: $e'),
          data: (raw) {
            if (raw == null) {
              return _buildMissingProfile(context);
            }
            final profile =
                HospitalProfile.fromMap(raw['id'] as String? ?? '', raw);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHospitalHeader(context, profile),
                const SizedBox(height: 32),
                _buildFacilityInfo(profile),
                const SizedBox(height: 32),
                _buildStaffAccess(context, workflow.staff),
                const SizedBox(height: 100), // Space for bottom nav
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMissingProfile(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_hospital, size: 48, color: AppColors.primary),
          const SizedBox(height: 16),
          const Text(
            'No hospital profile found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.push('/hospital/register'),
            icon: const Icon(Icons.app_registration),
            label: const Text('Register Hospital'),
          ),
        ],
      ),
    );
  }

  Widget _buildHospitalHeader(BuildContext context, HospitalProfile profile) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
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
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.local_hospital,
                    color: AppColors.primary,
                    size: 48,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.tertiaryContainer.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    _verificationLabel(profile.verificationStatus),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.tertiary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.verified, color: AppColors.primary, size: 16),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            profile.hospitalName,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on, size: 18, color: AppColors.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  profile.address,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.push('/hospital/register'),
              icon: const Icon(Icons.edit, size: 20),
              label: const Text('Edit Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFacilityInfo(HospitalProfile profile) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceVariant),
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
          const Text(
            'Facility Information',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 24),
          _buildInfoRow(Icons.call, 'Emergency Contact', profile.phone),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.mail, 'Official Email', profile.email),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.location_city,
            'City / Division',
            [profile.city, profile.division]
                .where((part) => part.trim().isNotEmpty)
                .join(', '),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.schedule, 'Donation Hours', 'Sun-Thu: 8:00 AM - 8:00 PM', subtext: 'Fri-Sat: 9:00 AM - 4:00 PM'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, {String? subtext}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.onSurface,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              if (subtext != null)
                Text(
                  subtext,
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
    );
  }

  Widget _buildStaffAccess(BuildContext context, List<StaffMember> staff) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceVariant),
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
              const Text(
                'Staff Access',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
              IconButton(
                onPressed: () => context.push('/hospital/staff'),
                icon: const Icon(Icons.add, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (staff.isEmpty)
            const Text(
              'No staff members added yet.',
              style: TextStyle(color: AppColors.onSurfaceVariant),
            )
          else
            ...staff.take(2).map(
                  (member) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildStaffItem(
                      _initials(member.name),
                      member.name,
                      member.role,
                      isHeader: staff.first == member,
                    ),
                  ),
                ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => context.push('/hospital/staff'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.primary.withOpacity(0.2)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(
                'View All Staff (${staff.length})',
                style: const TextStyle(color: AppColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffItem(String initials, String name, String role, {bool isHeader = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isHeader ? AppColors.surfaceContainerLow : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isHeader ? null : Border.all(color: Colors.transparent),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isHeader ? AppColors.tertiaryContainer : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isHeader ? AppColors.onTertiaryContainer : AppColors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  role,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.more_vert, size: 20, color: AppColors.onSurfaceVariant),
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  String _verificationLabel(HospitalVerificationStatus status) {
    switch (status) {
      case HospitalVerificationStatus.verified:
        return 'Verified Facility';
      case HospitalVerificationStatus.rejected:
        return 'Verification Rejected';
      case HospitalVerificationStatus.pending:
        return 'Pending Verification';
    }
  }
}
