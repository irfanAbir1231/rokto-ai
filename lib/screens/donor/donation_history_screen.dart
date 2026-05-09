import 'package:flutter/material.dart' hide ErrorWidget;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/async_providers.dart' hide donorProfileProvider;
import '../../providers/auth_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/donor_home_app_bar.dart';
import '../../widgets/state_widgets.dart';

class DonationHistoryScreen extends ConsumerWidget {
  const DonationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final workflow = ref.watch(workflowProvider);
    final donationStatsAsync = ref.watch(donationStatsProvider);

    return Scaffold(
      appBar: const DonorHomeAppBar(),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Donation History',
                style: textTheme.headlineLarge?.copyWith(
                  color: AppColors.onBackground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Track your life-saving journey.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              // Stats Bento Grid
              _StatsGrid(donationStatsAsync: donationStatsAsync),
              const SizedBox(height: 40),

              // Past Donations List
              Text(
                'Past Donations',
                style: textTheme.headlineMedium?.copyWith(
                  color: AppColors.onBackground,
                ),
              ),
              const SizedBox(height: 16),
              _DonationList(workflow: workflow),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsGrid extends ConsumerWidget {
  final AsyncValue<Map<String, dynamic>> donationStatsAsync;

  const _StatsGrid({required this.donationStatsAsync});

  static String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final donorProfile = ref.watch(donorProfileProvider).value;

    return donationStatsAsync.when(
      loading: () => const LoadingWidget(message: 'Loading stats...'),
      error: (error, st) =>
          ErrorWidget(message: 'Failed to load donation stats'),
      data: (stats) {
        final totalDonations = stats['totalDonations'] ?? 0;
        final livesImpact = (totalDonations as int) * 3;

        final isEligible = donorProfile?.isEligible ?? true;
        final nextEligibleDate = donorProfile?.nextEligibleDate;
        final lastDonationDate = donorProfile?.lastDonationDate;

        final eligibilityTitle = totalDonations == 0
            ? 'No donations yet'
            : isEligible
            ? 'Ready Now'
            : nextEligibleDate != null
            ? _fmtDate(nextEligibleDate)
            : 'Calculating...';

        final eligibilityLabel = totalDonations == 0
            ? 'Make your first donation'
            : isEligible
            ? 'Eligible today'
            : 'Not yet eligible';

        final progress = totalDonations == 0
            ? 0.0
            : isEligible
            ? 1.0
            : lastDonationDate != null
            ? (DateTime.now().difference(lastDonationDate).inDays / 90.0).clamp(
                0.0,
                1.0,
              )
            : 0.0;

        return LayoutBuilder(
          builder: (context, constraints) {
            final useVerticalStats = constraints.maxWidth < 360;

            final totalDonationsCard = _StatCard(
              title: 'TOTAL DONATIONS',
              value: '$totalDonations',
              subtitle: "You've potentially saved up to $livesImpact lives.",
              icon: Icons.water_drop,
              iconColor: AppColors.onPrimary,
              iconBgColor: AppColors.primaryContainer,
              accentColor: AppColors.primary,
            );

            final impactScoreCard = _StatCard(
              title: 'IMPACT SCORE',
              value: (totalDonations * 170).toStringAsFixed(0),
              subtitle: 'Verified donor with high impact.',
              icon: Icons.monitor_heart,
              iconColor: AppColors.onTertiaryContainer,
              iconBgColor: AppColors.tertiaryContainer,
              accentColor: AppColors.tertiary,
            );

            return Column(
              children: [
                if (useVerticalStats) ...[
                  totalDonationsCard,
                  const SizedBox(height: 16),
                  impactScoreCard,
                ] else
                  Row(
                    children: [
                      Expanded(child: totalDonationsCard),
                      const SizedBox(width: 16),
                      Expanded(child: impactScoreCard),
                    ],
                  ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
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
                    children: [
                      Text(
                        'Next Eligible Date',
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        eligibilityTitle,
                        style: textTheme.headlineMedium?.copyWith(
                          color: AppColors.onBackground,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: AppColors.surfaceVariant.withOpacity(
                            0.5,
                          ),
                          color: AppColors.primary,
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        eligibilityLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final Color accentColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned.fill(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: iconBgColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(icon, color: iconColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.onSurfaceVariant,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            value,
                            style: textTheme.headlineLarge?.copyWith(
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DonationList extends ConsumerWidget {
  const _DonationList({required this.workflow});

  final WorkflowState workflow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final donationHistoryAsync = ref.watch(donationHistoryProvider);

    return donationHistoryAsync.when(
      loading: () => const LoadingWidget(message: 'Loading donations...'),
      error: (error, st) => ErrorWidget(
        message: 'Failed to load donation history',
        onRetry: () => ref.refresh(donationHistoryProvider),
      ),
      data: (donations) {
        if (donations.isEmpty) {
          return const EmptyStateWidget(
            title: 'No Donations Yet',
            message: 'Your donations will appear here',
            icon: Icons.water_drop_outlined,
          );
        }

        return Column(
          children: [
            for (var i = 0; i < donations.length; i++) ...[
              _DonationRecordCard(
                hospital: donations[i]['hospital'] ?? 'Hospital',
                date: donations[i]['date'] ?? 'N/A',
                location: donations[i]['location'] ?? 'N/A',
                patient: donations[i]['patient'] ?? 'Patient',
                isGeneral: donations[i]['isGeneral'] as bool? ?? false,
              ),
              if (i < donations.length - 1) const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class _DonationRecordCard extends StatelessWidget {
  final String hospital;
  final String date;
  final String location;
  final String patient;
  final bool isGeneral;

  const _DonationRecordCard({
    required this.hospital,
    required this.date,
    required this.location,
    required this.patient,
    required this.isGeneral,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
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
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.event_available,
                  color: AppColors.onSurfaceVariant,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital,
                      style: textTheme.headlineSmall?.copyWith(
                        color: AppColors.onBackground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          size: 16,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          date,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: AppColors.outlineVariant,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          location,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isGeneral ? Icons.group : Icons.person,
                            size: 14,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            isGeneral ? patient : 'Patient: $patient',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.surfaceVariant),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  'Completed',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/donor/history-detail'),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  children: [
                    Text(
                      'View details',
                      style: textTheme.labelLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
