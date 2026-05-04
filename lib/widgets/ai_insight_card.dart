import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AIInsightCard extends StatelessWidget {
  const AIInsightCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B1C1C), // inverse-surface
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Decorative glow
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 128,
              height: 128,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.psychology,
                    color: Color(0xFFFFB4AC), // inverse-primary
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'AI HEALTH INSIGHT',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: const Color(0xFFFFB4AC),
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'You are likely eligible today',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFFF2F0F0), // inverse-on-surface
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Based on your recent health sync and donation history, your iron levels appear optimal.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFC6C6C7), // secondary-fixed-dim
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
