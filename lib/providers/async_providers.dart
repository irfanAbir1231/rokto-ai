import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hospital_profile.dart';
import 'auth_provider.dart';
import 'repository_providers.dart';
import 'workflow_provider.dart';

// Blood Requests Providers
final bloodRequestsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final repo = ref.watch(bloodRequestRepositoryProvider);
      final requests = await repo.getBloodRequests();
      return requests.map(_requestToJson).toList();
    });

final bloodRequestByIdProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, requestId) async {
      final repo = ref.watch(bloodRequestRepositoryProvider);
      final request = await repo.getBloodRequestById(requestId);
      return _requestToJson(request);
    });

/// Live hospital-scoped requests from Firestore. Empty when no auth user.
final hospitalBloodRequestsProvider =
    StreamProvider.autoDispose<List<WorkflowRequest>>((ref) {
      final auth = ref.watch(authStateProvider).value;
      if (auth == null) return Stream.value(const <WorkflowRequest>[]);
      final repo = ref.watch(bloodRequestRepositoryProvider);
      return repo.watchByHospital(auth.uid);
    });

/// Live patient-facing requests. If [hospitalId] non-null, filter to that
/// hospital; else return public (free-text) requests.
final patientBloodRequestsProvider = StreamProvider.autoDispose
    .family<List<WorkflowRequest>, String?>((ref, hospitalId) {
      final repo = ref.watch(bloodRequestRepositoryProvider);
      return repo.watchForPatient(hospitalId);
    });

/// Debounced (300ms) hospital prefix-search for autocomplete.
/// Empty query returns recent registered hospitals so the picker can show a list.
final hospitalSearchProvider = FutureProvider.autoDispose
    .family<List<HospitalProfile>, String>((ref, query) async {
      var disposed = false;
      ref.onDispose(() => disposed = true);
      if (query.trim().isNotEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      if (disposed) return const <HospitalProfile>[];
      final repo = ref.read(hospitalRepositoryProvider);
      return repo.searchByName(query);
    });

// Donor Providers
final storedDonorProfileProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
      return ref.watch(workflowProvider).donorRegistration?.toJson();
    });

final donorProfileProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, donorId) async {
      return ref.watch(workflowProvider).donorRegistration?.toJson() ?? {};
    });

final searchDonorsProvider = FutureProvider.autoDispose
    .family<
      List<Map<String, dynamic>>,
      ({String? bloodGroup, String? location, double? maxDistanceKm})
    >((ref, params) async {
      final donor = ref.watch(workflowProvider).donorRegistration;
      if (donor == null || !donor.available) return [];
      if (params.bloodGroup != null && donor.bloodGroup != params.bloodGroup) {
        return [];
      }
      if (params.location != null &&
          !donor.location
              .toLowerCase()
              .contains(params.location!.toLowerCase())) {
        return [];
      }
      return [donor.toJson()];
    });

// Hospital Providers
final hospitalProfileProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
      final profile = ref.watch(workflowProvider).hospitalProfile;
      if (profile.name.trim().isEmpty) return null;
      return profile.toJson();
    });

final hospitalInventoryProvider = FutureProvider.autoDispose<Map<String, int>>((
  ref,
) async {
  final auth = ref.watch(authStateProvider).value;
  if (auth == null) return const <String, int>{};
  final repo = ref.watch(hospitalRepositoryProvider);
  return repo.getInventory(hospitalId: auth.uid);
});

final hospitalInventoryDetailsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final auth = ref.watch(authStateProvider).value;
      if (auth == null) return const <Map<String, dynamic>>[];
      final repo = ref.watch(hospitalRepositoryProvider);
      final inventory = await repo.getInventory(hospitalId: auth.uid);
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
    });

final hospitalInventoryStreamProvider =
    StreamProvider.autoDispose<Map<String, int>>((ref) {
  final auth = ref.watch(authStateProvider).value;
  if (auth == null) return Stream.value(const <String, int>{});
  final repo = ref.watch(hospitalRepositoryProvider);
  return repo.watchInventory(auth.uid);
});

final hospitalInventoryMovementsProvider =
    StreamProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
  final auth = ref.watch(authStateProvider).value;
  if (auth == null) return Stream.value(const <Map<String, dynamic>>[]);
  final repo = ref.watch(hospitalRepositoryProvider);
  return repo.watchInventoryMovements(auth.uid);
});

final hospitalStaffProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      return ref
          .watch(workflowProvider)
          .staff
          .map((staffMember) => staffMember.toJson())
          .toList();
    });

// Donation Providers
final donationHistoryProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final workflow = ref.watch(workflowProvider);
      return workflow.requests
          .where(
            (request) =>
                request.progress.index >= RequestProgress.unitCollected.index,
          )
          .map(
            (request) => {
              'hospital': workflow.hospitalProfile.name.trim().isEmpty
                  ? request.ward
                  : workflow.hospitalProfile.name,
              'date': request.deadline,
              'location': workflow.hospitalProfile.address,
              'patient': request.patientName,
              'isGeneral': false,
              'bloodGroup': request.bloodGroup,
            },
          )
          .toList();
    });

final donationStatsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final history = await ref.watch(donationHistoryProvider.future);
  return {
    'totalDonations': history.length,
    'lastDonationDate': history.isNotEmpty ? history.first['date'] : 'Never',
    'bloodBanksVisited': <String>{
      ...history.map((d) => d['hospital'] as String),
    }.length,
  };
});

final filteredDonationHistoryProvider = FutureProvider.autoDispose
    .family<
      List<Map<String, dynamic>>,
      ({
        String? bloodGroup,
        String? hospital,
        DateTime? fromDate,
        DateTime? toDate,
      })
    >((ref, params) async {
      var history = await ref.watch(donationHistoryProvider.future);
      if (params.bloodGroup != null) {
        history = history
            .where((donation) => donation['bloodGroup'] == params.bloodGroup)
            .toList();
      }
      if (params.hospital != null) {
        history = history
            .where(
              (donation) => donation['hospital']
                  .toString()
                  .toLowerCase()
                  .contains(params.hospital!.toLowerCase()),
            )
            .toList();
      }
      return history;
    });

Map<String, dynamic> _requestToJson(WorkflowRequest request) {
  return {
    ...request.toJson(),
    'status': WorkflowState.statusLabel(request.progress),
    'patientSummary': request.notes,
    'unitsSecured': request.unitsSecured,
    'hospital': {
      'name': request.ward,
      'ward': request.ward,
    },
    'instructions': request.notes,
    'matches': const [],
  };
}
