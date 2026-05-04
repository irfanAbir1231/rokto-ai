import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/blood_request_repository.dart';
import '../repositories/donation_repository.dart';
import '../repositories/donor_repository.dart';
import '../repositories/hospital_repository.dart';
import '../services/storage/app_storage_service.dart';
import '../services/storage/mongo_storage_service.dart';

// Storage service provider. Defaults to MongoDB; LocalStorageService remains
// available as a development fallback if a test overrides this provider.
final appStorageProvider = Provider<AppStorageService>((ref) {
  return MongoStorageService();
});

final localStorageProvider = appStorageProvider;

// Repository providers
final bloodRequestRepositoryProvider = Provider<BloodRequestRepository>((ref) {
  final storage = ref.watch(appStorageProvider);
  return BloodRequestRepository(storage: storage);
});

final donorRepositoryProvider = Provider<DonorRepository>((ref) {
  final storage = ref.watch(appStorageProvider);
  return DonorRepository(storage: storage);
});

final hospitalRepositoryProvider = Provider<HospitalRepository>((ref) {
  final storage = ref.watch(appStorageProvider);
  return HospitalRepository(storage: storage);
});

final donationRepositoryProvider = Provider<DonationRepository>((ref) {
  final storage = ref.watch(appStorageProvider);
  return DonationRepository(storage: storage);
});
