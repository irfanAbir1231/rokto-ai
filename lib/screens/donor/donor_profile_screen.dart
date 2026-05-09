import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/donation_record.dart';
import '../../models/donor_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/donor_home_app_bar.dart';
import '../../widgets/user_avatar.dart';

class DonorProfileScreen extends ConsumerWidget {
  const DonorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final donorProfile = ref.watch(donorProfileProvider).value;
    final localProfile = ref.watch(workflowProvider).donorRegistration;
    final pastDonations = ref.watch(pastDonationsProvider).value ?? [];
    final isRegistered = donorProfile != null || localProfile != null;

    return Scaffold(
      appBar: const DonorHomeAppBar(),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Profile',
                style: textTheme.headlineLarge?.copyWith(
                  color: AppColors.onBackground,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              _buildProfileHeader(
                context,
                ref,
                textTheme,
                donorProfile,
                localProfile,
              ),
              const SizedBox(height: 16),
              if (!isRegistered) ...[
                _buildRegistrationPrompt(context, textTheme),
                const SizedBox(height: 16),
              ],
              _buildReliabilityCard(context, textTheme, donorProfile),
              const SizedBox(height: 16),
              _buildImpactCard(context, textTheme, donorProfile),
              const SizedBox(height: 16),
              _buildDonationStatusCard(
                context,
                ref,
                textTheme,
                donorProfile,
                localProfile,
              ),
              const SizedBox(height: 16),
              _buildLastDonationCard(
                context,
                ref,
                textTheme,
                donorProfile,
                localProfile,
              ),
              const SizedBox(height: 24),
              if (pastDonations.isNotEmpty) ...[
                _buildPastDonations(textTheme, pastDonations),
                const SizedBox(height: 24),
              ],
              _buildThalassemiaSection(context, textTheme),
              const SizedBox(height: 24),
              _buildActionButtons(context, ref, textTheme),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    WidgetRef ref,
    TextTheme textTheme,
    DonorProfile? donorProfile,
    DonorRegistration? localProfile,
  ) {
    final accountName = ref.watch(userProfileProvider).value?.accountName;
    final name =
        donorProfile?.name ?? localProfile?.name ?? accountName ?? 'Guest';
    final location =
        donorProfile?.location ?? localProfile?.location ?? 'Location not set';
    final bloodGroup = donorProfile?.bloodGroup ?? localProfile?.bloodGroup;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surfaceVariant, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: UserAvatar(
                  name: name,
                  radius: 46,
                  backgroundColor: AppColors.surfaceContainerLow,
                  foregroundColor: AppColors.primary,
                ),
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.push('/donor/register'),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Material(
                  color: AppColors.primary,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => context.push('/donor/register'),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.edit,
                        size: 16,
                        color: AppColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      location,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (bloodGroup != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          bloodGroup,
                          style: textTheme.titleMedium?.copyWith(
                            color: AppColors.onErrorContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (donorProfile != null &&
                        donorProfile.totalDonations >= 5)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.tertiaryContainer.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.workspace_premium,
                              size: 16,
                              color: AppColors.tertiary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Super Donor',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.tertiary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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

  Widget _buildRegistrationPrompt(BuildContext context, TextTheme textTheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.how_to_reg, color: Colors.white, size: 30),
          const SizedBox(height: 10),
          Text(
            'Register as a donor',
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete your donor details so patients and hospitals can find you.',
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => context.push('/donor/register'),
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Register Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReliabilityCard(
    BuildContext context,
    TextTheme textTheme,
    DonorProfile? donorProfile,
  ) {
    final score = donorProfile?.reliabilityScore ?? 0.0;
    final totalDonations = donorProfile?.totalDonations ?? 0;
    final acceptedRequests = donorProfile?.acceptedRequests ?? 0;
    final totalRequests = donorProfile?.totalRequests ?? 0;
    final avgResponse = donorProfile?.avgResponseMinutes ?? 0.0;
    final monthsActive = donorProfile?.monthsActive ?? 0.0;

    final scoreLabel = score >= 80
        ? 'Excellent'
        : score >= 60
        ? 'Good'
        : score >= 40
        ? 'Fair'
        : 'Building';
    final scoreColor = score >= 80
        ? Colors.green
        : score >= 60
        ? Colors.teal
        : score >= 40
        ? AppColors.secondary
        : AppColors.primary;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => _buildReliabilityDetailsSheet(
          textTheme: textTheme,
          score: score,
          totalDonations: totalDonations,
          acceptedRequests: acceptedRequests,
          totalRequests: totalRequests,
          avgResponse: avgResponse,
          monthsActive: monthsActive,
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Reliability Score',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      'Tap for details',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: score / 100,
                    strokeWidth: 8,
                    backgroundColor: AppColors.surfaceVariant,
                    color: scoreColor,
                  ),
                ),
                Column(
                  children: [
                    Text(
                      score.toStringAsFixed(0),
                      style: textTheme.headlineMedium?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '/ 100',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              scoreLabel,
              style: textTheme.titleSmall?.copyWith(
                color: scoreColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Based on $totalDonations completed donation${totalDonations == 1 ? '' : 's'}',
              style: textTheme.bodySmall?.copyWith(color: AppColors.secondary),
            ),
          ],
        ),
      ),
    );
  }

  // ignore: unused_element
  void _showReliabilityDetails({
    required TextTheme context,
    required double score,
    required int totalDonations,
    required int acceptedRequests,
    required int totalRequests,
    required double avgResponse,
    required double monthsActive,
  }) {
    // stored in build context via InkWell ancestor — call with a Builder
  }

  Widget _buildReliabilityDetailsSheet({
    required TextTheme textTheme,
    required double score,
    required int totalDonations,
    required int acceptedRequests,
    required int totalRequests,
    required double avgResponse,
    required double monthsActive,
  }) {
    final acceptanceRate = totalRequests > 0
        ? (acceptedRequests / totalRequests * 100)
        : 0.0;
    final responseLabel = avgResponse == 0
        ? 'No data yet'
        : avgResponse < 5
        ? 'Very Fast (< 5 min)'
        : avgResponse < 30
        ? 'Fast (< 30 min)'
        : avgResponse < 120
        ? 'Moderate'
        : 'Slow (> 2 hrs)';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_user, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Reliability Score Breakdown',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Your score is calculated from 4 factors:',
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          _scoreFactorRow(
            textTheme,
            label: 'Donation Frequency',
            value: '${totalDonations} done',
            detail: 'Weighted 35% — how often you donate per month',
            icon: Icons.calendar_month,
            color: AppColors.primary,
          ),
          const SizedBox(height: 16),
          _scoreFactorRow(
            textTheme,
            label: 'Acceptance Rate',
            value: '${acceptanceRate.toStringAsFixed(0)}%',
            detail: 'Weighted 30% — accepted / total requests received',
            icon: Icons.thumb_up_alt,
            color: Colors.teal,
          ),
          const SizedBox(height: 16),
          _scoreFactorRow(
            textTheme,
            label: 'Response Speed',
            value: responseLabel,
            detail: 'Weighted 20% — avg time to respond to requests',
            icon: Icons.speed,
            color: Colors.orange,
          ),
          const SizedBox(height: 16),
          _scoreFactorRow(
            textTheme,
            label: 'Consistency',
            value: '${monthsActive.toStringAsFixed(1)} months',
            detail: 'Weighted 15% — how long you have been active',
            icon: Icons.loyalty,
            color: Colors.purple,
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.1),
                  AppColors.tertiary.withOpacity(0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your Total Score',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${score.toStringAsFixed(0)} / 100',
                  style: textTheme.headlineSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreFactorRow(
    TextTheme textTheme, {
    required String label,
    required String value,
    required String detail,
    required IconData icon,
    required Color color,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    value,
                    style: textTheme.labelLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                detail,
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImpactCard(
    BuildContext context,
    TextTheme textTheme,
    DonorProfile? donorProfile,
  ) {
    final impactScore = donorProfile?.impactScore ?? 0;
    final totalDonations = donorProfile?.totalDonations ?? 0;
    final frequency = donorProfile?.donationFrequency ?? 0;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _showImpactDetails(
        context,
        textTheme,
        totalDonations,
        impactScore,
        frequency,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.tertiary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.favorite, color: Colors.white, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Impact Score',
                    style: textTheme.labelLarge?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '$impactScore pts',
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$totalDonations donation${totalDonations == 1 ? '' : 's'} · ${totalDonations * 3} lives impacted',
                    style: textTheme.bodySmall?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  void _showImpactDetails(
    BuildContext context,
    TextTheme textTheme,
    int totalDonations,
    int impactScore,
    double frequency,
  ) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Impact',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Score = (Donations × 100) + frequency bonus + reliability bonus',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _impactRow(
              textTheme,
              Icons.water_drop,
              'Total Donations',
              '$totalDonations',
              'Each donation can save up to 3 lives',
            ),
            const SizedBox(height: 12),
            _impactRow(
              textTheme,
              Icons.people,
              'Lives Potentially Impacted',
              '${totalDonations * 3}',
              '3 patients per donation (WHO estimate)',
            ),
            const SizedBox(height: 12),
            _impactRow(
              textTheme,
              Icons.trending_up,
              'Donation Frequency',
              '${frequency.toStringAsFixed(2)}/mo',
              'Regular donors earn frequency bonus pts',
            ),
            const SizedBox(height: 12),
            _impactRow(
              textTheme,
              Icons.star,
              'Total Impact Score',
              '$impactScore pts',
              'Donations × 100 + bonuses',
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _impactRow(
    TextTheme textTheme,
    IconData icon,
    String label,
    String value, [
    String? hint,
  ]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
            ),
            Text(
              value,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        if (hint != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: 32),
            child: Text(
              hint,
              style: textTheme.bodySmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDonationStatusCard(
    BuildContext context,
    WidgetRef ref,
    TextTheme textTheme,
    DonorProfile? donorProfile,
    DonorRegistration? localProfile,
  ) {
    final isAvailable =
        donorProfile?.isAvailable ?? localProfile?.available ?? true;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Donation Status',
                      style: textTheme.titleLarge?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Let others know if you are ready to donate.',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.favorite, color: AppColors.primary, size: 32),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.surfaceContainer),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: isAvailable ? Colors.green : Colors.grey,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isAvailable
                        ? 'Available to Donate'
                        : 'Currently Unavailable',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: isAvailable,
                  activeColor: AppColors.primary,
                  onChanged: (value) {
                    if (donorProfile != null) {
                      ref
                          .read(donorServiceProvider)
                          .updateAvailability(
                            donorProfile.uid,
                            value ? 'available' : 'unavailable',
                          );
                    } else if (localProfile != null) {
                      ref
                          .read(workflowProvider.notifier)
                          .registerDonor(
                            localProfile.copyWith(available: value),
                          );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastDonationCard(
    BuildContext context,
    WidgetRef ref,
    TextTheme textTheme,
    DonorProfile? donorProfile,
    DonorRegistration? localProfile,
  ) {
    final lastDonationDate = donorProfile?.lastDonationDate;
    // Compute nextEligible from Firestore or fallback locally
    final nextEligibleDate =
        donorProfile?.nextEligibleDate ??
        (lastDonationDate != null
            ? lastDonationDate.add(const Duration(days: 90))
            : null);
    final localDateStr = localProfile?.lastDonationDate ?? '';

    final displayDate = lastDonationDate != null
        ? _fmtDate(lastDonationDate)
        : localDateStr.isNotEmpty
        ? localDateStr
        : 'Not recorded';

    final isEligible =
        nextEligibleDate == null || DateTime.now().isAfter(nextEligibleDate);
    final eligibilityText = nextEligibleDate != null
        ? isEligible
              ? 'Eligible to donate now ✓'
              : 'Next eligible: ${_fmtDateLong(nextEligibleDate)}'
        : 'No donation recorded yet';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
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
          Text(
            'Last Donation Date',
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Next eligible date is 90 days after last donation.',
            style: textTheme.bodySmall?.copyWith(color: AppColors.secondary),
          ),
          const SizedBox(height: 20),
          // Tappable date field — opens date picker
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: lastDonationDate ?? now,
                firstDate: DateTime(2000),
                lastDate: now,
                helpText: 'Select last donation date',
                builder: (ctx, child) => Theme(
                  data: Theme.of(ctx).copyWith(
                    colorScheme: Theme.of(
                      ctx,
                    ).colorScheme.copyWith(primary: AppColors.primary),
                  ),
                  child: child!,
                ),
              );
              if (picked != null) {
                final uid = ref.read(authStateProvider).value?.uid;
                if (uid != null) {
                  await ref
                      .read(donorServiceProvider)
                      .saveDonorProfile(
                        name: donorProfile?.name ?? localProfile?.name ?? '',
                        phone: donorProfile?.phone ?? localProfile?.phone ?? '',
                        bloodGroup:
                            donorProfile?.bloodGroup ??
                            localProfile?.bloodGroup ??
                            '',
                        location:
                            donorProfile?.location ??
                            localProfile?.location ??
                            '',
                        age: donorProfile?.age ?? localProfile?.age ?? 0,
                        available:
                            donorProfile?.isAvailable ??
                            localProfile?.available ??
                            true,
                        lastDonationDateStr: picked.toIso8601String(),
                        medicalNotes:
                            donorProfile?.medicalNotes ??
                            localProfile?.medicalNotes,
                      );
                } else if (localProfile != null) {
                  ref
                      .read(workflowProvider.notifier)
                      .registerDonor(
                        DonorRegistration(
                          name: localProfile.name,
                          phone: localProfile.phone,
                          bloodGroup: localProfile.bloodGroup,
                          location: localProfile.location,
                          age: localProfile.age,
                          lastDonationDate: _fmtDate(picked),
                          medicalNotes: localProfile.medicalNotes,
                          available: localProfile.available,
                        ),
                      );
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.outline),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Last Donation',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          displayDate,
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.edit_calendar, color: AppColors.primary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                isEligible ? Icons.check_circle_outline : Icons.schedule,
                size: 14,
                color: isEligible ? Colors.green : AppColors.secondary,
              ),
              const SizedBox(width: 4),
              Text(
                eligibilityText,
                style: textTheme.labelSmall?.copyWith(
                  color: isEligible ? Colors.green : AppColors.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPastDonations(
    TextTheme textTheme,
    List<DonationRecord> donations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Past Donations',
          style: textTheme.titleLarge?.copyWith(
            color: AppColors.onBackground,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceVariant),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: donations.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, indent: 16, endIndent: 16),
            itemBuilder: (_, i) => _buildDonationTile(textTheme, donations[i]),
          ),
        ),
      ],
    );
  }

  Widget _buildDonationTile(TextTheme textTheme, DonationRecord record) {
    final statusColor = record.status == 'completed'
        ? Colors.green
        : record.status == 'cancelled'
        ? AppColors.error
        : AppColors.secondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.errorContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.water_drop,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.patientName,
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      size: 12,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      record.location,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _fmtShort(record.date),
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  record.status,
                  style: textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThalassemiaSection(BuildContext context, TextTheme textTheme) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/donor/thalassemia-groups'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF6B21A8).withOpacity(0.1),
              const Color(0xFFDB2777).withOpacity(0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF6B21A8).withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6B21A8).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.repeat,
                color: Color(0xFF6B21A8),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recurring Donations',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6B21A8),
                    ),
                  ),
                  Text(
                    'Support thalassemia patients with scheduled donations',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF6B21A8)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    TextTheme textTheme,
  ) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.push('/donor/register'),
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profile'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.help_outline),
            label: const Text('Support'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              foregroundColor: AppColors.onSurface,
              side: const BorderSide(color: AppColors.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => ref.read(authServiceProvider).signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static String _fmtDateLong(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day.toString().padLeft(2, '0')}, ${d.year}';
  }

  static String _fmtShort(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[d.month - 1]} ${d.day.toString().padLeft(2, '0')}';
  }
}
