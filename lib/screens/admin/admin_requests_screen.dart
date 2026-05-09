import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import 'admin_entity_list_screen.dart';

class AdminRequestsScreen extends StatelessWidget {
  const AdminRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminEntityListScreen(
      title: 'Requests',
      collection: AdminCollection.requests,
      searchKeys: ['patientName', 'bloodGroup', 'urgency', 'ward', 'hospitalName'],
      primaryKey: 'patientName',
      secondaryKeys: ['bloodGroup', 'unitsNeeded', 'urgency', 'progress'],
      emptyMessage: 'No blood requests found',
      editableFields: [
        AdminEditableField(key: 'patientName', label: 'Patient Name'),
        adminBloodGroupField,
        AdminEditableField(
          key: 'unitsNeeded',
          label: 'Units Needed',
          type: AdminFieldType.number,
        ),
        AdminEditableField(
          key: 'unitsSecured',
          label: 'Units Secured',
          type: AdminFieldType.number,
        ),
        AdminEditableField(
          key: 'urgency',
          label: 'Urgency',
          type: AdminFieldType.select,
          options: ['low', 'normal', 'urgent', 'critical'],
        ),
        AdminEditableField(key: 'deadline', label: 'Deadline'),
        AdminEditableField(key: 'ward', label: 'Ward'),
        AdminEditableField(key: 'hospitalName', label: 'Hospital Name'),
        AdminEditableField(
          key: 'progress',
          label: 'Progress',
          type: AdminFieldType.select,
          options: [
            'draft',
            'published',
            'donorAccepted',
            'appointmentScheduled',
            'unitCollected',
            'completed',
          ],
        ),
        AdminEditableField(
          key: 'isPublic',
          label: 'Public Request',
          type: AdminFieldType.boolean,
        ),
        AdminEditableField(
          key: 'notes',
          label: 'Notes',
          type: AdminFieldType.multiline,
        ),
      ],
    );
  }
}
