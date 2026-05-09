import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user_profile.dart';
import '../models/donation_record.dart';
import '../models/donor_profile.dart';
import '../services/auth/auth_service.dart';
import '../services/donor/donor_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final donorServiceProvider = Provider<DonorService>((ref) => DonorService());

final topDonorMatchesProvider = StreamProvider.autoDispose
    .family<
      List<DonorMatch>,
      ({
        String bloodGroup,
        String requestLocation,
        double? requestLatitude,
        double? requestLongitude,
        int limit,
      })
    >((ref, params) {
      return ref.watch(donorServiceProvider).topDonorMatchesStream(
            bloodGroup: params.bloodGroup,
            requestLocation: params.requestLocation,
            requestLatitude: params.requestLatitude,
            requestLongitude: params.requestLongitude,
            limit: params.limit,
          );
    });

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final userProfileProvider = StreamProvider<AppUserProfile?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((snapshot) => AppUserProfile.fromMap(user.uid, snapshot.data()));
});

final patientProfileProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);

  return FirebaseFirestore.instance
      .collection('patient_profiles')
      .doc(user.uid)
      .snapshots()
      .map((snapshot) => snapshot.data());
});

final donorProfileProvider = StreamProvider<DonorProfile?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);
  return ref.watch(donorServiceProvider).donorProfileStream(user.uid);
});

final pastDonationsProvider = StreamProvider<List<DonationRecord>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value([]);
  return ref.watch(donorServiceProvider).pastDonationsStream(user.uid);
});

/// Firestore-backed hospital profile provider.
/// Returns null if no hospital is registered for the current user.
final hospitalProfileFirestoreProvider =
    StreamProvider<Map<String, dynamic>?>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return Stream.value(null);

  return FirebaseFirestore.instance
      .collection('hospital_profiles')
      .doc(user.uid)
      .snapshots()
      .map((snap) => snap.exists ? {'id': snap.id, ...?snap.data()} : null);
});
