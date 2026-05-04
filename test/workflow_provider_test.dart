import 'package:blooddonation/providers/notification_provider.dart';
import 'package:blooddonation/providers/repository_providers.dart';
import 'package:blooddonation/providers/user_provider.dart';
import 'package:blooddonation/providers/workflow_provider.dart';
import 'package:blooddonation/services/storage/app_storage_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('patient-created requests are stored and restored', () async {
    final storage = MemoryStorageService();
    await storage.init();

    final request = WorkflowRequest(
      id: 'REQ-LOCAL',
      patientName: 'Local Patient',
      bloodGroup: 'B+',
      unitsNeeded: 2,
      urgency: 'High',
      deadline: 'Next 24 hours',
      ward: 'Test Hospital - Ward 2',
      notes: 'Contact: +880 1000-000000',
    );

    final firstContainer = _containerWithStorage(storage);
    addTearDown(firstContainer.dispose);

    firstContainer.read(workflowProvider.notifier).publishRequest(request);
    await _letStorageFinish();

    final secondContainer = _containerWithStorage(storage);
    addTearDown(secondContainer.dispose);
    await _waitForHydration(secondContainer);

    final restored = secondContainer.read(workflowProvider).activeRequest;
    expect(restored.id, 'REQ-LOCAL');
    expect(restored.patientName, 'Local Patient');
    expect(restored.bloodGroup, 'B+');
    expect(restored.unitsNeeded, 2);
  });

  test('workflow transitions create role-targeted notifications', () async {
    final storage = MemoryStorageService();
    await storage.init();

    final container = _containerWithStorage(storage);
    addTearDown(container.dispose);

    container
        .read(workflowProvider.notifier)
        .publishRequest(
          WorkflowRequest(
            id: 'REQ-NOTIFY',
            patientName: 'Notify Patient',
            bloodGroup: 'O+',
            unitsNeeded: 1,
            urgency: 'Critical',
            deadline: 'Next 6 hours',
            ward: 'Emergency Ward',
            notes: 'Contact: +880 1000-000001',
          ),
        );

    expect(container.read(unreadNotificationCountProvider(UserRole.donor)), 1);
    expect(
      container.read(unreadNotificationCountProvider(UserRole.hospital)),
      1,
    );
    expect(
      container.read(unreadNotificationCountProvider(UserRole.patient)),
      0,
    );

    container.read(notificationProvider.notifier).markAllRead(UserRole.donor);

    expect(container.read(unreadNotificationCountProvider(UserRole.donor)), 0);
    expect(
      container.read(unreadNotificationCountProvider(UserRole.hospital)),
      1,
    );
  });
}

ProviderContainer _containerWithStorage(AppStorageService storage) {
  return ProviderContainer(
    overrides: [appStorageProvider.overrideWithValue(storage)],
  );
}

class MemoryStorageService implements AppStorageService {
  final Map<String, Object> _values = {};
  bool _initialized = false;

  @override
  Future<void> init() async {
    _initialized = true;
  }

  @override
  Future<void> saveString(String key, String value) async {
    _ensureInitialized();
    _values[key] = value;
  }

  @override
  Future<void> saveInt(String key, int value) async {
    _ensureInitialized();
    _values[key] = value;
  }

  @override
  Future<void> saveBool(String key, bool value) async {
    _ensureInitialized();
    _values[key] = value;
  }

  @override
  Future<void> saveDouble(String key, double value) async {
    _ensureInitialized();
    _values[key] = value;
  }

  @override
  String? getString(String key, {String? defaultValue}) {
    _ensureInitialized();
    final value = _values[key];
    return value is String ? value : defaultValue;
  }

  @override
  int? getInt(String key, {int? defaultValue}) {
    _ensureInitialized();
    final value = _values[key];
    return value is int ? value : defaultValue;
  }

  @override
  bool? getBool(String key, {bool? defaultValue}) {
    _ensureInitialized();
    final value = _values[key];
    return value is bool ? value : defaultValue;
  }

  @override
  double? getDouble(String key, {double? defaultValue}) {
    _ensureInitialized();
    final value = _values[key];
    return value is double ? value : defaultValue;
  }

  @override
  Future<void> remove(String key) async {
    _ensureInitialized();
    _values.remove(key);
  }

  @override
  Future<void> clear() async {
    _ensureInitialized();
    _values.clear();
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw StateError('MemoryStorageService is not initialized');
    }
  }
}

Future<void> _letStorageFinish() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

Future<void> _waitForHydration(ProviderContainer container) async {
  for (var attempt = 0; attempt < 10; attempt++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    if (container.read(workflowProvider).activeRequestId == 'REQ-LOCAL') return;
  }
}
