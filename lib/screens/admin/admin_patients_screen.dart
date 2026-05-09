import 'package:flutter/material.dart';

import '../../repositories/admin_repository.dart';
import 'admin_entity_list_screen.dart';

class AdminPatientsScreen extends StatelessWidget {
  const AdminPatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminEntityListScreen(
      title: 'Patients',
      collection: AdminCollection.patients,
      searchKeys: ['name', 'displayName', 'phone', 'bloodGroup', 'hospitalName'],
      primaryKey: 'name',
      secondaryKeys: ['displayName', 'phone', 'bloodGroup', 'hospitalName'],
      emptyMessage: 'No patients found',
      editableFields: [
        AdminEditableField(key: 'name', label: 'Name'),
        AdminEditableField(key: 'displayName', label: 'Display Name'),
        AdminEditableField(key: 'phone', label: 'Phone'),
        adminBloodGroupField,
        AdminEditableField(key: 'hospitalName', label: 'Hospital Name'),
        AdminEditableField(
          key: 'isThalassemiaPatient',
          label: 'Thalassemia Patient',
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
