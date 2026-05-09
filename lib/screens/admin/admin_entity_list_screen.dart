import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../config/app_config.dart';
import '../../providers/admin_provider.dart';
import '../../repositories/admin_repository.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page_app_bar.dart';

enum AdminFieldType { text, number, decimal, boolean, select, multiline }

class AdminEditableField {
  const AdminEditableField({
    required this.key,
    required this.label,
    this.type = AdminFieldType.text,
    this.options = const [],
  });

  final String key;
  final String label;
  final AdminFieldType type;
  final List<String> options;
}

class AdminEntityListScreen extends ConsumerStatefulWidget {
  const AdminEntityListScreen({
    super.key,
    required this.title,
    required this.collection,
    required this.searchKeys,
    required this.primaryKey,
    required this.secondaryKeys,
    required this.editableFields,
    required this.emptyMessage,
  });

  final String title;
  final AdminCollection collection;
  final List<String> searchKeys;
  final String primaryKey;
  final List<String> secondaryKeys;
  final List<AdminEditableField> editableFields;
  final String emptyMessage;

  @override
  ConsumerState<AdminEntityListScreen> createState() =>
      _AdminEntityListScreenState();
}

class _AdminEntityListScreenState
    extends ConsumerState<AdminEntityListScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isAdmin = ref.watch(adminSessionProvider);
    final documents = ref.watch(
      adminCollectionDocumentsProvider(widget.collection),
    );

    if (!isAdmin) {
      return const Scaffold(
        appBar: AppPageAppBar.back(title: 'Admin'),
        body: Center(child: Text('Admin login required')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageAppBar.back(title: widget.title),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search ${widget.title.toLowerCase()}',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: documents.when(
              data: (items) {
                final filtered = items.where(_matchesSearch).toList();
                if (filtered.isEmpty) {
                  return Center(child: Text(widget.emptyMessage));
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    return _AdminEntityTile(
                      document: filtered[index],
                      primary: _valueFor(
                        filtered[index],
                        widget.primaryKey,
                        fallback: filtered[index].id,
                      ),
                      secondaryLines: widget.secondaryKeys
                          .map((key) => _labelValue(key, filtered[index].data))
                          .where((line) => line.trim().isNotEmpty)
                          .toList(),
                      onEdit: () => _showEditDialog(filtered[index]),
                      onDelete: () => _confirmDelete(filtered[index]),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _AdminErrorView(
                message: 'Could not load ${widget.title.toLowerCase()}: $error',
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _matchesSearch(AdminDocument document) {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return true;
    return [
      document.id,
      ...widget.searchKeys.map((key) => _valueFor(document, key)),
    ].any((value) => value.toLowerCase().contains(query));
  }

  String _valueFor(
    AdminDocument document,
    String key, {
    String fallback = '',
  }) {
    return _displayValue(document.data[key]).ifEmpty(fallback);
  }

  String _labelValue(String key, Map<String, dynamic> data) {
    final value = _displayValue(data[key]);
    if (value.isEmpty) return '';
    return '${_humanize(key)}: $value';
  }

  Future<void> _showEditDialog(AdminDocument document) async {
    final updates = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _AdminEditDialog(
        title: 'Edit ${widget.title}',
        document: document,
        fields: widget.editableFields,
      ),
    );
    if (updates == null) return;

    final normalized = _normalizeUpdates(updates);
    try {
      await ref.read(adminRepositoryProvider).updateDocument(
            widget.collection,
            document.id,
            normalized,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record updated')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $error')),
      );
    }
  }

  Map<String, dynamic> _normalizeUpdates(Map<String, dynamic> updates) {
    if (widget.collection == AdminCollection.hospitals &&
        updates['hospitalName'] is String) {
      updates['hospitalNameLower'] =
          (updates['hospitalName'] as String).trim().toLowerCase();
    }
    return updates;
  }

  Future<void> _confirmDelete(AdminDocument document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete record?'),
        content: Text('This will delete ${document.id}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref
          .read(adminRepositoryProvider)
          .deleteDocument(widget.collection, document.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Record deleted')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $error')),
      );
    }
  }
}

class _AdminEntityTile extends StatelessWidget {
  const _AdminEntityTile({
    required this.document,
    required this.primary,
    required this.secondaryLines,
    required this.onEdit,
    required this.onDelete,
  });

  final AdminDocument document;
  final String primary;
  final List<String> secondaryLines;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primaryFixed,
            foregroundColor: AppColors.primary,
            child: Text(primary.trim().isEmpty ? '?' : primary[0].toUpperCase()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  primary.trim().isEmpty ? document.id : primary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                ...secondaryLines.take(3).map(
                      (line) => Text(
                        line,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.lexend(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: onDelete,
            color: AppColors.error,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _AdminEditDialog extends StatefulWidget {
  const _AdminEditDialog({
    required this.title,
    required this.document,
    required this.fields,
  });

  final String title;
  final AdminDocument document;
  final List<AdminEditableField> fields;

  @override
  State<_AdminEditDialog> createState() => _AdminEditDialogState();
}

class _AdminEditDialogState extends State<_AdminEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  late final Map<String, bool> _boolValues;
  late final Map<String, String?> _selectValues;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final field in widget.fields)
        if (!_usesValueControl(field))
          field.key: TextEditingController(
            text: _displayValue(widget.document.data[field.key]),
          ),
    };
    _boolValues = {
      for (final field in widget.fields)
        if (field.type == AdminFieldType.boolean)
          field.key: widget.document.data[field.key] == true,
    };
    _selectValues = {
      for (final field in widget.fields)
        if (field.type == AdminFieldType.select)
          field.key: field.options.contains(widget.document.data[field.key])
              ? widget.document.data[field.key] as String?
              : null,
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: widget.fields.map(_buildField).toList(),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_outlined),
          label: const Text('Save'),
        ),
      ],
    );
  }

  Widget _buildField(AdminEditableField field) {
    if (field.type == AdminFieldType.boolean) {
      return SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(field.label),
        value: _boolValues[field.key] ?? false,
        onChanged: (value) => setState(() => _boolValues[field.key] = value),
      );
    }

    if (field.type == AdminFieldType.select) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: DropdownButtonFormField<String>(
          value: _selectValues[field.key],
          decoration: InputDecoration(
            labelText: field.label,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          items: field.options
              .map(
                (option) => DropdownMenuItem(
                  value: option,
                  child: Text(option),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectValues[field.key] = value),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _controllers[field.key],
        maxLines: field.type == AdminFieldType.multiline ? 3 : 1,
        keyboardType: field.type == AdminFieldType.number ||
                field.type == AdminFieldType.decimal
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: field.label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        validator: (value) {
          final raw = value?.trim() ?? '';
          if (raw.isEmpty) return null;
          if (field.type == AdminFieldType.number &&
              int.tryParse(raw) == null) {
            return 'Enter a whole number';
          }
          if (field.type == AdminFieldType.decimal &&
              double.tryParse(raw) == null) {
            return 'Enter a number';
          }
          return null;
        },
      ),
    );
  }

  void _save() {
    if (_formKey.currentState?.validate() != true) return;

    final updates = <String, dynamic>{};
    for (final field in widget.fields) {
      switch (field.type) {
        case AdminFieldType.boolean:
          updates[field.key] = _boolValues[field.key] ?? false;
        case AdminFieldType.select:
          updates[field.key] = _selectValues[field.key];
        case AdminFieldType.number:
          final raw = _controllers[field.key]?.text.trim() ?? '';
          updates[field.key] = raw.isEmpty ? null : int.parse(raw);
        case AdminFieldType.decimal:
          final raw = _controllers[field.key]?.text.trim() ?? '';
          updates[field.key] = raw.isEmpty ? null : double.parse(raw);
        case AdminFieldType.text:
        case AdminFieldType.multiline:
          updates[field.key] = _controllers[field.key]?.text.trim() ?? '';
      }
    }
    Navigator.pop(context, updates);
  }

  bool _usesValueControl(AdminEditableField field) {
    return field.type == AdminFieldType.boolean ||
        field.type == AdminFieldType.select;
  }
}

class _AdminErrorView extends StatelessWidget {
  const _AdminErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.error),
        ),
      ),
    );
  }
}

String _displayValue(Object? value) {
  if (value == null) return '';
  if (value is Timestamp) return value.toDate().toLocal().toString();
  if (value is DateTime) return value.toLocal().toString();
  if (value is GeoPoint) {
    return '${value.latitude.toStringAsFixed(4)}, '
        '${value.longitude.toStringAsFixed(4)}';
  }
  if (value is Iterable) return value.map(_displayValue).join(', ');
  if (value is Map) return value.entries.map((e) => '${e.key}: ${e.value}').join(', ');
  return value.toString();
}

String _humanize(String key) {
  final spaced = key.replaceAllMapped(
    RegExp(r'([A-Z])'),
    (match) => ' ${match.group(1)}',
  );
  return spaced[0].toUpperCase() + spaced.substring(1);
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

const adminBloodGroupField = AdminEditableField(
  key: 'bloodGroup',
  label: 'Blood Group',
  type: AdminFieldType.select,
  options: AppConfig.bloodGroups,
);
