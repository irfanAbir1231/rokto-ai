import 'package:cloud_firestore/cloud_firestore.dart';

import 'base_repository.dart';

enum AdminCollection {
  users('users'),
  donors('donor_profiles'),
  patients('patient_profiles'),
  hospitals('hospital_profiles'),
  requests('blood_requests');

  const AdminCollection(this.path);

  final String path;
}

class AdminDocument {
  const AdminDocument({required this.id, required this.data});

  final String id;
  final Map<String, dynamic> data;
}

class AdminRepository extends BaseRepository {
  AdminRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(
    AdminCollection collection,
  ) {
    return _firestore.collection(collection.path);
  }

  Future<int> fetchCount(AdminCollection collection) async {
    final snapshot = await _collection(collection).count().get();
    return snapshot.count ?? 0;
  }

  Future<List<AdminDocument>> fetchDocuments(AdminCollection collection) async {
    final snapshot = await _collection(collection).get();
    return snapshot.docs
        .map((doc) => AdminDocument(id: doc.id, data: doc.data()))
        .toList();
  }

  Future<void> updateDocument(
    AdminCollection collection,
    String id,
    Map<String, dynamic> updates,
  ) {
    return executeCall(() async {
      await _collection(collection).doc(id).set({
        ...updates,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }, operationName: 'adminUpdateDocument:${collection.path}');
  }

  Future<void> deleteDocument(AdminCollection collection, String id) {
    return executeCall(() async {
      await _collection(collection).doc(id).delete();
    }, operationName: 'adminDeleteDocument:${collection.path}');
  }
}
