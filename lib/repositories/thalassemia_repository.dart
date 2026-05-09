import 'dart:convert';

import '../config/logger.dart';
import '../models/donor_commitment.dart';
import '../models/exceptions/app_exceptions.dart';
import '../models/recurring_request.dart';
import '../services/storage/app_storage_service.dart';
import 'base_repository.dart';

const int maxDonorsPerThalassemiaGroup = 5;
const String _requestsKey = 'thalassemia_requests';
const String _commitmentsKey = 'thalassemia_commitments';

class ThalassemiaRepository extends BaseRepository {
  ThalassemiaRepository({required this.storage});

  final AppStorageService storage;

  // ── Recurring Requests ───────────────────────────────────────────────────

  Future<List<RecurringRequest>> getRequests() async {
    return executeCall(() async {
      final raw = storage.getString(_requestsKey, defaultValue: '[]');
      final list = jsonDecode(raw ?? '[]') as List<dynamic>;
      return list
          .map((e) => RecurringRequest.fromJson(e as Map<String, dynamic>))
          .toList();
    }, operationName: 'getRequests');
  }

  Future<RecurringRequest> createRequest(RecurringRequest req) async {
    return executeCall(() async {
      final list = await getRequests();
      list.add(req);
      await storage.saveString(
        _requestsKey,
        jsonEncode(list.map((r) => r.toJson()).toList()),
      );
      AppLogger.info(
        'RecurringRequest created: ${req.id}',
        tag: 'ThalassemiaRepo',
      );
      return req;
    }, operationName: 'createRequest');
  }

  Future<RecurringRequest> getRequestById(String id) async {
    return executeCall(() async {
      final list = await getRequests();
      final req = list.where((r) => r.id == id).firstOrNull;
      if (req == null) {
        throw NotFoundException(message: 'Request $id not found');
      }
      return req;
    }, operationName: 'getRequestById');
  }

  Future<List<RecurringRequest>> getRequestsByPatient(String patientId) async {
    return executeCall(() async {
      final list = await getRequests();
      return list.where((r) => r.patientId == patientId).toList();
    }, operationName: 'getRequestsByPatient');
  }

  // ── Donor Commitments ────────────────────────────────────────────────────

  Future<List<DonorCommitment>> getCommitments() async {
    return executeCall(() async {
      final raw = storage.getString(_commitmentsKey, defaultValue: '[]');
      final list = jsonDecode(raw ?? '[]') as List<dynamic>;
      return list
          .map((e) => DonorCommitment.fromJson(e as Map<String, dynamic>))
          .toList();
    }, operationName: 'getCommitments');
  }

  Future<List<DonorCommitment>> getCommitmentsForRequest(
    String requestId,
  ) async {
    return executeCall(() async {
      final all = await getCommitments();
      return all.where((c) => c.requestId == requestId && c.isActive).toList();
    }, operationName: 'getCommitmentsForRequest');
  }

  Future<List<DonorCommitment>> getCommitmentsForDonor(String donorId) async {
    return executeCall(() async {
      final all = await getCommitments();
      return all.where((c) => c.donorId == donorId && c.isActive).toList();
    }, operationName: 'getCommitmentsForDonor');
  }

  Future<DonorCommitment> joinGroup(DonorCommitment commitment) async {
    return executeCall(() async {
      final active = await getCommitmentsForRequest(commitment.requestId);
      if (active.length >= maxDonorsPerThalassemiaGroup) {
        throw ValidationException(
          message: 'Group is full (max $maxDonorsPerThalassemiaGroup donors)',
        );
      }
      final already = active.any((c) => c.donorId == commitment.donorId);
      if (already) {
        throw ValidationException(message: 'Already joined this group');
      }

      final all = await getCommitments();
      final withSchedule = commitment.copyWith(
        assignedDate: _computeNextAssignedDate(active, commitment),
      );
      all.add(withSchedule);
      await _saveCommitments(all);
      AppLogger.info(
        'Donor ${commitment.donorId} joined group ${commitment.requestId}',
        tag: 'ThalassemiaRepo',
      );
      return withSchedule;
    }, operationName: 'joinGroup');
  }

  Future<void> leaveGroup(String donorId, String requestId) async {
    return executeCall(() async {
      final all = await getCommitments();
      final idx = all.indexWhere(
        (c) => c.donorId == donorId && c.requestId == requestId,
      );
      if (idx == -1) throw NotFoundException(message: 'Commitment not found');
      all[idx] = all[idx].copyWith(isActive: false);
      await _saveCommitments(all);
      AppLogger.info(
        'Donor $donorId left group $requestId',
        tag: 'ThalassemiaRepo',
      );
    }, operationName: 'leaveGroup');
  }

  // ── Rotation Scheduling ──────────────────────────────────────────────────

  /// Round-robin: assign the new donor the session slot after the last assigned donor.
  DateTime _computeNextAssignedDate(
    List<DonorCommitment> existingActive,
    DonorCommitment newDonor,
  ) {
    if (existingActive.isEmpty) {
      return DateTime.now().add(const Duration(days: 1));
    }

    final sorted = List.of(existingActive)
      ..sort(
        (a, b) => (a.assignedDate ?? DateTime(0)).compareTo(
          b.assignedDate ?? DateTime(0),
        ),
      );

    final lastDate = sorted.last.assignedDate ?? DateTime.now();
    return lastDate.add(const Duration(days: 1));
  }

  Future<List<Map<String, dynamic>>> getScheduleForRequest(
    String requestId,
  ) async {
    return executeCall(() async {
      final req = await getRequestById(requestId);
      final commitments = await getCommitmentsForRequest(requestId);
      if (commitments.isEmpty) return [];

      final sorted = List.of(commitments)
        ..sort(
          (a, b) => (a.assignedDate ?? DateTime(0)).compareTo(
            b.assignedDate ?? DateTime(0),
          ),
        );

      final schedule = <Map<String, dynamic>>[];
      var sessionDate = req.nextSessionDate ?? DateTime.now();

      final scheduleLength = sorted.length < maxDonorsPerThalassemiaGroup
          ? maxDonorsPerThalassemiaGroup
          : sorted.length;

      for (var i = 0; i < scheduleLength; i++) {
        final c = sorted[i % sorted.length];
        schedule.add({
          'donorId': c.donorId,
          'donorName': c.donorName,
          'sessionDate': sessionDate.toIso8601String(),
          'session': i + 1,
        });
        sessionDate = sessionDate.add(Duration(days: req.frequencyDays));
      }
      return schedule;
    }, operationName: 'getScheduleForRequest');
  }

  Future<void> _saveCommitments(List<DonorCommitment> list) async {
    await storage.saveString(
      _commitmentsKey,
      jsonEncode(list.map((c) => c.toJson()).toList()),
    );
  }
}
