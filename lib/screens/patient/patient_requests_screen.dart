import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../config/app_config.dart';
import '../../models/hospital_profile.dart';
import '../../providers/async_providers.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/donor_home_app_bar.dart';

class PatientRequestsScreen extends ConsumerStatefulWidget {
  const PatientRequestsScreen({super.key});

  @override
  ConsumerState<PatientRequestsScreen> createState() =>
      _PatientRequestsScreenState();
}

class _PatientRequestsScreenState
    extends ConsumerState<PatientRequestsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientController = TextEditingController();
  final _contactController = TextEditingController();
  final _unitsController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  TextEditingController? _hospitalAutocompleteController;
  String? _selectedBloodGroup;
  String? _selectedUrgency;
  String? _selectedHospitalId;
  HospitalProfile? _selectedHospital;
  String _lastHospitalQuery = '';
  int? _lastHospitalResultCount;
  String? _hospitalLookupError;

  @override
  void dispose() {
    _hospitalAutocompleteController?.removeListener(_syncHospitalInput);
    _patientController.dispose();
    _contactController.dispose();
    _unitsController.dispose();
    _hospitalController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _syncHospitalInput() {
    final controller = _hospitalAutocompleteController;
    if (controller == null) return;
    if (_hospitalController.text != controller.text) {
      _hospitalController.text = controller.text;
    }
    if (_selectedHospital != null &&
        _selectedHospital!.hospitalName != controller.text) {
      if (!mounted) return;
      setState(() {
        _selectedHospital = null;
        _selectedHospitalId = null;
      });
    }
  }

  Future<Iterable<HospitalProfile>> _loadHospitalOptions(String query) async {
    try {
      final results = await ref.read(hospitalSearchProvider(query).future);
      if (mounted) {
        setState(() {
          _lastHospitalQuery = query.trim();
          _lastHospitalResultCount = results.length;
          _hospitalLookupError = null;
        });
      }
      return results;
    } catch (error) {
      if (mounted) {
        setState(() {
          _lastHospitalQuery = query.trim();
          _lastHospitalResultCount = 0;
          _hospitalLookupError = error.toString();
        });
      }
      return const Iterable<HospitalProfile>.empty();
    }
  }

  Future<void> _openHospitalPicker(TextEditingController controller) async {
    final hospitals = (await _loadHospitalOptions('')).toList();
    if (!mounted || hospitals.isEmpty) return;
    final selected = await showModalBottomSheet<HospitalProfile>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: hospitals.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: AppColors.surfaceVariant),
            itemBuilder: (context, index) {
              final hospital = hospitals[index];
              final subtitle = [hospital.city, hospital.division]
                  .where((s) => s.trim().isNotEmpty)
                  .join(', ');
              return ListTile(
                leading: const Icon(Icons.local_hospital),
                title: Text(hospital.hospitalName),
                subtitle: subtitle.isEmpty ? null : Text(subtitle),
                onTap: () => Navigator.of(context).pop(hospital),
              );
            },
          ),
        );
      },
    );
    if (selected == null || !mounted) return;
    setState(() {
      _selectedHospital = selected;
      _selectedHospitalId = selected.id;
      _hospitalController.text = selected.hospitalName;
      controller.text = selected.hospitalName;
      _lastHospitalResultCount = null;
      _hospitalLookupError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const DonorHomeAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Request Blood',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Fill out the details below to broadcast a blood request to nearby donors.',
                style: GoogleFonts.lexend(
                  fontSize: 16,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader(Icons.person, 'Patient Details'),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Patient Name',
                        placeholder: 'Enter patient\'s full name',
                        controller: _patientController,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Contact Number',
                        placeholder: 'Enter contact number',
                        controller: _contactController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 32),

                      _buildSectionHeader(Icons.bloodtype, 'Blood Requirements'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: _buildDropdownField(
                              label: 'Blood Group',
                              value: _selectedBloodGroup,
                              items: AppConfig.bloodGroups,
                              onChanged: (val) =>
                                  setState(() => _selectedBloodGroup = val),
                              validator: (value) =>
                                  value == null ? 'Select blood group' : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 1,
                            child: _buildTextField(
                              label: 'Units (Bags)',
                              placeholder: 'e.g., 2',
                              controller: _unitsController,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                final units =
                                    int.tryParse(value?.trim() ?? '');
                                if (units == null || units < 1)
                                  return 'Enter 1+';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildDropdownField(
                        label: 'Urgency',
                        value: _selectedUrgency,
                        items: [
                          'Critical (Next 6 hours)',
                          'High (Next 24 hours)',
                          'Normal (Within 48 hours)'
                        ],
                        onChanged: (val) =>
                            setState(() => _selectedUrgency = val),
                        validator: (value) =>
                            value == null ? 'Select urgency' : null,
                      ),
                      const SizedBox(height: 32),

                      _buildSectionHeader(
                          Icons.local_hospital, 'Location Details'),
                      const SizedBox(height: 16),
                      _buildHospitalAutocomplete(),
                      const SizedBox(height: 16),
                      _NominatimLocationField(
                        controller: _locationController,
                      ),
                      const SizedBox(height: 32),

                      _buildTextField(
                        label: 'Additional Notes (Optional)',
                        placeholder:
                            'Any specific requirements or instructions...',
                        controller: _notesController,
                        maxLines: 3,
                        validator: (_) => null,
                      ),
                      const SizedBox(height: 32),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              _publishPatientRequest();
                              context.push('/ai-matching');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.onPrimary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            shadowColor: AppColors.primary.withOpacity(0.3),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Submit Request',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.send, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          'By submitting, your request will be broadcasted to eligible donors nearby.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.lexend(
                            fontSize: 12,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Divider(color: AppColors.surfaceVariant),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String placeholder,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: GoogleFonts.lexend(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator ??
              (value) => (value == null || value.trim().isEmpty)
                  ? 'Required'
                  : null,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: GoogleFonts.lexend(
                color: AppColors.onSurfaceVariant.withOpacity(0.5)),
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: GoogleFonts.lexend(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        DropdownButtonFormField<String>(
          value: value,
          items:
              items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
          validator: validator,
          icon: const Icon(Icons.arrow_drop_down,
              color: AppColors.onSurfaceVariant),
          decoration: InputDecoration(
            hintText: 'Select',
            hintStyle: GoogleFonts.lexend(
                color: AppColors.onSurfaceVariant.withOpacity(0.5)),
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  void _publishPatientRequest() {
    final nextId = 'REQ-${DateTime.now().millisecondsSinceEpoch}';
    final urgency = _selectedUrgency!;
    final hospital = _selectedHospital;
    if (hospital == null || _selectedHospitalId == null) return;
    final hospitalText = hospital.hospitalName;
    final auth = FirebaseAuth.instance.currentUser;
    final request = WorkflowRequest(
      id: nextId,
      patientName: _patientController.text.trim(),
      bloodGroup: _selectedBloodGroup!,
      unitsNeeded: int.parse(_unitsController.text.trim()),
      urgency: urgency.split(' ').first,
      deadline: _deadlineForUrgency(urgency),
      ward: '$hospitalText - ${_locationController.text.trim()}',
      notes: _notesController.text.trim().isEmpty
          ? 'Contact: ${_contactController.text.trim()}'
          : '${_notesController.text.trim()} Contact: ${_contactController.text.trim()}',
      hospitalId: hospital.id,
      hospitalName: hospitalText,
      isPublic: false,
      createdBy: auth?.uid,
      createdByRole: 'patient',
    );
    ref.read(workflowProvider.notifier).publishRequest(request);
  }

  Widget _buildHospitalAutocomplete() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Hospital/Clinic Name',
            style: GoogleFonts.lexend(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Autocomplete<HospitalProfile>(
          displayStringForOption: (h) => h.hospitalName,
          optionsBuilder: (TextEditingValue value) async {
            return _loadHospitalOptions(value.text);
          },
          fieldViewBuilder:
              (context, controller, focusNode, onFieldSubmitted) {
            if (_hospitalAutocompleteController != controller) {
              _hospitalAutocompleteController?.removeListener(_syncHospitalInput);
              _hospitalAutocompleteController = controller;
              controller.addListener(_syncHospitalInput);
            }
            if (controller.text.isEmpty &&
                _hospitalController.text.isNotEmpty) {
              controller.text = _hospitalController.text;
            }
            return TextFormField(
              controller: controller,
              focusNode: focusNode,
              onTap: () {
                if (controller.text.isEmpty) {
                  controller.text = '';
                }
              },
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                if (_selectedHospitalId == null) {
                  return 'Select a registered hospital from the list';
                }
                return null;
              },
              decoration: InputDecoration(
                hintText: 'Search hospital or type name',
                hintStyle: GoogleFonts.lexend(
                  color: AppColors.onSurfaceVariant.withOpacity(0.5),
                ),
                filled: true,
                fillColor: AppColors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppColors.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                suffixIcon: _selectedHospitalId == null
                    ? IconButton(
                        icon: const Icon(
                          Icons.search,
                          color: AppColors.onSurfaceVariant,
                        ),
                        onPressed: () => _openHospitalPicker(controller),
                      )
                    : const Icon(Icons.verified, color: AppColors.primary),
              ),
            );
          },
          optionsViewBuilder: (context, onSelected, options) {
            return Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.builder(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: options.length,
                    itemBuilder: (context, i) {
                      final h = options.elementAt(i);
                      return ListTile(
                        title: Text(h.hospitalName),
                        subtitle: Text(
                          [h.city, h.division]
                              .where((s) => s.trim().isNotEmpty)
                              .join(', '),
                        ),
                        onTap: () => onSelected(h),
                      );
                    },
                  ),
                ),
              ),
            );
          },
          onSelected: (h) {
            setState(() {
              _selectedHospital = h;
              _selectedHospitalId = h.id;
              _hospitalController.text = h.hospitalName;
              _lastHospitalResultCount = null;
              _hospitalLookupError = null;
            });
          },
        ),
        if (_hospitalLookupError != null) ...[
          const SizedBox(height: 6),
          Text(
            'Could not load registered hospitals. Deploy Firestore rules and try again.',
            style: GoogleFonts.lexend(
              fontSize: 12,
              color: AppColors.error,
            ),
          ),
        ] else if (_lastHospitalResultCount == 0) ...[
          const SizedBox(height: 6),
          Text(
            _lastHospitalQuery.isEmpty
                ? 'No registered hospitals found yet.'
                : 'No registered hospital found for "$_lastHospitalQuery".',
            style: GoogleFonts.lexend(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ] else ...[
          const SizedBox(height: 6),
          Text(
            'Tap the search icon to choose a registered hospital, or type to search.',
            style: GoogleFonts.lexend(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  String _deadlineForUrgency(String urgency) {
    if (urgency.startsWith('Critical')) return 'Next 6 hours';
    if (urgency.startsWith('High')) return 'Next 24 hours';
    return 'Within 48 hours';
  }
}

class _NominatimLocationField extends StatefulWidget {
  const _NominatimLocationField({required this.controller});
  final TextEditingController controller;

  @override
  State<_NominatimLocationField> createState() => _NominatimLocationFieldState();
}

class _NominatimLocationFieldState extends State<_NominatimLocationField> {
  List<Map<String, dynamic>> _suggestions = [];
  Timer? _debounce;
  bool _loading = false;
  bool _showSuggestions = false;

  Future<void> _search(String query) async {
    if (query.length < 3) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      // OpenStreetMap Nominatim — free, no API key required
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
        'q': '$query, Bangladesh',
        'format': 'json',
        'limit': '5',
        'addressdetails': '1',
      });
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'RoktoAI/1.0 (blood donation app Bangladesh)'},
      ).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List<dynamic>;
        setState(() {
          _suggestions = data
              .map((item) {
                final address = item['address'] as Map<String, dynamic>? ?? {};
                final displayName = item['display_name'] as String? ?? '';
                // Build a clean short label
                final parts = <String>[
                  if (address['road'] != null) address['road'] as String,
                  if (address['suburb'] != null) address['suburb'] as String,
                  if (address['city'] != null)
                    address['city'] as String
                  else if (address['town'] != null)
                    address['town'] as String,
                ];
                return <String, dynamic>{
                  'address': parts.isNotEmpty ? parts.join(', ') : displayName,
                  'area': address['suburb'] as String? ?? '',
                  'city': address['city'] as String? ??
                      address['town'] as String? ??
                      '',
                  'displayName': displayName,
                };
              })
              .take(5)
              .toList();
          _showSuggestions = _suggestions.isNotEmpty;
        });
      }
    } catch (_) {
      setState(() => _suggestions = []);
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Hospital Location',
            style: GoogleFonts.lexend(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        TextFormField(
          controller: widget.controller,
          validator: (value) =>
              (value == null || value.trim().isEmpty) ? 'Required' : null,
          onChanged: (value) {
            _debounce?.cancel();
            _debounce = Timer(
              const Duration(milliseconds: AppConfig.debounceMs),
              () => _search(value),
            );
          },
          decoration: InputDecoration(
            prefixIcon:
                const Icon(Icons.location_on, color: AppColors.onSurfaceVariant),
            suffixIcon: _loading
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.primary),
                    ),
                  )
                : null,
            hintText: 'Search location...',
            hintStyle: GoogleFonts.lexend(
                color: AppColors.onSurfaceVariant.withOpacity(0.5)),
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        if (_showSuggestions && _suggestions.isNotEmpty) ...[
          const SizedBox(height: 4),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _suggestions.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: AppColors.surfaceVariant),
              itemBuilder: (ctx, i) {
                final place = _suggestions[i];
                final address = place['address'] as String? ?? '';
                final area = place['area'] as String? ?? '';
                final city = place['city'] as String? ?? '';
                final subtitle = [area, city]
                    .where((s) => s.isNotEmpty)
                    .join(', ');
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.place,
                      color: AppColors.primary, size: 20),
                  title: Text(
                    address,
                    style: GoogleFonts.lexend(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurface,
                    ),
                  ),
                  subtitle: subtitle.isNotEmpty
                      ? Text(
                          subtitle,
                          style: GoogleFonts.lexend(
                            fontSize: 11,
                            color: AppColors.onSurfaceVariant,
                          ),
                        )
                      : null,
                  onTap: () {
                    widget.controller.text = address;
                    setState(() {
                      _suggestions = [];
                      _showSuggestions = false;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
