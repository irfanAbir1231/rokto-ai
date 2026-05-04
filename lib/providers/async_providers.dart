import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'workflow_provider.dart';

// Blood Requests Providers
final bloodRequestsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final workflow = ref.watch(workflowProvider);
      return workflow.requests.map(_requestToJson).toList();
    });

final bloodRequestByIdProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, requestId) async {
      final workflow = ref.watch(workflowProvider);
      return _requestToJson(workflow.requestById(requestId));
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
  return ref.watch(workflowProvider).inventory;
});

final hospitalInventoryDetailsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final inventory = ref.watch(workflowProvider).inventory;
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
