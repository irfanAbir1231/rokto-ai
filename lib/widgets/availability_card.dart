import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/workflow_provider.dart';
import '../theme/app_colors.dart';
import 'app_card.dart';

class AvailabilityCard extends ConsumerWidget {
  const AvailabilityCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Prefer real Firestore profile, fall back to local workflow state
    final donorProfile = ref.watch(donorProfileProvider).value;
    final localProfile = ref.watch(workflowProvider).donorRegistration;

    final isAvailable =
        donorProfile?.isAvailable ?? localProfile?.available ?? true;

    return AppCard(
      padding: const EdgeInsets.all(20),
      borderColor: isAvailable
          ? AppColors.tertiary.withValues(alpha: 0.3)
          : AppColors.surfaceContainerLow,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isAvailable ? Colors.green : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isAvailable
                          ? 'Available to Donate'
                          : 'Currently Unavailable',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppColors.onSurface,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isAvailable
                      ? 'You will receive emergency alerts'
                      : 'You won\'t be notified for new requests',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          Switch(
            value: isAvailable,
            onChanged: (value) async {
              if (donorProfile != null) {
                await ref.read(donorServiceProvider).updateAvailability(
                      donorProfile.uid,
                      value ? 'available' : 'unavailable',
                    );
              } else if (localProfile != null) {
                ref.read(workflowProvider.notifier).registerDonor(
                      localProfile.copyWith(available: value),
                    );
              }
            },
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.tertiary,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: AppColors.surfaceVariant,
          ),
        ],
      ),
    );
  }
}
