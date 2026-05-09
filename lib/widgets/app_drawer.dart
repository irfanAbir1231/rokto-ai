import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/workflow_provider.dart';
import '../theme/app_colors.dart';
import '../providers/user_provider.dart';
import 'user_avatar.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final UserRole currentRole = ref.watch(userRoleProvider);
    final isThalassemiaPatient =
        ref.watch(patientProfileProvider).value?['isThalassemiaPatient']
            as bool? ??
        false;

    return Drawer(
      backgroundColor: AppColors.surface,
      width: MediaQuery.of(context).size.width * 0.85,
      child: Column(
        children: [
          // Drawer Header / User Profile
          _buildHeader(context, ref, currentRole),

          // Role Switcher Section
          _buildRoleSwitcher(context, ref, currentRole),

          // Primary Navigation List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              children: [
                _buildNavItem(
                  context,
                  icon: Icons.person_outline,
                  label: 'My Profile',
                  onTap: () {
                    Navigator.pop(context);
                    context.go('/profile');
                  },
                ),
                if (currentRole == UserRole.hospital)
                  _buildNavItem(
                    context,
                    icon: Icons.groups_outlined,
                    label: 'Staff Management',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/hospital/staff');
                    },
                  ),
                if (currentRole == UserRole.donor)
                  _buildNavItem(
                    context,
                    icon: Icons.volunteer_activism,
                    label: 'Thalassemia Groups',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/donor/thalassemia-groups');
                    },
                  ),
                if (currentRole == UserRole.patient && isThalassemiaPatient)
                  _buildNavItem(
                    context,
                    icon: Icons.medical_services_outlined,
                    label: 'Thalassemia Care',
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/patient/thalassemia-care');
                    },
                  ),
                _buildNavItem(
                  context,
                  icon: Icons.notifications_outlined,
                  label: 'Notifications',
                  onTap: () {
                    Navigator.pop(context);
                    context.push('/notifications');
                  },
                ),
                _buildNavItem(
                  context,
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Settings coming soon')),
                    );
                  },
                ),
                _buildNavItem(
                  context,
                  icon: Icons.help_outline,
                  label: 'Help Center',
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Help center coming soon')),
                    );
                  },
                ),
              ],
            ),
          ),

          // Footer Links
          _buildFooter(context, ref),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    WidgetRef ref,
    UserRole currentRole,
  ) {
    final donorProfile = ref.watch(workflowProvider).donorRegistration;
    final account = ref.watch(userProfileProvider).value;
    final patientProfile = ref.watch(patientProfileProvider).value;
    final displayName =
        account?.accountName ?? account?.email ?? 'Signed in user';
    final bloodGroup =
        patientProfile?['bloodGroup'] as String? ?? donorProfile?.bloodGroup;
    final hasProfile =
        donorProfile != null || account?.patientProfileComplete == true;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      color: AppColors.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryContainer,
                    width: 2,
                  ),
                ),
                child: UserAvatar(name: displayName, radius: 31),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (bloodGroup != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.errorContainer.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              bloodGroup,
                              style: GoogleFonts.lexend(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Row(
                          children: [
                            Icon(
                              !hasProfile
                                  ? Icons.person_outline
                                  : Icons.verified,
                              color: !hasProfile
                                  ? AppColors.onSurfaceVariant
                                  : AppColors.tertiary,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              !hasProfile
                                  ? 'Profile not set'
                                  : 'Verified Profile',
                              style: GoogleFonts.lexend(
                                fontSize: 12,
                                color: AppColors.onSurfaceVariant,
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
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                Navigator.pop(context);
                if (currentRole == UserRole.donor) {
                  context.push('/donor/register');
                } else {
                  ref.read(userRoleProvider.notifier).state = UserRole.donor;
                  await ref
                      .read(authServiceProvider)
                      .saveUserRole(UserRole.donor);
                  if (!context.mounted) return;
                  context.go('/home');
                }
              },
              icon: const Icon(Icons.favorite, size: 20),
              label: const Text('Donate Now'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSwitcher(
    BuildContext context,
    WidgetRef ref,
    UserRole currentRole,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      color: AppColors.surfaceContainerLow.withOpacity(0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SWITCH ROLE',
            style: GoogleFonts.lexend(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildRoleButton(
                context,
                role: UserRole.donor,
                currentRole: currentRole,
                label: 'Donor',
                icon: Icons.bloodtype,
                onTap: () async {
                  ref.read(userRoleProvider.notifier).state = UserRole.donor;
                  await ref
                      .read(authServiceProvider)
                      .saveUserRole(UserRole.donor);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  context.go('/home');
                },
              ),
              const SizedBox(width: 8),
              _buildRoleButton(
                context,
                role: UserRole.patient,
                currentRole: currentRole,
                label: 'Patient',
                icon: Icons.personal_injury,
                onTap: () async {
                  ref.read(userRoleProvider.notifier).state = UserRole.patient;
                  await ref
                      .read(authServiceProvider)
                      .saveUserRole(UserRole.patient);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  final profile = ref.read(userProfileProvider).value;
                  if (profile?.patientProfileComplete != true) {
                    context.go('/patient/profile-setup');
                  } else {
                    context.go('/home');
                  }
                },
              ),
              const SizedBox(width: 8),
              _buildRoleButton(
                context,
                role: UserRole.hospital,
                currentRole: currentRole,
                label: 'Hospital',
                icon: Icons.local_hospital,
                onTap: () async {
                  ref.read(userRoleProvider.notifier).state = UserRole.hospital;
                  await ref
                      .read(authServiceProvider)
                      .saveUserRole(UserRole.hospital);
                  if (!context.mounted) return;
                  Navigator.pop(context);
                  context.go('/home');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoleButton(
    BuildContext context, {
    required UserRole role,
    required UserRole currentRole,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final bool isSelected = role == currentRole;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryContainer.withOpacity(0.1)
                : AppColors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryContainer.withOpacity(0.2)
                  : Colors.transparent,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.onSurfaceVariant,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
        ),
        title: Text(
          label,
          style: GoogleFonts.lexend(
            fontSize: 16,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
            color: isSelected ? AppColors.primary : AppColors.onSurface,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        tileColor: isSelected ? AppColors.primary.withOpacity(0.05) : null,
      ),
    );
  }

  Widget _buildFooter(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () {},
              child: Text(
                'Privacy Policy',
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.outlineVariant),
              padding: const EdgeInsets.symmetric(vertical: 16),
              minimumSize: const Size(double.infinity, 0),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
