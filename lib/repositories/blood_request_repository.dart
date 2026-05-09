import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/logger.dart';
import '../models/exceptions/app_exceptions.dart';
import '../providers/workflow_provider.dart';
import '../services/storage/app_storage_service.dart';
import 'base_repository.dart';

class BloodRequestRepository extends BaseRepository {
  final AppStorageService storage;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  BloodRequestRepository({
    required this.storage,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('blood_requests');

  Stream<List<WorkflowRequest>> watchByHospital(String hospitalId) {
    return _col
        .where('hospitalId', isEqualTo: hospitalId)
        .snapshots()
        .map(_mapDocsSorted);
  }

  Stream<List<WorkflowRequest>> watchForPatient(String? hospitalId) {
    Query<Map<String, dynamic>> q = _col;
    if (hospitalId == null || hospitalId.isEmpty) {
      q = q.where('isPublic', isEqualTo: true);
    } else {
      q = q.where('hospitalId', isEqualTo: hospitalId);
    }
    return q.snapshots().map(_mapDocsSorted);
  }

  Future<List<WorkflowRequest>> getBloodRequests() async {
    return executeCall(() async {
      final snap = await _col
          .orderBy('createdAt', descending: true)
          .limit(100)
          .get();
      return _mapDocs(snap);
    }, operationName: 'getBloodRequests');
  }

  Future<WorkflowRequest> getBloodRequestById(String requestId) async {
    return executeCall(() async {
      final snap = await _col.doc(requestId).get();
      if (!snap.exists) {
        throw NotFoundException(message: 'Blood request not found');
      }
      return WorkflowRequest.fromJson(_normalize(snap.id, snap.data() ?? {}));
    }, operationName: 'getBloodRequestById');
  }

  Future<void> createBloodRequest(WorkflowRequest request) async {
    return executeCall(() async {
      final user = _auth.currentUser;
      final data = <String, dynamic>{
        ...request.toJson(),
        'createdBy': request.createdBy ?? user?.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _col.doc(request.id).set(data, SetOptions(merge: true));
      AppLogger.info('Blood request created: ${request.id}', tag: 'Repository');
    }, operationName: 'createBloodRequest');
  }

  Future<void> updateBloodRequest(
    String requestId,
    Map<String, dynamic> updates,
  ) async {
    return executeCall(() async {
      await _col.doc(requestId).set(
        {...updates, 'updatedAt': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
      AppLogger.info('Blood request updated: $requestId', tag: 'Repository');
    }, operationName: 'updateBloodRequest');
  }

  Future<void> deleteBloodRequest(String requestId) async {
    return executeCall(() async {
      await _col.doc(requestId).delete();
      AppLogger.info('Blood request deleted: $requestId', tag: 'Repository');
    }, operationName: 'deleteBloodRequest');
  }

  List<WorkflowRequest> _mapDocs(QuerySnapshot<Map<String, dynamic>> snap) {
    return snap.docs
        .map((d) => WorkflowRequest.fromJson(_normalize(d.id, d.data())))
        .toList();
  }

  List<WorkflowRequest> _mapDocsSorted(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) {
    final docs = [...snap.docs]..sort((a, b) {
        final aTime = _millis(a.data()['createdAt']);
        final bTime = _millis(b.data()['createdAt']);
        return bTime.compareTo(aTime);
      });
    return docs
        .map((d) => WorkflowRequest.fromJson(_normalize(d.id, d.data())))
        .toList();
  }

  int _millis(Object? raw) {
    if (raw is Timestamp) return raw.millisecondsSinceEpoch;
    if (raw is DateTime) return raw.millisecondsSinceEpoch;
    if (raw is String) return DateTime.tryParse(raw)?.millisecondsSinceEpoch ?? 0;
    return 0;
  }

  Map<String, dynamic> _normalize(String id, Map<String, dynamic> data) {
    int intValue(Object? raw) {
      if (raw is int) return raw;
      if (raw is num) return raw.toInt();
      if (raw is String) return int.tryParse(raw) ?? 0;
      return 0;
    }

    return {
      ...data,
      'id': data['id'] ?? id,
      'patientName': data['patientName'] ?? '',
      'bloodGroup': data['bloodGroup'] ?? '',
      'unitsNeeded': intValue(data['unitsNeeded']),
      'urgency': data['urgency'] ?? '',
      'deadline': data['deadline'] ?? '',
      'ward': data['ward'] ?? '',
      'notes': data['notes'] ?? '',
      'unitsSecured': intValue(data['unitsSecured']),
    };
  }
}
