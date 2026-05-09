import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page_app_bar.dart';

class RequestDetailsScreen extends ConsumerStatefulWidget {
  const RequestDetailsScreen({super.key});

  @override
  ConsumerState<RequestDetailsScreen> createState() =>
      _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends ConsumerState<RequestDetailsScreen> {
  int _selectedUnits = 1;

  @override
  Widget build(BuildContext context) {
    final workflow = ref.watch(workflowProvider);
    final request = workflow.activeRequest;

    if (!workflow.hasActiveRequest) {
      return _DetailsScaffold(
        body: const Center(child: Text('No active request selected.')),
      );
    }

    final remainingUnits = (request.unitsNeeded - request.unitsSecured)
        .clamp(1, request.unitsNeeded)
        .toInt();
    if (_selectedUnits > remainingUnits) _selectedUnits = remainingUnits;

    return _DetailsScaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 132),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _UrgentNotice(request: request),
                const SizedBox(height: 20),
                _PatientInfoCard(
                  request: request,
                  contactNumber: _contactNumberFor(workflow, request),
                  onCopyContact: _copyContact,
                  onCallContact: _callContact,
                ),
                const SizedBox(height: 16),
                _DonationAmountCard(
                  request: request,
                  remainingUnits: remainingUnits,
                  selectedUnits: _selectedUnits,
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedUnits = value);
                  },
                ),
                const SizedBox(height: 16),
                _LocationCard(
                  request: request,
                  onPreviewDirections: () => _showDirectionsPreview(request),
                  onOpenDirections: () => _openGoogleDirections(request),
                ),
                const SizedBox(height: 16),
                _InstructionsCard(notes: _instructionsOnly(request.notes)),
              ],
            ),
          ),
          _BottomActions(
            isDonorRegistered: workflow.isDonorRegistered,
            selectedUnits: _selectedUnits,
          ),
        ],
      ),
    );
  }

  String _contactNumberFor(WorkflowState workflow, WorkflowRequest request) {
    final match = RegExp(
      r'Contact:\s*([+0-9][+0-9\s-]{6,})',
      caseSensitive: false,
    ).firstMatch(request.notes);
    final fromNotes = match?.group(1)?.trim();
    if (fromNotes != null && fromNotes.isNotEmpty) return fromNotes;
    return workflow.hospitalProfile.phone.trim();
  }

  String _instructionsOnly(String notes) {
    final cleaned = notes
        .replaceAll(
          RegExp(r'Contact:\s*[+0-9][+0-9\s-]{6,}', caseSensitive: false),
          '',
        )
        .trim();
    if (cleaned.isEmpty) {
      return 'Please eat before arriving. Hospital staff will verify eligibility before collection.';
    }
    return cleaned;
  }

  Future<void> _copyContact(String contactNumber) async {
    if (contactNumber.isEmpty) {
      _showSnack('No contact number is available for this request.');
      return;
    }
    await Clipboard.setData(ClipboardData(text: contactNumber));
    _showSnack('Contact number copied.');
  }

  Future<void> _callContact(String contactNumber) async {
    if (contactNumber.isEmpty) {
      _showSnack('No contact number is available for this request.');
      return;
    }
    final uri = Uri(scheme: 'tel', path: contactNumber.replaceAll(' ', ''));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      return;
    }
    _showSnack('Could not start a call on this device.');
  }

  Future<void> _openGoogleDirections(WorkflowRequest request) async {
    final destination = request.ward.trim().isEmpty
        ? 'blood bank Bangladesh'
        : request.ward.trim();
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
      'travelmode': 'driving',
    });
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    _showSnack('Could not open Google Maps.');
  }

  void _showDirectionsPreview(WorkflowRequest request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _DirectionsPreviewSheet(
        request: request,
        onOpenDirections: () {
          Navigator.of(context).pop();
          _openGoogleDirections(request);
        },
      ),
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _DetailsScaffold extends StatelessWidget {
  const _DetailsScaffold({required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppPageAppBar.back(title: 'Request Details'),
      body: body,
    );
  }
}

class _UrgentNotice extends StatelessWidget {
  const _UrgentNotice({required this.request});

  final WorkflowRequest request;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.error.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.emergency, color: AppColors.primary, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Urgent Blood Needed',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${request.patientName} needs ${request.unitsNeeded} unit${request.unitsNeeded == 1 ? '' : 's'} by ${request.deadline}. Your response can help complete this request.',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.onSurface),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientInfoCard extends StatelessWidget {
  const _PatientInfoCard({
    required this.request,
    required this.contactNumber,
    required this.onCopyContact,
    required this.onCallContact,
  });

  final WorkflowRequest request;
  final String contactNumber;
  final ValueChanged<String> onCopyContact;
  final ValueChanged<String> onCallContact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primaryFixed,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.person_outline,
                  color: AppColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.patientName,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Request ${request.id}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              _BloodBadge(bloodGroup: request.bloodGroup),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onCopyContact(contactNumber),
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Copy'),
                  style: _contactButtonStyle(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => onCallContact(contactNumber),
                  icon: const Icon(Icons.call, size: 18),
                  label: const Text('Call'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonationAmountCard extends StatelessWidget {
  const _DonationAmountCard({
    required this.request,
    required this.remainingUnits,
    required this.selectedUnits,
    required this.onChanged,
  });

  final WorkflowRequest request;
  final int remainingUnits;
  final int selectedUnits;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final unitOptions = List<int>.generate(
      remainingUnits,
      (index) => index + 1,
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop_outlined, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Donation Amount',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${request.unitsSecured}/${request.unitsNeeded} secured',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            initialValue: selectedUnits,
            items: unitOptions
                .map(
                  (unit) => DropdownMenuItem<int>(
                    value: unit,
                    child: Text('$unit unit${unit == 1 ? '' : 's'}'),
                  ),
                )
                .toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
              labelText: 'I want to donate',
              prefixIcon: const Icon(Icons.bloodtype_outlined),
              filled: true,
              fillColor: AppColors.surfaceContainerLow,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.outlineVariant),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$remainingUnits unit${remainingUnits == 1 ? '' : 's'} still needed for this request.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.request,
    required this.onPreviewDirections,
    required this.onOpenDirections,
  });

  final WorkflowRequest request;
  final VoidCallback onPreviewDirections;
  final VoidCallback onOpenDirections;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Location',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.local_hospital, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  request.ward,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 150,
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.tertiaryFixed,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.route_outlined,
                    color: AppColors.onTertiaryFixed,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Google Maps directions',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        request.ward,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onPreviewDirections,
                  icon: const Icon(Icons.alt_route, size: 18),
                  label: const Text('Preview'),
                  style: _contactButtonStyle(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onOpenDirections,
                  icon: const Icon(Icons.directions, size: 18),
                  label: const Text('Directions'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DirectionsPreviewSheet extends StatelessWidget {
  const _DirectionsPreviewSheet({
    required this.request,
    required this.onOpenDirections,
  });

  final WorkflowRequest request;
  final VoidCallback onOpenDirections;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Route Preview',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            request.ward,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          const _RouteStep(
            icon: Icons.my_location,
            title: 'Start from your current location',
            subtitle:
                'Google Maps will use your device location after opening.',
          ),
          _RouteStep(
            icon: Icons.local_hospital_outlined,
            title: 'Go to the hospital or blood bank',
            subtitle: request.ward,
          ),
          const _RouteStep(
            icon: Icons.badge_outlined,
            title: 'Verify at the counter',
            subtitle: 'Show the request ID and complete hospital screening.',
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onOpenDirections,
              icon: const Icon(Icons.map),
              label: const Text('Open Google Maps'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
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

class _RouteStep extends StatelessWidget {
  const _RouteStep({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

class _InstructionsCard extends StatelessWidget {
  const _InstructionsCard({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info, color: AppColors.secondary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Special Instructions',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  notes,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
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

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.isDonorRegistered,
    required this.selectedUnits,
  });

  final bool isDonorRegistered;
  final int selectedUnits;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(color: AppColors.surfaceVariant),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                label: const Text('Decline'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () {
                  final route = isDonorRegistered
                      ? '/donor/accept-confirmation?units=$selectedUnits'
                      : '/donor/register';
                  context.push(route);
                },
                icon: const Icon(Icons.check),
                label: Text(
                  'Accept $selectedUnits Unit${selectedUnits == 1 ? '' : 's'}',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: 4,
                  shadowColor: AppColors.primary.withValues(alpha: 0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BloodBadge extends StatelessWidget {
  const _BloodBadge({required this.bloodGroup});

  final String bloodGroup;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          bloodGroup,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppColors.surfaceContainerLowest,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

ButtonStyle _contactButtonStyle() {
  return OutlinedButton.styleFrom(
    foregroundColor: AppColors.primary,
    side: const BorderSide(color: AppColors.primary, width: 1.5),
    padding: const EdgeInsets.symmetric(vertical: 13),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}
