import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/donor_home_app_bar.dart';
import '../../widgets/user_avatar.dart';

class AiMatchingScreen extends ConsumerWidget {
  const AiMatchingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final request = ref.watch(workflowProvider).activeRequest;
    final registeredDonor = ref.watch(workflowProvider).donorRegistration;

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
                'Our AI has identified the most compatible donors based on location, blood type, and historical response rates.',
                textAlign: TextAlign.center,
                style: GoogleFonts.lexend(
                  fontSize: 16,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 40),

              // Match Cards
              if (registeredDonor != null) ...[
                _buildBestMatchCard(
                  name: registeredDonor.name,
                  location: '${registeredDonor.location} (registered donor)',
                  bloodType: registeredDonor.bloodGroup,
                  matchProbability: registeredDonor.bloodGroup == request.bloodGroup ? 0.96 : 0.74,
                  responseTime: registeredDonor.available ? 'Ready now' : 'Unavailable',
                ),
                const SizedBox(height: 16),
              ],
              _buildBestMatchCard(
                name: 'Rahim Uddin',
                location: 'Dhanmondi, Dhaka (2.5 km away)',
                bloodType: request.bloodGroup,
                matchProbability: 0.92,
                responseTime: '12 mins',
              ),
              const SizedBox(height: 16),
              _buildStandardMatchCard(
                name: 'Sarah Akter',
                info: '${request.bloodGroup} - 4 km',
                matchPercentage: '88%',
                matchProbability: 0.88,
                statusInfo: 'Donated 4 months ago',
                statusIcon: Icons.history,
              ),
              const SizedBox(height: 16),
              _buildStandardMatchCard(
                name: 'Kamal Hossain',
                info: '${request.bloodGroup} - 5.2 km',
                matchPercentage: '85%',
                matchProbability: 0.85,
                statusInfo: 'High response rate',
                statusIcon: Icons.flash_on,
              ),
              const SizedBox(height: 16),
              _buildStandardMatchCard(
                name: 'Nusrat Jahan',
                info: '${request.bloodGroup} - 6.8 km',
                matchPercentage: '78%',
                matchProbability: 0.78,
                statusInfo: 'Verified Donor',
                statusIcon: Icons.verified,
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
                  label: const Text('Notify Top Matches'),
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

  Widget _buildBestMatchCard({
    required String name,
    required String location,
    required String bloodType,
    required double matchProbability,
    required String responseTime,
  }) {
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
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  topRight: Radius.circular(4),
                ),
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
          Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.primaryContainer, width: 3),
                    ),
                    child: UserAvatar(name: name, radius: 37),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 16, color: AppColors.onSurfaceVariant),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                location,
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
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.water_drop, color: AppColors.onErrorContainer, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                bloodType,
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
                              'Match Probability',
                              style: GoogleFonts.lexend(
                                fontSize: 14,
                                color: AppColors.onSurface,
                              ),
                            ),
                            Text(
                              '${(matchProbability * 100).toInt()}%',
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
                            value: matchProbability,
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
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStandardMatchCard({
    required String name,
    required String info,
    required String matchPercentage,
    required double matchProbability,
    required String statusInfo,
    required IconData statusIcon,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceContainerHigh),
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
            children: [
              UserAvatar(name: name, radius: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainer,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        info,
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    matchPercentage,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Text(
                    'Match',
                    style: GoogleFonts.lexend(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(statusIcon, size: 14, color: AppColors.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  statusInfo,
                  style: GoogleFonts.lexend(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: matchProbability,
              backgroundColor: AppColors.surfaceContainerHigh,
              color: AppColors.primary.withOpacity(0.8),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}
