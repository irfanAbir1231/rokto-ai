import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/user_provider.dart';
import '../../theme/app_colors.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  bool _isEnSelected = true;
  bool _isHoveringIcon = false;
  bool _isSigningIn = false;

  Future<void> _onContinueWithGoogle() async {
    setState(() => _isSigningIn = true);
    try {
      final credential = await ref.read(authServiceProvider).signInWithGoogle();
      final uid = credential.user?.uid;
      if (uid == null || !mounted) return;

      final profile = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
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
          // Unknown roles fall through to the role-selection screen below.
        }
      }

      if (role == null) {
        context.go('/role-selection');
      } else if (role == UserRole.patient && !patientProfileComplete) {
        context.go('/patient/profile-setup');
      } else {
        context.go('/home');
      }
    } catch (error) {
      if (!mounted) return;
      final message =
          error.toString().contains('serverClientId must be provided')
          ? 'Google sign-in is missing the Web OAuth client ID. Add a Web OAuth client in Firebase and re-download google-services.json, or run with --dart-define=GOOGLE_WEB_CLIENT_ID=<web-client-id>.'
          : 'Google sign-in failed: $error';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Language Toggle
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildLanguageButton('EN', _isEnSelected, () {
                        setState(() => _isEnSelected = true);
                      }),
                      _buildLanguageButton('বাংলা', !_isEnSelected, () {
                        setState(() => _isEnSelected = false);
                      }),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Icon
                        MouseRegion(
                          onEnter: (_) =>
                              setState(() => _isHoveringIcon = true),
                          onExit: (_) =>
                              setState(() => _isHoveringIcon = false),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            transform: Matrix4.rotationZ(
                              _isHoveringIcon ? 0 : -0.2,
                            ), // -12 degrees approx
                            alignment: Alignment.center,
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryContainer.withOpacity(
                                    0.15,
                                  ),
                                  blurRadius: 24,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.water_drop,
                              color: AppColors.primary,
                              size: 40,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        Text(
                          'Welcome to Rokto AI',
                          style: textTheme.headlineLarge?.copyWith(
                            color: AppColors.onBackground,
                            letterSpacing: -0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Continue securely with your Google account to manage real blood requests, donor matches, and patient care details.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 40),

                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _isSigningIn
                                ? null
                                : _onContinueWithGoogle,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.onSurface,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              side: const BorderSide(
                                color: AppColors.outlineVariant,
                              ),
                              backgroundColor: AppColors.surfaceContainerLowest,
                            ),
                            child: _isSigningIn
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 22,
                                        height: 22,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            11,
                                          ),
                                        ),
                                        child: const Text(
                                          'G',
                                          style: TextStyle(
                                            color: Color(0xFF4285F4),
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Continue with Google',
                                        style: textTheme.labelLarge?.copyWith(
                                          color: AppColors.onSurface,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: _isSigningIn
                              ? null
                              : () {
                                  ref
                                      .read(adminReturnPathProvider.notifier)
                                      .state = GoRouterState.of(
                                    context,
                                  ).uri.toString();
                                  context.push('/admin/login');
                                },
                          icon: const Icon(Icons.admin_panel_settings_outlined),
                          label: const Text('Admin Login'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Footer
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                      height: 1.5,
                    ),
                    children: const [
                      TextSpan(
                        text: 'By continuing, you agree to Rokto AI\'s\n',
                      ),
                      TextSpan(
                        text: 'Terms of Service',
                        style: TextStyle(
                          color: AppColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      TextSpan(text: ' and '),
                      TextSpan(
                        text: 'Privacy Policy',
                        style: TextStyle(
                          color: AppColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageButton(
    String text,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
