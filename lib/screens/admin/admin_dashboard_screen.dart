import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../providers/admin_provider.dart';
import '../../repositories/admin_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page_app_bar.dart';
import '../../widgets/app_drawer.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(adminSessionProvider)) {
      return const _AdminGate();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leaveAdmin(context, ref);
      },
      child: Scaffold(
        drawer: const AppDrawer(),
        backgroundColor: AppColors.background,
        appBar: AppPageAppBar.drawer(
          title: 'Admin',
          actions: [
            IconButton(
              tooltip: 'Leave admin',
              onPressed: () => _leaveAdmin(context, ref),
              icon: const Icon(Icons.logout, color: AppColors.primary),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(adminCollectionCountProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Overview',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 680;
                  return GridView.count(
                    crossAxisCount: isWide ? 4 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: isWide ? 1.35 : 1.1,
                    children: const [
                      _CountCard(
                        title: 'Donors',
                        icon: Icons.volunteer_activism,
                        collection: AdminCollection.donors,
                        route: '/admin/donors',
                      ),
                      _CountCard(
                        title: 'Patients',
                        icon: Icons.personal_injury_outlined,
                        collection: AdminCollection.patients,
                        route: '/admin/patients',
                      ),
                      _CountCard(
                        title: 'Hospitals',
                        icon: Icons.local_hospital_outlined,
                        collection: AdminCollection.hospitals,
                        route: '/admin/hospitals',
                      ),
                      _CountCard(
                        title: 'Requests',
                        icon: Icons.bloodtype_outlined,
                        collection: AdminCollection.requests,
                        route: '/admin/requests',
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _leaveAdmin(BuildContext context, WidgetRef ref) {
    final returnPath = ref.read(adminReturnPathProvider);
    ref.read(adminSessionProvider.notifier).state = false;
    context.go(returnPath.startsWith('/admin') ? '/home' : returnPath);
  }
}

class _CountCard extends ConsumerWidget {
  const _CountCard({
    required this.title,
    required this.icon,
    required this.collection,
    required this.route,
  });

  final String title;
  final IconData icon;
  final AdminCollection collection;
  final String route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(adminCollectionCountProvider(collection));

    return InkWell(
      onTap: () => context.push(route),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            const Spacer(),
            count.when(
              data: (value) => Text(
                '$value',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                ),
              ),
              loading: () => const SizedBox(
                height: 32,
                width: 32,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (_, __) => const Icon(Icons.error_outline),
            ),
            const SizedBox(height: 4),
            Text(title, style: GoogleFonts.lexend(fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _AdminGate extends StatelessWidget {
  const _AdminGate();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) context.go('/admin/login');
    });
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
