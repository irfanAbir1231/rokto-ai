import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../services/donor/donor_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/donor_home_app_bar.dart';
import '../../widgets/user_avatar.dart';

class AiMatchingScreen extends ConsumerWidget {
  const AiMatchingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = ref.watch(workflowProvider).activeRequest;
    final matches = ref.watch(
      topDonorMatchesProvider((
        bloodGroup: request.bloodGroup,
        requestLocation: request.ward,
        requestLatitude: null,
        requestLongitude: null,
        limit: 5,
      )),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const DonorHomeAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Header Section
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.psychology,
                    size: 32,
                    color: AppColors.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Top Donors Likely to Respond',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Ranked from live donor profiles by blood compatibility, location, reliability, response speed, and donation history.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: 16,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 40),

              // Match Cards
              matches.when(
                data: (donorMatches) {
                  if (donorMatches.isEmpty) {
                    return _buildEmptyMatchesCard(request.bloodGroup);
                  }

                  return Column(
                    children: [
                      for (var index = 0; index < donorMatches.length; index++)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: index == donorMatches.length - 1 ? 0 : 16,
                          ),
                          child: _buildMatchCard(
                            donorMatch: donorMatches[index],
                            isBestMatch: index == 0,
                          ),
                        ),
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: CircularProgressIndicator(),
                ),
                error: (error, stackTrace) => _buildErrorMatchesCard(error),
              ),
              
              // CTA Button
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ref.read(workflowProvider.notifier).notifyDonors();
                    context.push('/request-status');
                  },
                  icon: const Icon(Icons.notifications_active, size: 24),
                  label: const Text('Notify Compatible Donors'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 8,
                    shadowColor: AppColors.primary.withOpacity(0.4),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatchCard({
    required DonorMatch donorMatch,
    required bool isBestMatch,
  }) {
    final donor = donorMatch.donor;
    final responseTime = _responseTimeLabel(donor.avgResponseMinutes);
    final progressValue = donorMatch.score.clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.surfaceContainerHigh),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          if (isBestMatch)
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Best Match',
                        style: GoogleFonts.lexend(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryContainer,
                    width: 3,
                  ),
                ),
                child: UserAvatar(name: donor.name, radius: 37),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      donor.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _locationLabel(donorMatch),
                            style: GoogleFonts.lexend(
                              fontSize: 14,
                              color: AppColors.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.water_drop,
                            color: AppColors.onErrorContainer,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            donor.bloodGroup,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onErrorContainer,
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
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Match Score',
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            color: AppColors.onSurface,
                          ),
                        ),
                        Text(
                          '${donorMatch.scorePercent}%',
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progressValue,
                        backgroundColor: AppColors.surfaceContainerHigh,
                        color: AppColors.primary,
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Container(
                width: 1,
                height: 40,
                color: AppColors.surfaceVariant,
              ),
              const SizedBox(width: 24),
              Column(
                children: [
                  Text(
                    responseTime,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  Text(
                    'Avg. Response',
                    style: GoogleFonts.lexend(
                      fontSize: 10,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: donorMatch.reasons
                .map((reason) => _buildReasonChip(reason))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonChip(String reason) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        reason,
        style: GoogleFonts.lexend(
          fontSize: 12,
          color: AppColors.onSurfaceVariant,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildEmptyMatchesCard(String bloodGroup) {
    return _buildMessageCard(
      icon: Icons.search_off,
      title: 'No live donor matches yet',
      body:
          'No available and eligible donors were found for $bloodGroup in the database.',
    );
  }

  Widget _buildErrorMatchesCard(Object error) {
    final permissionDenied =
        error is FirebaseException && error.code == 'permission-denied';
    return _buildMessageCard(
      icon: permissionDenied ? Icons.lock_outline : Icons.cloud_off,
      title: permissionDenied
          ? 'Donor database access is blocked'
          : 'Could not load donor matches',
      body: permissionDenied
          ? 'Deploy the Firestore rules so patients can read available donor profiles.'
          : 'Check the database connection and try again.',
    );
  }

  Widget _buildMessageCard({
    required IconData icon,
    required String title,
    required String body,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceContainerHigh),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.onSurfaceVariant, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: GoogleFonts.lexend(
                    fontSize: 13,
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

  String _locationLabel(DonorMatch match) {
    final distance = match.distanceKm;
    if (distance == null) return match.donor.location;
    return '${match.donor.location} (${distance.toStringAsFixed(1)} km away)';
  }

  String _responseTimeLabel(double minutes) {
    if (minutes <= 0) return 'No history';
    if (minutes < 1) return '<1 min';
    return '${minutes.round()} mins';
  }
}
