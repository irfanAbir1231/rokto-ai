import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'app_card.dart';

class UrgentRequestItem extends StatelessWidget {
  final String bloodType;
  final String hospitalName;
  final String requestMeta;
  final String matchStatus;
  final IconData matchStatusIcon;
  final Color? matchStatusColor;
  final bool isRespondButton;
  final Color? badgeColor;
  final Color? badgeTextColor;

  const UrgentRequestItem({
    super.key,
    required this.bloodType,
    required this.hospitalName,
    required this.requestMeta,
    required this.matchStatus,
    this.matchStatusIcon = Icons.info,
    this.matchStatusColor,
    this.isRespondButton = true,
    this.badgeColor,
    this.badgeTextColor,
    this.onTap,
  });

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              // Blood Type Badge
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: badgeColor ?? AppColors.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    bloodType,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: badgeTextColor ?? AppColors.onErrorContainer,
                      height: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              // Request Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospitalName,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: AppColors.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on,
                              size: 16,
                              color: AppColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              requestMeta,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceVariant,
                            shape: BoxShape.circle,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              matchStatusIcon,
                              size: 16,
                              color:
                                  matchStatusColor ?? AppColors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              matchStatus,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: matchStatusColor ??
                                        AppColors.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Action Button
          SizedBox(
            width: double.infinity,
            child: isRespondButton
                ? ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: const Text('Respond'),
                  )
                : OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.onSurface,
                      side: const BorderSide(color: AppColors.outline),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('View Details'),
                  ),
          ),
        ],
      ),
    );
  }
}
