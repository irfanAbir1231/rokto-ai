import 'dart:convert';

import '../config/logger.dart';
import '../models/exceptions/app_exceptions.dart';
import '../services/storage/app_storage_service.dart';
import 'base_repository.dart';

class DonationRepository extends BaseRepository {
  final AppStorageService storage;

  DonationRepository({required this.storage});

  Future<List<Map<String, dynamic>>> getDonationHistory() async {
    return executeCall(() async {
      final stored = storage.getString('custom_donations', defaultValue: '[]');
      final donations = jsonDecode(stored ?? '[]') as List<dynamic>;
      return List<Map<String, dynamic>>.from(donations);
    }, operationName: 'getDonationHistory');
  }

  Future<void> recordDonation(Map<String, dynamic> donation) async {
    return executeCall(() async {
      // Validate donation data
      if (donation['hospital'] == null ||
          donation['hospital'].toString().isEmpty) {
        throw ValidationException(message: 'Hospital name is required');
      }
      if (donation['date'] == null || donation['date'].toString().isEmpty) {
        throw ValidationException(message: 'Donation date is required');
      }

      final stored = storage.getString('custom_donations', defaultValue: '[]');
      final List<dynamic> donations = jsonDecode(stored ?? '[]');
      donations.add({
        ...donation,
        'timestamp': DateTime.now().toIso8601String(),
      });
      await storage.saveString('custom_donations', jsonEncode(donations));
      AppLogger.info('Donation recorded', tag: 'Repository');
    }, operationName: 'recordDonation');
  }

  Future<List<Map<String, dynamic>>> getFilteredDonationHistory({
    String? bloodGroup,
    String? hospital,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    return executeCall(() async {
      var history = await getDonationHistory();

      if (bloodGroup != null) {
        history = history.where((d) => d['bloodGroup'] == bloodGroup).toList();
      }

      if (hospital != null) {
        history = history
            .where(
              (d) => d['hospital'].toString().toLowerCase().contains(
                hospital.toLowerCase(),
              ),
            )
            .toList();
      }

      return history;
    }, operationName: 'getFilteredDonationHistory');
  }

  Future<Map<String, dynamic>> getDonationStats() async {
    return executeCall(() async {
      final history = await getDonationHistory();

      return {
        'totalDonations': history.length,
        'lastDonationDate': history.isNotEmpty
            ? history.first['date']
            : 'Never',
        'bloodBanksVisited': <String>{
          ...history.map((d) => d['hospital'] as String),
        }.length,
      };
    }, operationName: 'getDonationStats');
  }
}
