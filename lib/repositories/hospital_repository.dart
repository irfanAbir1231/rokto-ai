import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../config/logger.dart';
import '../models/exceptions/app_exceptions.dart';
import '../models/hospital_profile.dart';
import '../services/storage/app_storage_service.dart';
import 'base_repository.dart';

class HospitalRepository extends BaseRepository {
  final AppStorageService storage;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  HospitalRepository({
    required this.storage,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _hospitals =>
      _firestore.collection('hospital_profiles');

  DocumentReference<Map<String, dynamic>> _inventoryDoc(String hospitalId) =>
      _hospitals.doc(hospitalId).collection('inventory').doc('stock');

  CollectionReference<Map<String, dynamic>> _movementCol(String hospitalId) =>
      _hospitals.doc(hospitalId).collection('inventory_movements');

  String _currentHospitalId([String? hospitalId]) {
    final id = hospitalId ?? _auth.currentUser?.uid;
    if (id == null || id.isEmpty) {
      throw ValidationException(message: 'Hospital user is not signed in');
    }
    return id;
  }

  /// Prefix-search hospitals by name. Case-insensitive via `hospitalNameLower`
  /// when present; falls back to client filter on top-N fetch.
  Future<List<HospitalProfile>> searchByName(
    String query, {
    int limit = 8,
  }) async {
    return executeCall(() async {
      final q = query.trim();
      if (q.isEmpty) return listHospitals(limit: limit);
      final lower = q.toLowerCase();
      // ignore: unused_local_variable
      final end = '$lower';
      try {
        final snap = await _hospitals
            .orderBy('hospitalNameLower')
            .startAt([lower])
            .endAt(['$lower\uf8ff'])
            .limit(limit)
            .get();
        if (snap.docs.isNotEmpty) {
          return snap.docs
              .map((d) => HospitalProfile.fromMap(d.id, d.data()))
              .toList();
        }
      } catch (_) {
        // fall through to client filter
      }
      final fallback = await _hospitals.limit(50).get();
      return fallback.docs
          .map((d) => HospitalProfile.fromMap(d.id, d.data()))
          .where((h) => h.hospitalName.toLowerCase().contains(lower))
          .take(limit)
          .toList();
    }, operationName: 'searchByName');
  }

  Future<List<HospitalProfile>> listHospitals({int limit = 12}) async {
    return executeCall(() async {
      try {
        final snap = await _hospitals
            .orderBy('hospitalNameLower')
            .limit(limit)
            .get();
        if (snap.docs.isNotEmpty) {
          return snap.docs
              .map((d) => HospitalProfile.fromMap(d.id, d.data()))
              .toList();
        }
      } catch (_) {
        // Fall through to a plain fetch for older hospital docs.
      }
      final fallback = await _hospitals.limit(limit).get();
      final hospitals = fallback.docs
          .map((d) => HospitalProfile.fromMap(d.id, d.data()))
          .toList();
      hospitals.sort(
        (a, b) => a.hospitalName.toLowerCase().compareTo(
              b.hospitalName.toLowerCase(),
            ),
      );
      return hospitals;
    }, operationName: 'listHospitals');
  }

  /// Read hospital profile by id from Firestore. Falls back to local cache.
  Future<HospitalProfile> getHospitalProfile(String hospitalId) async {
    return executeCall(() async {
      final snap = await _hospitals.doc(hospitalId).get();
      if (snap.exists) {
        return HospitalProfile.fromMap(snap.id, snap.data() ?? {});
      }
      final cached = await getStoredHospitalProfile();
      if (cached == null) {
        throw NotFoundException(message: 'Hospital profile not found');
      }
      return HospitalProfile.fromMap(cached['id'] as String? ?? hospitalId, cached);
    }, operationName: 'getHospitalProfile');
  }

  /// Update existing hospital profile in Firestore.
  /// Caller must already own the doc (rules enforce uid match).
  Future<HospitalProfile> updateHospitalProfile(HospitalProfile profile) async {
    return executeCall(() async {
      if (!profile.isComplete) {
        throw ValidationException(
          message: 'All required hospital fields must be provided',
        );
      }
      await _hospitals.doc(profile.id).set(
            profile.toFirestore(),
            SetOptions(merge: true),
          );
      await storage.saveString(
        'hospital_profile',
        jsonEncode(_toCacheMap(profile)),
      );
      AppLogger.info('Hospital profile updated: ${profile.id}', tag: 'Repository');
      return profile;
    }, operationName: 'updateHospitalProfile');
  }

  /// Register a hospital for the current authenticated user.
  /// Doc id == auth uid so [hospitalProfileFirestoreProvider] can read it back.
  /// Persisted to: `hospital_profiles/{uid}`.
  Future<HospitalProfile> registerHospital({
    required String hospitalName,
    required String email,
    required String phone,
    required String address,
    required String city,
    required String division,
    String? profileImage,
    GeoPointLite? location,
  }) async {
    return executeCall(() async {
      final user = _auth.currentUser;
      if (user == null) {
        throw ValidationException(
          message: 'You must be signed in to register a hospital',
        );
      }
      final profile = HospitalProfile(
        id: user.uid,
        hospitalName: hospitalName,
        email: email,
        phone: phone,
        address: address,
        city: city,
        division: division,
        profileImage: profileImage,
        location: location,
      );
      if (!profile.isComplete) {
        throw ValidationException(
          message: 'All required hospital fields must be provided',
        );
      }
      await _hospitals.doc(profile.id).set(
            profile.toFirestore(isCreate: true),
            SetOptions(merge: true),
          );
      await storage.saveString(
        'hospital_profile',
        jsonEncode(_toCacheMap(profile)),
      );
      AppLogger.info('Hospital registered: ${profile.id}', tag: 'Repository');
      return profile;
    }, operationName: 'registerHospital');
  }

  Future<Map<String, dynamic>?> getStoredHospitalProfile() async {
    return executeCall(() async {
      final stored = storage.getString('hospital_profile');
      if (stored == null) return null;
      return jsonDecode(stored) as Map<String, dynamic>;
    }, operationName: 'getStoredHospitalProfile');
  }

  Map<String, dynamic> _toCacheMap(HospitalProfile p) => {
        'id': p.id,
        'hospitalName': p.hospitalName,
        'email': p.email,
        'phone': p.phone,
        'address': p.address,
        'city': p.city,
        'division': p.division,
        'profileImage': p.profileImage,
        'verificationStatus': p.verificationStatus.name,
      };

  Stream<Map<String, int>> watchInventory(String hospitalId) {
    return _inventoryDoc(hospitalId).snapshots().map((snap) {
      final data = snap.data();
      return _stockFromMap(data?['stock'] as Map<String, dynamic>? ?? {});
    });
  }

  Stream<List<Map<String, dynamic>>> watchInventoryMovements(
    String hospitalId,
  ) {
    return _movementCol(hospitalId)
        .orderBy('createdAt', descending: true)
        .limit(25)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => {
                    ...doc.data(),
                    'id': doc.id,
                  })
              .toList(),
        );
  }

  Future<Map<String, int>> getInventory({String? hospitalId}) async {
    return executeCall(() async {
      final id = _currentHospitalId(hospitalId);
      final snap = await _inventoryDoc(id).get();
      return _stockFromMap(snap.data()?['stock'] as Map<String, dynamic>? ?? {});
    }, operationName: 'getInventory');
  }

  Future<List<Map<String, dynamic>>> getInventoryDetails({
    String? hospitalId,
  }) async {
    return executeCall(() async {
      final inventory = await getInventory(hospitalId: hospitalId);
      return inventory.entries
          .map(
            (entry) => {
              'bloodGroup': entry.key,
              'units': entry.value,
              'minimumUnits': 1,
              'status': entry.value <= 1 ? 'Critical Shortage' : 'Available',
            },
          )
          .toList();
    }, operationName: 'getInventoryDetails');
  }

  Future<void> updateInventoryMovement(
    Map<String, dynamic> movement, {
    String? hospitalId,
  }) async {
    return executeCall(() async {
      final id = _currentHospitalId(hospitalId);
      final bloodGroup = movement['bloodGroup'] as String? ?? '';
      final unitsRaw = movement['units'];
      final units = unitsRaw is num
          ? unitsRaw.toInt()
          : int.tryParse(unitsRaw?.toString() ?? '') ?? 0;
      if (bloodGroup.isEmpty || units == 0) {
        throw ValidationException(
          message: 'Blood group and non-zero units are required',
        );
      }
      await _firestore.runTransaction((transaction) async {
        final stockRef = _inventoryDoc(id);
        final stockSnap = await transaction.get(stockRef);
        final stock = _stockFromMap(
          stockSnap.data()?['stock'] as Map<String, dynamic>? ?? {},
        );
        stock[bloodGroup] =
            ((stock[bloodGroup] ?? 0) + units).clamp(0, 999).toInt();
        transaction.set(
          stockRef,
          {
            'hospitalId': id,
            'stock': stock,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        transaction.set(_movementCol(id).doc(), {
          ...movement,
          'hospitalId': id,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
      AppLogger.info('Inventory movement recorded', tag: 'Repository');
    }, operationName: 'updateInventoryMovement');
  }

  Map<String, int> _stockFromMap(Map<String, dynamic> data) {
    return data.map((key, value) {
      final units = value is num ? value.toInt() : int.tryParse('$value') ?? 0;
      return MapEntry(key, units);
    });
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
