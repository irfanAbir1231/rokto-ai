import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import 'admin_entity_list_screen.dart';

class AdminHospitalsScreen extends StatelessWidget {
  const AdminHospitalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminEntityListScreen(
      title: 'Hospitals',
      collection: AdminCollection.hospitals,
      searchKeys: ['hospitalName', 'email', 'phone', 'city', 'division'],
      primaryKey: 'hospitalName',
      secondaryKeys: ['email', 'phone', 'city', 'verificationStatus'],
      emptyMessage: 'No hospitals found',
      editableFields: [
        AdminEditableField(key: 'hospitalName', label: 'Hospital Name'),
        AdminEditableField(key: 'email', label: 'Email'),
        AdminEditableField(key: 'phone', label: 'Phone'),
        AdminEditableField(key: 'address', label: 'Address'),
        AdminEditableField(key: 'city', label: 'City'),
        AdminEditableField(key: 'division', label: 'Division'),
        AdminEditableField(
          key: 'verificationStatus',
          label: 'Verification Status',
          type: AdminFieldType.select,
          options: ['pending', 'verified', 'rejected'],
        ),
      ],
    );
  }
}
