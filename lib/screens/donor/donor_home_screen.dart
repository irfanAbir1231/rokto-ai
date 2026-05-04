import 'package:flutter/material.dart' hide ErrorWidget;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/async_providers.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/donor_home_app_bar.dart';
import '../../widgets/availability_card.dart';
import '../../widgets/ai_insight_card.dart';
import '../../widgets/next_donation_card.dart';
import '../../widgets/urgent_request_item.dart';
import '../../widgets/state_widgets.dart';

class DonorHomeScreen extends ConsumerWidget {
  const DonorHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workflow = ref.watch(workflowProvider);
    final bloodRequestsAsync = ref.watch(bloodRequestsProvider);
    final donorProfileAsync = ref.watch(storedDonorProfileProvider);

    return Scaffold(
      appBar: const DonorHomeAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header with dynamic donor name
            _buildWelcomeHeader(context, donorProfileAsync),
            const SizedBox(height: 24),

            // Registration prompt if needed
            if (!workflow.isDonorRegistered) ...[
              _RegisterDonorCard(onTap: () => context.push('/donor/register')),
              const SizedBox(height: 24),
            ],

            // Availability Toggle
            const AvailabilityCard(),
            const SizedBox(height: 24),

            // AI Insight & Next Donation (Stacked on mobile)
            const AIInsightCard(),
            const SizedBox(height: 16),
            const NextDonationCard(),
            const SizedBox(height: 40),

            // Urgent Requests Section
            _buildRequestsSection(context, bloodRequestsAsync, workflow, ref),
            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(
    BuildContext context,
    AsyncValue<Map<String, dynamic>?> donorProfileAsync,
  ) {
    return donorProfileAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back,',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          const SizedBox(height: 32, width: 150, child: Placeholder()),
        ],
      ),
      error: (error, st) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back,',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
          ),
          Text(
            'Donor',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      data: (profile) {
        final name = profile?['name'] as String? ?? 'Donor';
        final shortName = name.split(' ').first;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back,',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            Text(
              shortName,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRequestsSection(
    BuildContext context,
    AsyncValue<List<Map<String, dynamic>>> bloodRequestsAsync,
    WorkflowState workflow,
    WidgetRef ref,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Urgent Requests Near You',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => context.go('/requests'),
              child: Text(
                'View All',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        bloodRequestsAsync.when(
          loading: () => const LoadingWidget(message: 'Loading requests...'),
          error: (error, st) => ErrorWidget(
            message: error.toString(),
            onRetry: () => ref.refresh(bloodRequestsProvider),
          ),
          data: (requests) {
            if (requests.isEmpty) {
              return const EmptyStateWidget(
                title: 'No Active Requests',
                message: 'No blood requests available right now',
                icon: Icons.bloodtype_outlined,
              );
            }

            final displayRequests = requests
                .where((request) => request['status'] != 'Closed')
                .take(2)
                .toList();

            if (displayRequests.isEmpty) {
              return const EmptyStateWidget(
                title: 'No Active Requests',
                message: 'All current requests have been fulfilled',
                icon: Icons.check_circle_outline,
              );
            }

            return Column(
              children: [
                for (
                  var index = 0;
                  index < displayRequests.length;
                  index++
                ) ...[
                  UrgentRequestItem(
                    bloodType: displayRequests[index]['bloodGroup'] ?? 'O+',
                    hospitalName: displayRequests[index]['ward'] ?? 'Hospital',
                    distance: '${index + 1} km away',
                    matchStatus: '${95 - (index * 5)}% Match',
                    isRespondButton: index == 0,
                    badgeColor: index == 0
                        ? null
                        : AppColors.surfaceContainerHigh,
                    badgeTextColor: index == 0 ? null : AppColors.onSurface,
                    onTap: () {
                      ref
                          .read(workflowProvider.notifier)
                          .selectRequest(displayRequests[index]['id']);
                      context.push(
                        workflow.isDonorRegistered
                            ? '/home/request-details'
                            : '/donor/register',
                      );
                    },
                  ),
                  if (index != displayRequests.length - 1)
                    const SizedBox(height: 16),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _RegisterDonorCard extends StatelessWidget {
  const _RegisterDonorCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.how_to_reg, color: Colors.white, size: 32),
          const SizedBox(height: 12),
          Text(
            'Register as a Donor',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete your donor profile before accepting requests. Patients and hospitals will be able to find you in the donor list.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.white, height: 1.35),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Register Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
