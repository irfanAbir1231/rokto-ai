import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../models/recurring_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/thalassemia_provider.dart';
import '../../repositories/thalassemia_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page_app_bar.dart';

class ThalassemiaGroupScreen extends ConsumerStatefulWidget {
  const ThalassemiaGroupScreen({super.key});

  @override
  ConsumerState<ThalassemiaGroupScreen> createState() =>
      _ThalassemiaGroupScreenState();
}

class _ThalassemiaGroupScreenState extends ConsumerState<ThalassemiaGroupScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(thalassemiaProvider.notifier).loadOverview();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(thalassemiaProvider);
    final isThalassemiaPatient =
        ref.watch(patientProfileProvider).value?['isThalassemiaPatient']
            as bool? ??
        false;

    if (!isThalassemiaPatient) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: const AppPageAppBar.back(title: 'Recurring Blood Pools'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.toggle_off_outlined,
                  size: 64,
                  color: AppColors.outlineVariant,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Enable thalassemia care first',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Turn on the thalassemia patient option in your profile to use recurring blood pools.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () =>
                      context.push('/patient/profile-setup?return=/profile'),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Profile'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageAppBar.back(
        title: 'Thalassemia Care Pools',
        showHairline: false,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.onSurfaceVariant,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Pools'),
            Tab(text: 'Rotation'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _GroupsTab(state: state),
          _ScheduleTab(state: state),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateGroupSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('New Pool'),
      ),
    );
  }

  void _showCreateGroupSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _CreateGroupSheet(),
    );
  }
}

class _GroupsTab extends ConsumerWidget {
  const _GroupsTab({required this.state});

  final ThalassemiaState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (state.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }
    if (state.requests.isEmpty) {
      return const _EmptyState(
        icon: Icons.group_outlined,
        title: 'No pools yet',
        subtitle: 'Create a recurring donor pool for a thalassemia patient.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: state.requests.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final request = state.requests[index];
        final donorCount = state.commitments
            .where((c) => c.requestId == request.id && c.isActive)
            .length;
        return _GroupCard(
          request: request,
          donorCount: donorCount,
          onViewSchedule: () async {
            await ref
                .read(thalassemiaProvider.notifier)
                .loadCommitmentsForRequest(request.id);
            if (!context.mounted) return;
            _showScheduleSheet(
              context,
              patientName: request.patientName,
              schedule: ref.read(thalassemiaProvider).schedule,
            );
          },
        );
      },
    );
  }
}

class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab({required this.state});

  final ThalassemiaState state;

  @override
  Widget build(BuildContext context) {
    if (state.schedule.isEmpty) {
      return const _EmptyState(
        icon: Icons.calendar_today_outlined,
        title: 'No rotation selected',
        subtitle: 'Open a pool schedule to preview the five donation slots.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: state.schedule.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, index) {
        final item = state.schedule[index];
        final date = DateTime.tryParse(item['sessionDate'] as String? ?? '');
        return _ScheduleCard(
          session: item['session'] as int? ?? index + 1,
          donorName: item['donorName'] as String? ?? 'Unknown donor',
          sessionDate: date,
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.request,
    required this.donorCount,
    required this.onViewSchedule,
  });

  final RecurringRequest request;
  final int donorCount;
  final VoidCallback onViewSchedule;

  @override
  Widget build(BuildContext context) {
    final isFull = donorCount >= maxDonorsPerThalassemiaGroup;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _BloodGroupBadge(bloodGroup: request.bloodGroup),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.patientName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.onSurface,
                      ),
                    ),
                    Text(
                      'Every ${request.frequencyDays} days',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              _CapacityPill(count: donorCount),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: donorCount / maxDonorsPerThalassemiaGroup,
              minHeight: 8,
              backgroundColor: AppColors.surfaceVariant,
              color: isFull ? AppColors.tertiary : AppColors.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isFull
                ? 'This pool has a complete five-donor rotation.'
                : '${maxDonorsPerThalassemiaGroup - donorCount} donor slot${maxDonorsPerThalassemiaGroup - donorCount == 1 ? '' : 's'} still open.',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          if (request.nextSessionDate != null || request.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: AppColors.outlineVariant, height: 1),
            const SizedBox(height: 12),
            if (request.nextSessionDate != null)
              Row(
                children: [
                  const Icon(Icons.event, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'First session: ${_fmtDate(request.nextSessionDate!)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            if (request.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                request.notes,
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
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: donorCount == 0 ? null : onViewSchedule,
              icon: const Icon(Icons.calendar_month, size: 18),
              label: Text(
                donorCount == 0
                    ? 'Waiting for donors'
                    : 'View five-slot rotation',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateGroupSheet extends ConsumerStatefulWidget {
  const _CreateGroupSheet();

  @override
  ConsumerState<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends ConsumerState<_CreateGroupSheet> {
  final _nameController = TextEditingController();
  final _notesController = TextEditingController();
  String _bloodGroup = AppConfig.bloodGroups.first;
  int _frequencyDays = 30;
  DateTime _firstSessionDate = DateTime.now().add(const Duration(days: 7));
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(patientProfileProvider).value;
    final name = profile?['fullName'] as String?;
    final bloodGroup = profile?['bloodGroup'] as String?;
    if (name != null) _nameController.text = name;
    if (bloodGroup != null && AppConfig.bloodGroups.contains(bloodGroup)) {
      _bloodGroup = bloodGroup;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create Recurring Blood Pool',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Up to five donors can commit and rotate by the selected interval.',
            style: TextStyle(color: AppColors.onSurfaceVariant, height: 1.35),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            decoration: _inputDecoration('Patient name', Icons.person_outline),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _bloodGroup,
            decoration: _inputDecoration('Blood group', Icons.bloodtype),
            items: AppConfig.bloodGroups
                .map(
                  (group) => DropdownMenuItem(value: group, child: Text(group)),
                )
                .toList(),
            onChanged: (value) => setState(() {
              _bloodGroup = value ?? AppConfig.bloodGroups.first;
            }),
          ),
          const SizedBox(height: 16),
          _StepperRow(
            label: 'Repeat every',
            value: '$_frequencyDays days',
            onDecrease: () {
              setState(
                () => _frequencyDays = (_frequencyDays - 5).clamp(7, 90),
              );
            },
            onIncrease: () {
              setState(
                () => _frequencyDays = (_frequencyDays + 5).clamp(7, 90),
              );
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickFirstSessionDate,
            icon: const Icon(Icons.event),
            label: Text('First session: ${_fmtDate(_firstSessionDate)}'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: _inputDecoration(
              'Care notes for donors',
              Icons.description_outlined,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _loading ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.onPrimary,
                      ),
                    )
                  : const Text('Create Pool'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFirstSessionDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _firstSessionDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _firstSessionDate = picked);
  }

  Future<void> _submit() async {
    if (_nameController.text.trim().isEmpty) return;
    setState(() => _loading = true);
    final profile = ref.read(userProfileProvider).value;
    final request = RecurringRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      patientId: profile?.uid ?? 'unknown',
      patientName: _nameController.text.trim(),
      bloodGroup: _bloodGroup,
      frequencyDays: _frequencyDays,
      createdAt: DateTime.now(),
      nextSessionDate: _firstSessionDate,
      notes: _notesController.text.trim(),
    );
    final ok = await ref
        .read(thalassemiaProvider.notifier)
        .createRequest(request);
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Recurring pool created' : 'Failed to create pool'),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String label;
  final String value;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(onPressed: onDecrease, icon: const Icon(Icons.remove)),
          SizedBox(
            width: 68,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          IconButton(onPressed: onIncrease, icon: const Icon(Icons.add)),
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.session,
    required this.donorName,
    this.sessionDate,
  });

  final int session;
  final String donorName;
  final DateTime? sessionDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          _SlotBadge(label: '#$session'),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  donorName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
                if (sessionDate != null)
                  Text(
                    _fmtDate(sessionDate!),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BloodGroupBadge extends StatelessWidget {
  const _BloodGroupBadge({required this.bloodGroup});

  final String bloodGroup;

  @override
  Widget build(BuildContext context) => _SlotBadge(label: bloodGroup);
}

class _SlotBadge extends StatelessWidget {
  const _SlotBadge({required this.label});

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

class _CapacityPill extends StatelessWidget {
  const _CapacityPill({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final isFull = count >= maxDonorsPerThalassemiaGroup;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isFull ? AppColors.tertiaryFixed : AppColors.primaryFixed,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count/$maxDonorsPerThalassemiaGroup',
        style: TextStyle(
          fontSize: 12,
          color: isFull ? AppColors.onTertiaryFixed : AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: AppColors.outlineVariant),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showScheduleSheet(
  BuildContext context, {
  required String patientName,
  required List<Map<String, dynamic>> schedule,
}) {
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
            'Rotation for $patientName',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Donors repeat in order so the patient has continuing coverage.',
            style: TextStyle(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          if (schedule.isEmpty)
            const Text(
              'No donors have joined this pool yet.',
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
                    _SlotBadge(label: '#${item['session']}'),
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
                        '${date.day}/${date.month}/${date.year}',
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

InputDecoration _inputDecoration(String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: AppColors.surfaceContainerLowest,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.outlineVariant),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
  );
}

String _fmtDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
}
