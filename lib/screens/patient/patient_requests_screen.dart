import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_config.dart';
import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/donor_home_app_bar.dart';

class PatientRequestsScreen extends ConsumerStatefulWidget {
  const PatientRequestsScreen({super.key});

  @override
  ConsumerState<PatientRequestsScreen> createState() => _PatientRequestsScreenState();
}

class _PatientRequestsScreenState extends ConsumerState<PatientRequestsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientController = TextEditingController();
  final _contactController = TextEditingController();
  final _unitsController = TextEditingController();
  final _hospitalController = TextEditingController();
  final _locationController = TextEditingController();
  final _notesController = TextEditingController();
  String? _selectedBloodGroup;
  String? _selectedUrgency;

  @override
  void dispose() {
    _patientController.dispose();
    _contactController.dispose();
    _unitsController.dispose();
    _hospitalController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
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
              // Header Section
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

              // Form Card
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
                      // Patient Details Section
                      _buildSectionHeader(Icons.person, 'Patient Details'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              label: 'Patient Name',
                              placeholder: 'Enter patient\'s full name',
                              controller: _patientController,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Contact Number',
                        placeholder: 'Enter contact number',
                        controller: _contactController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 32),

                      // Blood Requirements Section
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
                              onChanged: (val) => setState(() => _selectedBloodGroup = val),
                              validator: (value) => value == null ? 'Select blood group' : null,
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
                                final units = int.tryParse(value?.trim() ?? '');
                                if (units == null || units < 1) return 'Enter 1+';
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
                        onChanged: (val) => setState(() => _selectedUrgency = val),
                        validator: (value) => value == null ? 'Select urgency' : null,
                      ),
                      const SizedBox(height: 32),

                      // Location Details Section
                      _buildSectionHeader(Icons.local_hospital, 'Location Details'),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Hospital/Clinic Name',
                        placeholder: 'Enter hospital name',
                        controller: _hospitalController,
                      ),
                      const SizedBox(height: 16),
                      _buildLocationField(),
                      const SizedBox(height: 32),

                      // Additional Notes
                      _buildTextField(
                        label: 'Additional Notes (Optional)',
                        placeholder: 'Any specific requirements or instructions...',
                        controller: _notesController,
                        maxLines: 3,
                        validator: (_) => null,
                      ),
                      const SizedBox(height: 32),

                      // Submit Action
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
          validator: validator ?? (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: GoogleFonts.lexend(color: AppColors.onSurfaceVariant.withOpacity(0.5)),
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
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onChanged,
          validator: validator,
          icon: const Icon(Icons.arrow_drop_down, color: AppColors.onSurfaceVariant),
          decoration: InputDecoration(
            hintText: 'Select',
            hintStyle: GoogleFonts.lexend(color: AppColors.onSurfaceVariant.withOpacity(0.5)),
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
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationField() {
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
          controller: _locationController,
          validator: (value) => (value == null || value.trim().isEmpty) ? 'Required' : null,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.location_on, color: AppColors.onSurfaceVariant),
            suffixIcon: IconButton(
              icon: const Icon(Icons.my_location, color: AppColors.primary),
              onPressed: () {},
            ),
            hintText: 'Search location or use auto-detect',
            hintStyle: GoogleFonts.lexend(color: AppColors.onSurfaceVariant.withOpacity(0.5)),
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
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.check_circle, color: AppColors.tertiary, size: 16),
            const SizedBox(width: 4),
            Text(
              'Location verified',
              style: GoogleFonts.lexend(
                fontSize: 12,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _publishPatientRequest() {
    final nextId = 'REQ-${DateTime.now().millisecondsSinceEpoch}';
    final urgency = _selectedUrgency!;
    final request = WorkflowRequest(
      id: nextId,
      patientName: _patientController.text.trim(),
      bloodGroup: _selectedBloodGroup!,
      unitsNeeded: int.parse(_unitsController.text.trim()),
      urgency: urgency.split(' ').first,
      deadline: _deadlineForUrgency(urgency),
      ward: '${_hospitalController.text.trim()} - ${_locationController.text.trim()}',
      notes: _notesController.text.trim().isEmpty
          ? 'Contact: ${_contactController.text.trim()}'
          : '${_notesController.text.trim()} Contact: ${_contactController.text.trim()}',
    );
    ref.read(workflowProvider.notifier).publishRequest(request);
  }

  String _deadlineForUrgency(String urgency) {
    if (urgency.startsWith('Critical')) return 'Next 6 hours';
    if (urgency.startsWith('High')) return 'Next 24 hours';
    return 'Within 48 hours';
  }
}
