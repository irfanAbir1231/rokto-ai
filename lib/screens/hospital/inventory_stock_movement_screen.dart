import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/workflow_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/process_page_components.dart';

class HospitalInventoryMovementScreen extends ConsumerStatefulWidget {
  const HospitalInventoryMovementScreen({super.key});

  @override
  ConsumerState<HospitalInventoryMovementScreen> createState() => _HospitalInventoryMovementScreenState();
}

class _HospitalInventoryMovementScreenState extends ConsumerState<HospitalInventoryMovementScreen> {
  final _unitsController = TextEditingController(text: '1');
  final _reasonController = TextEditingController(text: 'Manual stock adjustment');
  String _bloodGroup = 'O+';
  String _type = 'Collected from donor';

  @override
  void dispose() {
    _unitsController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workflow = ref.watch(workflowProvider);
    return ProcessScaffold(
      title: 'Stock Movement',
      subtitle: 'Inventory update',
      icon: Icons.move_down,
      children: [
        _Picker(
          label: 'Blood group',
          value: _bloodGroup,
          values: const ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'],
          onChanged: (value) => setState(() => _bloodGroup = value),
        ),
        _Picker(
          label: 'Movement type',
          value: _type,
          values: const ['Collected from donor', 'Issued to patient', 'Discarded', 'Manual correction'],
          onChanged: (value) => setState(() => _type = value),
        ),
        _TextInput(label: 'Units', controller: _unitsController, keyboardType: TextInputType.number),
        _TextInput(label: 'Reason', controller: _reasonController),
        ProcessInfoCard(
          title: 'Current stock',
          children: workflow.inventory.entries
              .map((entry) => ProcessMetricRow(label: entry.key, value: '${entry.value} units'))
              .toList(),
        ),
        const SizedBox(height: 16),
        ProcessInfoCard(
          title: 'Recent movements',
          children: workflow.inventoryMovements.isEmpty
              ? const [ProcessMetricRow(label: 'None', value: 'No stock movement recorded yet')]
              : workflow.inventoryMovements
                  .take(4)
                  .map((movement) => ProcessMetricRow(
                        label: movement.bloodGroup,
                        value: '${movement.type}: ${movement.units > 0 ? '+' : ''}${movement.units} (${movement.linkedRequestId})',
                      ))
                  .toList(),
        ),
      ],
      bottomAction: ProcessBottomAction(
        label: 'Save Movement',
        icon: Icons.save,
        onPressed: _saveMovement,
      ),
    );
  }

  void _saveMovement() {
    final units = int.tryParse(_unitsController.text.trim()) ?? 0;
    if (units == 0) return;
    final signedUnits = _type == 'Issued to patient' || _type == 'Discarded' ? -units.abs() : units.abs();
    ref.read(workflowProvider.notifier).addInventoryMovement(
          InventoryMovement(
            bloodGroup: _bloodGroup,
            type: _type,
            units: signedUnits,
            reason: _reasonController.text.trim(),
            linkedRequestId: ref.read(workflowProvider).activeRequestId,
          ),
        );
  }
}

class _TextInput extends StatelessWidget {
  const _TextInput({required this.label, required this.controller, this.keyboardType});

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.surfaceContainerLowest,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

class _Picker extends StatelessWidget {
  const _Picker({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
  });

  final String label;
  final String value;
  final List<String> values;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: value,
        items: values.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.surfaceContainerLowest,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
