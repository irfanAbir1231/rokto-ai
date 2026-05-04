import 'dart:convert';

import '../config/logger.dart';
import '../models/exceptions/app_exceptions.dart';
import '../services/storage/app_storage_service.dart';
import 'base_repository.dart';

class BloodRequestRepository extends BaseRepository {
  final AppStorageService storage;

  BloodRequestRepository({required this.storage});

  Future<List<Map<String, dynamic>>> getBloodRequests() async {
    return executeCall(() async {
      final stored = storage.getString('blood_requests', defaultValue: '[]');
      final requests = jsonDecode(stored ?? '[]') as List<dynamic>;
      return List<Map<String, dynamic>>.from(requests);
    }, operationName: 'getBloodRequests');
  }

  Future<Map<String, dynamic>> getBloodRequestById(String requestId) async {
    return executeCall(() async {
      final requests = await getBloodRequests();
      try {
        return requests.firstWhere((req) => req['id'] == requestId);
      } catch (e) {
        throw NotFoundException(
          message: 'Blood request not found',
          originalError: e,
        );
      }
    }, operationName: 'getBloodRequestById');
  }

  Future<void> createBloodRequest(Map<String, dynamic> request) async {
    return executeCall(() async {
      // Save to storage for now
      final stored = storage.getString('blood_requests', defaultValue: '[]');
      final List<dynamic> requests = jsonDecode(stored ?? '[]');
      requests.add(request);
      await storage.saveString('blood_requests', jsonEncode(requests));
      AppLogger.info(
        'Blood request created: ${request['id']}',
        tag: 'Repository',
      );
    }, operationName: 'createBloodRequest');
  }

  Future<void> updateBloodRequest(
    String requestId,
    Map<String, dynamic> updates,
  ) async {
    return executeCall(() async {
      final stored = storage.getString('blood_requests', defaultValue: '[]');
      if (stored == null) {
        throw NotFoundException(message: 'Blood requests not found');
      }
      final List<dynamic> requests = jsonDecode(stored);
      final index = requests.indexWhere((req) => req['id'] == requestId);
      if (index == -1) {
        throw NotFoundException(message: 'Blood request not found');
      }
      requests[index] = {...requests[index], ...updates};
      await storage.saveString('blood_requests', jsonEncode(requests));
      AppLogger.info('Blood request updated: $requestId', tag: 'Repository');
    }, operationName: 'updateBloodRequest');
  }

  Future<void> deleteBloodRequest(String requestId) async {
    return executeCall(() async {
      final stored = storage.getString('blood_requests', defaultValue: '[]');
      if (stored == null) {
        throw NotFoundException(message: 'Blood requests not found');
      }
      final List<dynamic> requests = jsonDecode(stored);
      requests.removeWhere((req) => req['id'] == requestId);
      await storage.saveString('blood_requests', jsonEncode(requests));
      AppLogger.info('Blood request deleted: $requestId', tag: 'Repository');
    }, operationName: 'deleteBloodRequest');
  }
}
