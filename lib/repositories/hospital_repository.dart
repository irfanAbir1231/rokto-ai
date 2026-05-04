import 'dart:convert';

import '../config/logger.dart';
import '../models/exceptions/app_exceptions.dart';
import '../services/storage/app_storage_service.dart';
import 'base_repository.dart';

class HospitalRepository extends BaseRepository {
  final AppStorageService storage;

  HospitalRepository({required this.storage});

  Future<Map<String, dynamic>> getHospitalProfile(String hospitalId) async {
    return executeCall(() async {
      final profile = await getStoredHospitalProfile();
      if (profile == null) {
        throw NotFoundException(message: 'Hospital profile not found');
      }
      return profile;
    }, operationName: 'getHospitalProfile');
  }

  Future<void> updateHospitalProfile(Map<String, dynamic> profile) async {
    return executeCall(() async {
      // Validate hospital profile
      if (profile['name'] == null || profile['name'].toString().isEmpty) {
        throw ValidationException(message: 'Hospital name is required');
      }

      await storage.saveString('hospital_profile', jsonEncode(profile));
      AppLogger.info('Hospital profile updated', tag: 'Repository');
    }, operationName: 'updateHospitalProfile');
  }

  Future<Map<String, dynamic>?> getStoredHospitalProfile() async {
    return executeCall(() async {
      final stored = storage.getString('hospital_profile');
      if (stored == null) return null;
      return jsonDecode(stored) as Map<String, dynamic>;
    }, operationName: 'getStoredHospitalProfile');
  }

  Future<Map<String, int>> getInventory() async {
    return executeCall(() async {
      final stored = storage.getString(
        'hospital_inventory',
        defaultValue: '[]',
      );
      final inventory = jsonDecode(stored ?? '[]') as List<dynamic>;
      final result = <String, int>{};
      for (var item in inventory) {
        result[item['bloodGroup']] = item['units'] as int;
      }
      return result;
    }, operationName: 'getInventory');
  }

  Future<List<Map<String, dynamic>>> getInventoryDetails() async {
    return executeCall(() async {
      final stored = storage.getString(
        'hospital_inventory',
        defaultValue: '[]',
      );
      final inventory = jsonDecode(stored ?? '[]') as List<dynamic>;
      return List<Map<String, dynamic>>.from(inventory);
    }, operationName: 'getInventoryDetails');
  }

  Future<void> updateInventoryMovement(Map<String, dynamic> movement) async {
    return executeCall(() async {
      final stored = storage.getString(
        'inventory_movements',
        defaultValue: '[]',
      );
      final List<dynamic> movements = jsonDecode(stored ?? '[]');
      movements.add(movement);
      await storage.saveString('inventory_movements', jsonEncode(movements));
      AppLogger.info('Inventory movement recorded', tag: 'Repository');
    }, operationName: 'updateInventoryMovement');
  }

  Future<List<Map<String, dynamic>>> getStaff() async {
    return executeCall(() async {
      final stored = storage.getString('staff_members', defaultValue: '[]');
      final staff = jsonDecode(stored ?? '[]') as List<dynamic>;
      return List<Map<String, dynamic>>.from(staff);
    }, operationName: 'getStaff');
  }

  Future<void> addStaffMember(Map<String, dynamic> staffMember) async {
    return executeCall(() async {
      final stored = storage.getString('staff_members', defaultValue: '[]');
      final List<dynamic> staff = jsonDecode(stored ?? '[]');
      staff.add(staffMember);
      await storage.saveString('staff_members', jsonEncode(staff));
      AppLogger.info('Staff member added', tag: 'Repository');
    }, operationName: 'addStaffMember');
  }

  Future<void> updateStaffMember(
    String memberName,
    Map<String, dynamic> updates,
  ) async {
    return executeCall(() async {
      final stored = storage.getString('staff_members', defaultValue: '[]');
      final List<dynamic> staff = jsonDecode(stored ?? '[]');
      final index = staff.indexWhere((member) => member['name'] == memberName);
      if (index == -1) {
        throw NotFoundException(message: 'Staff member not found');
      }
      staff[index] = {...staff[index], ...updates};
      await storage.saveString('staff_members', jsonEncode(staff));
      AppLogger.info('Staff member updated', tag: 'Repository');
    }, operationName: 'updateStaffMember');
  }
}
