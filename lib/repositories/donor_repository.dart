import 'dart:convert';

import '../config/logger.dart';
import '../models/exceptions/app_exceptions.dart';
import '../services/storage/app_storage_service.dart';
import 'base_repository.dart';

class DonorRepository extends BaseRepository {
  final AppStorageService storage;

  DonorRepository({required this.storage});

  Future<Map<String, dynamic>> getDonorProfile(String donorId) async {
    return executeCall(() async {
      final profile = await getStoredDonorProfile();
      if (profile == null) {
        throw NotFoundException(message: 'Donor profile not found');
      }
      return profile;
    }, operationName: 'getDonorProfile');
  }

  Future<void> registerDonor(Map<String, dynamic> donor) async {
    return executeCall(() async {
      // Validate donor data
      if (donor['name'] == null || donor['name'].toString().isEmpty) {
        throw ValidationException(message: 'Donor name is required');
      }
      if (donor['phone'] == null || donor['phone'].toString().isEmpty) {
        throw ValidationException(message: 'Donor phone is required');
      }
      if (donor['bloodGroup'] == null ||
          donor['bloodGroup'].toString().isEmpty) {
        throw ValidationException(message: 'Blood group is required');
      }

      // Save to storage
      await storage.saveString('donor_profile', jsonEncode(donor));
      AppLogger.info('Donor registered successfully', tag: 'Repository');
    }, operationName: 'registerDonor');
  }

  Future<void> updateDonorProfile(Map<String, dynamic> donor) async {
    return executeCall(() async {
      await storage.saveString('donor_profile', jsonEncode(donor));
      AppLogger.info('Donor profile updated', tag: 'Repository');
    }, operationName: 'updateDonorProfile');
  }

  Future<Map<String, dynamic>?> getStoredDonorProfile() async {
    return executeCall(() async {
      final stored = storage.getString('donor_profile');
      if (stored == null) return null;
      return jsonDecode(stored) as Map<String, dynamic>;
    }, operationName: 'getStoredDonorProfile');
  }

  Future<void> updateDonorAvailability(bool available) async {
    return executeCall(() async {
      final profile = await getStoredDonorProfile();
      if (profile == null) {
        throw NotFoundException(message: 'Donor profile not found');
      }
      profile['available'] = available;
      await updateDonorProfile(profile);
      AppLogger.info(
        'Donor availability updated: $available',
        tag: 'Repository',
      );
    }, operationName: 'updateDonorAvailability');
  }

  Future<List<Map<String, dynamic>>> searchDonors({
    String? bloodGroup,
    String? location,
    double? maxDistanceKm,
  }) async {
    return executeCall(() async {
      final profile = await getStoredDonorProfile();
      if (profile == null) return [];

      if (bloodGroup != null && profile['bloodGroup'] != bloodGroup) {
        return [];
      }

      return [profile];
    }, operationName: 'searchDonors');
  }
}
