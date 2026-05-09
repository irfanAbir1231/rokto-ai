import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/donor_commitment.dart';
import '../../providers/auth_provider.dart';
import '../../providers/thalassemia_provider.dart';
import '../../providers/workflow_provider.dart';
import '../../repositories/thalassemia_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page_app_bar.dart';

class ThalassemiaDonorScreen extends ConsumerStatefulWidget {
  const ThalassemiaDonorScreen({super.key});

  @override
  ConsumerState<ThalassemiaDonorScreen> createState() =>
      _ThalassemiaDonorScreenState();
}

class _ThalassemiaDonorScreenState
    extends ConsumerState<ThalassemiaDonorScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(thalassemiaProvider.notifier).loadOverview();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(thalassemiaProvider);
    final account = ref.watch(userProfileProvider).value;
    final donor = ref.watch(donorProfileProvider).value;
    final localDonor = ref.watch(workflowProvider).donorRegistration;
    final donorId = account?.uid ?? '';
    final donorName =
        donor?.name ?? localDonor?.name ?? account?.displayName ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppPageAppBar.back(title: 'Thalassemia Pools'),
      body: state.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : state.requests.isEmpty
          ? const _EmptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: state.requests.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, index) {
                final request = state.requests[index];
                final commitments = state.commitments
                    .where((c) => c.requestId == request.id && c.isActive)
                    .toList();
                final isJoined = commitments.any((c) => c.donorId == donorId);
                final isFull =
                    commitments.length >= maxDonorsPerThalassemiaGroup &&
                    !isJoined;

                return _GroupCard(
                  patientName: request.patientName,
                  bloodGroup: request.bloodGroup,
                  frequencyDays: request.frequencyDays,
                  donorCount: commitments.length,
                  firstSessionDate: request.nextSessionDate,
                  notes: request.notes,
                  isJoined: isJoined,
                  isFull: isFull,
                  onJoin: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    if (donorId.isEmpty || donorName.trim().isEmpty) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Register as a donor first'),
                        ),
                      );
                      return;
                    }
                    final commitment = DonorCommitment(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      donorId: donorId,
                      donorName: donorName.trim(),
                      requestId: request.id,
                      bloodGroup: request.bloodGroup,
                      joinedAt: DateTime.now(),
                    );
                    final ok = await ref
                        .read(thalassemiaProvider.notifier)
                        .joinGroup(commitment);
                    if (!mounted) return;
                    final error = ref.read(thalassemiaProvider).error;
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'Committed to recurring donation'
                              : error ?? 'Could not join this pool',
                        ),
                      ),
                    );
                  },
                  onLeave: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    final ok = await ref
                        .read(thalassemiaProvider.notifier)
                        .leaveGroup(donorId, request.id);
                    if (!mounted) return;
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          ok
                              ? 'You left this recurring pool'
                              : 'Could not leave this pool',
                        ),
                      ),
                    );
                  },
                  onViewRotation: commitments.isEmpty
                      ? null
                      : () async {
                          await ref
                              .read(thalassemiaProvider.notifier)
                              .loadCommitmentsForRequest(request.id);
                          if (!context.mounted) return;
                          _showSchedule(
                            context,
                            request.patientName,
                            ref.read(thalassemiaProvider).schedule,
                          );
                        },
                );
              },
            ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.patientName,
    required this.bloodGroup,
    required this.frequencyDays,
    required this.donorCount,
    required this.firstSessionDate,
    required this.notes,
    required this.isJoined,
    required this.isFull,
    required this.onJoin,
    required this.onLeave,
    required this.onViewRotation,
  });

  final String patientName;
  final String bloodGroup;
  final int frequencyDays;
  final int donorCount;
  final DateTime? firstSessionDate;
  final String notes;
  final bool isJoined;
  final bool isFull;
  final VoidCallback onJoin;
  final VoidCallback onLeave;
  final VoidCallback? onViewRotation;

  @override
  Widget build(BuildContext context) {
    final remaining = maxDonorsPerThalassemiaGroup - donorCount;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isJoined ? AppColors.primary : AppColors.outlineVariant,
          width: isJoined ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Badge(bloodGroup),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patientName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Text(
                      'Donate every $frequencyDays days in rotation',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isJoined) const _JoinedPill(),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.people,
                size: 16,
                color: AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                '$donorCount / $maxDonorsPerThalassemiaGroup donors',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                isFull ? 'Full' : '$remaining open',
                style: TextStyle(
                  fontSize: 13,
                  color: isFull ? AppColors.error : AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: donorCount / maxDonorsPerThalassemiaGroup,
              minHeight: 8,
              backgroundColor: AppColors.surfaceVariant,
              color: isFull ? AppColors.tertiary : AppColors.primary,
            ),
          ),
          if (firstSessionDate != null || notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            if (firstSessionDate != null)
              Row(
                children: [
                  const Icon(Icons.event, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'First session: ${_fmtDate(firstSessionDate!)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                notes,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onViewRotation,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text('Rotation'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: isFull && !isJoined
                      ? null
                      : (isJoined ? onLeave : onJoin),
                  style: FilledButton.styleFrom(
                    backgroundColor: isJoined
                        ? AppColors.error
                        : AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(isJoined ? 'Leave' : 'Commit'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _JoinedPill extends StatelessWidget {
  const _JoinedPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryFixed,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Joined',
        style: TextStyle(
          fontSize: 12,
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.primaryFixed,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.group_outlined,
              size: 64,
              color: AppColors.outlineVariant,
            ),
            SizedBox(height: 16),
            Text(
              'No recurring pools yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Patients create thalassemia donor pools. Check back later or ask a patient to create one.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

void _showSchedule(
  BuildContext context,
  String patientName,
  List<Map<String, dynamic>> schedule,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rotation - $patientName',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          if (schedule.isEmpty)
            const Text(
              'No rotation available yet.',
              style: TextStyle(color: AppColors.onSurfaceVariant),
            )
          else
            ...schedule.map((item) {
              final date = DateTime.tryParse(
                item['sessionDate'] as String? ?? '',
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    _Badge('#${item['session']}'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item['donorName'] as String? ?? 'Unknown donor',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                        ),
                      ),
                    ),
                    if (date != null)
                      Text(
                        _fmtDate(date),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              );
            }),
        ],
      ),
    ),
  );
}

String _fmtDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}
