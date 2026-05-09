import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_config.dart';
import '../../theme/app_colors.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/navigation_provider.dart';
import '../../widgets/ad_card.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../widgets/notification_icon_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/voice_fab.dart';

class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isThalassemiaPatient =
        ref.watch(patientProfileProvider).value?['isThalassemiaPatient']
            as bool? ??
        false;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context, ref),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 20.0,
          vertical: 24.0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Area
            _buildWelcomeArea(context, ref),
            const SizedBox(height: 24),

            // Hero Card: Need Blood?
            _buildHeroCard(context),
            const SizedBox(height: 24),

            // Ad Card
            const AdCard(),
            const SizedBox(height: 24),

            if (isThalassemiaPatient) ...[
              _buildThalassemiaCareCard(context),
              const SizedBox(height: 24),
            ],

            // Active Requests Section
            _buildActiveRequestsHeader(context),
            const SizedBox(height: 16),
            _buildActiveRequestsList(context, ref),
            const SizedBox(height: 40),
          ],
        ),
      ),
      floatingActionButton: VoiceFab(
        barrierColor: AppColors.onSurface.withValues(alpha: 0.6),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: AppColors.surface.withValues(alpha: 0.9),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: AppColors.onSurfaceVariant),
        onPressed: () {
          ref.read(rootScaffoldKeyProvider).currentState?.openDrawer();
        },
      ),
      centerTitle: false,
      title: Row(
        children: [
          const Icon(Icons.bloodtype, color: AppColors.primary, size: 24),
          const SizedBox(width: 8),
          Text(
            AppConfig.appName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
          ),
        ],
      ),
      actions: [
        const NotificationIconButton(color: AppColors.onSurfaceVariant),
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: Container(
            padding: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: UserAvatar(name: _patientName(ref), radius: 15),
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeArea(BuildContext context, WidgetRef ref) {
    final profileName = _patientName(ref);
    final patientName = profileName.trim().isEmpty
        ? 'Patient'
        : profileName.trim().split(' ').first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello, $patientName.',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: AppColors.onSurface,
              ),
        ),
        Text(
          'Here is your care dashboard.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  String _patientName(WidgetRef ref) {
    final request = ref.watch(workflowProvider).activeRequest;
    return ref.watch(patientProfileProvider).value?['fullName'] as String? ??
        ref.watch(userProfileProvider).value?.displayName ??
        (request.patientName.trim().isEmpty ? 'Patient' : request.patientName);
  }

  Widget _buildHeroCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient:
            Theme.of(context).extension<AppGradientColors>()?.accentGradient ??
                const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryContainer],
                ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Decorative Orb
          Positioned(
            right: -60,
            top: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.16),
                    Colors.white.withValues(alpha: 0.0),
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
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.emergency,
                        color: AppColors.onPrimary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'URGENT CARE',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.onPrimary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Need Blood?',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.onPrimary,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create a new request to notify compatible donors in your area immediately.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.onPrimary.withValues(alpha: 0.82),
                      ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => context.go('/requests'),
                    icon: const Icon(Icons.add_circle),
                    label: const Text('Create Request'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.onPrimary,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontSize: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThalassemiaCareCard(BuildContext context) {
    return AppCard(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.tertiaryFixed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.repeat, color: AppColors.tertiary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thalassemia recurring blood',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                    ),
                    Text(
                      'Create a five-donor pool for repeated transfusion support.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 13,
                            color: AppColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/patient/thalassemia-groups'),
              icon: const Icon(Icons.group_add),
              label: const Text('Manage Recurring Pool'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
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

  Widget _buildActiveRequestsHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Active Requests',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.onSurface,
              ),
        ),
        TextButton.icon(
          onPressed: () => context.push('/patient/active-request'),
          label: const Icon(Icons.arrow_forward, size: 16),
          icon: Text(
            'View All',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 14,
                  color: AppColors.primary,
                ),
          ),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveRequestsList(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final activeRequests = workflow.requests
        .where((request) => request.progress != RequestProgress.closed)
        .take(2)
        .toList();

    if (activeRequests.isEmpty) {
      return AppCard(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Text(
          'No active blood requests.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
      );
    }

    return Column(
      children: [
        for (var index = 0; index < activeRequests.length; index++) ...[
          _buildRequestCard(
            context,
            bloodType: activeRequests[index].bloodGroup,
            requestId: activeRequests[index].id.replaceFirst('REQ-', ''),
            units:
                '${activeRequests[index].unitsNeeded} Unit${activeRequests[index].unitsNeeded == 1 ? '' : 's'} Needed',
            status: WorkflowState.statusLabel(activeRequests[index].progress),
            statusColor:
                activeRequests[index].progress.index >=
                    RequestProgress.accepted.index
                ? AppColors.tertiary
                : AppColors.secondary,
            progress:
                (activeRequests[index].unitsSecured /
                        activeRequests[index].unitsNeeded)
                    .clamp(0.0, 1.0)
                    .toDouble(),
            progressLabel:
                '${activeRequests[index].unitsSecured}/${activeRequests[index].unitsNeeded} Units Secured',
            donorName: workflow.donorRegistration?.name ?? 'Awaiting Donor',
            eta: workflow.donorAccepted
                ? 'Donor response recorded'
                : 'Notifying compatible donors',
            isSearching:
                activeRequests[index].progress.index <
                RequestProgress.accepted.index,
          ),
          if (index != activeRequests.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildRequestCard(
    BuildContext context, {
    required String bloodType,
    required String requestId,
    required String units,
    required String status,
    required Color statusColor,
    required double progress,
    required String progressLabel,
    required String donorName,
    required String eta,
    bool isSearching = false,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.outlineVariant
                              .withValues(alpha: 0.3),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          bloodType,
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(
                                fontSize: 20,
                                color: AppColors.primary,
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
                            'Req #$requestId',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  fontSize: 14,
                                  color: AppColors.onSurface,
                                ),
                          ),
                          Text(
                            units,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSearching
                      ? AppColors.surfaceContainerHigh
                      : AppColors.tertiaryFixed,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      status,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: 12,
                            color: isSearching
                                ? AppColors.onSurface
                                : AppColors.onTertiaryFixed,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isSearching ? 'Broadcasting...' : 'Donor Match',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
              ),
              Text(
                isSearching ? '0/1 Units' : progressLabel,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.surfaceVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
            child: Row(
              children: [
                if (isSearching)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.outlineVariant,
                        style: BorderStyle.none,
                      ),
                    ),
                    child: const Icon(
                      Icons.person_search,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                  )
                else
                  UserAvatar(name: donorName, radius: 16),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSearching ? 'Awaiting Donor' : 'Donor Assigned',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontSize: 12,
                            color: AppColors.onSurface,
                          ),
                    ),
                    Text(
                      eta,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            fontSize: 10,
                            color: AppColors.onSurfaceVariant,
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
}
