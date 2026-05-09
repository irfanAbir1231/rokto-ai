import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/user_provider.dart';
import '../../theme/app_colors.dart';
import 'dart:math' as math;

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _routeAfterBootstrap();
  }

  Future<void> _routeAfterBootstrap() async {
    await Future.delayed(const Duration(milliseconds: 900));
    final user = FirebaseAuth.instance.currentUser;
    if (!mounted) return;

    if (user == null) {
      context.go('/login');
      return;
    }

    final profile = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    if (!mounted) return;

    final data = profile.data();
    final roleName = data?['role'] as String?;
    final patientProfileComplete = data?['patientProfileComplete'] == true;
    UserRole? role;
    if (roleName != null) {
      try {
        role = UserRole.values.byName(roleName);
        ref.read(userRoleProvider.notifier).state = role;
      } on ArgumentError {
        // Unknown roles fall through to role selection.
      }
    }

    if (role == null) {
      context.go('/role-selection');
    } else if (role == UserRole.patient && !patientProfileComplete) {
      context.go('/patient/profile-setup');
    } else {
      context.go('/home');
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.surfaceContainerLowest,
                    AppColors.surfaceContainerLow,
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Pulse Logo
                SizedBox(
                  height: 150,
                  width: 150,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _buildPulseRing(0.0, AppColors.primary.withOpacity(0.2)),
                      _buildPulseRing(0.5, AppColors.primary.withOpacity(0.1)),
                      // Core Logo
                      Container(
                        width: 96,
                        height: 96,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.bloodtype,
                          color: AppColors.onPrimary,
                          size: 48,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Text
                Text(
                  'Rokto AI',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppColors.primary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'AI-powered blood connection',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          // Bottom Bouncing Dots
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildBouncingDot(0.0),
                const SizedBox(width: 4),
                _buildBouncingDot(0.2),
                const SizedBox(width: 4),
                _buildBouncingDot(0.4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulseRing(double delay, Color color) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        // Calculate delayed progress
        double progress = (_pulseController.value - delay) % 1.0;
        if (progress < 0) progress += 1.0;

        // Custom easing: cubic-bezier(0.215, 0.61, 0.355, 1) approximation
        // Here we just use a curve
        final curve = Curves.easeOutCubic;
        final curvedProgress = curve.transform(progress);

        final scale = 0.8 + (1.7 * curvedProgress); // Scale from 0.8 to 2.5
        final opacity = 0.5 * (1 - curvedProgress); // Opacity from 0.5 to 0

        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBouncingDot(double delay) {
    return AnimatedBuilder(
      animation: _bounceController,
      builder: (context, child) {
        // Simple bounce with delay
        double progress = (_bounceController.value - delay) % 1.0;
        if (progress < 0) progress += 1.0;

        // Sine wave bounce
        final offset = math.sin(progress * math.pi) * 8;

        return Transform.translate(
          offset: Offset(0, -offset),
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}
