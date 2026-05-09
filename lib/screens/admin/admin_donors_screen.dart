import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import 'admin_entity_list_screen.dart';

class AdminDonorsScreen extends StatelessWidget {
  const AdminDonorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminEntityListScreen(
      title: 'Donors',
      collection: AdminCollection.donors,
      searchKeys: ['name', 'phone', 'bloodGroup', 'location'],
      primaryKey: 'name',
      secondaryKeys: ['phone', 'bloodGroup', 'location', 'availabilityStatus'],
      emptyMessage: 'No donors found',
      editableFields: [
        AdminEditableField(key: 'name', label: 'Name'),
        AdminEditableField(key: 'phone', label: 'Phone'),
        adminBloodGroupField,
        AdminEditableField(key: 'location', label: 'Location'),
        AdminEditableField(
          key: 'age',
          label: 'Age',
          type: AdminFieldType.number,
        ),
        AdminEditableField(
          key: 'availabilityStatus',
          label: 'Availability',
          type: AdminFieldType.select,
          options: ['available', 'unavailable'],
        ),
        AdminEditableField(
          key: 'totalDonations',
          label: 'Total Donations',
          type: AdminFieldType.number,
        ),
        AdminEditableField(
          key: 'medicalNotes',
          label: 'Medical Notes',
          type: AdminFieldType.multiline,
        ),
      ],
    );
  }
}
