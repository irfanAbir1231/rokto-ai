import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/donor_commitment.dart';
import '../models/recurring_request.dart';
import '../repositories/thalassemia_repository.dart';
import 'repository_providers.dart';

// ── Repository provider ───────────────────────────────────────────────────

final thalassemiaRepositoryProvider = Provider<ThalassemiaRepository>((ref) {
  return ThalassemiaRepository(storage: ref.watch(appStorageProvider));
});

// ── State ────────────────────────────────────────────────────────────────

class ThalassemiaState {
  const ThalassemiaState({
    this.requests = const [],
    this.commitments = const [],
    this.schedule = const [],
    this.isLoading = false,
    this.error,
  });

  final List<RecurringRequest> requests;
  final List<DonorCommitment> commitments;
  final List<Map<String, dynamic>> schedule;
  final bool isLoading;
  final String? error;

  ThalassemiaState copyWith({
    List<RecurringRequest>? requests,
    List<DonorCommitment>? commitments,
    List<Map<String, dynamic>>? schedule,
    bool? isLoading,
    String? error,
  }) => ThalassemiaState(
    requests: requests ?? this.requests,
    commitments: commitments ?? this.commitments,
    schedule: schedule ?? this.schedule,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );
}

// ── Notifier ─────────────────────────────────────────────────────────────

class ThalassemiaNotifier extends Notifier<ThalassemiaState> {
  late ThalassemiaRepository _repo;

  @override
  ThalassemiaState build() {
    _repo = ref.watch(thalassemiaRepositoryProvider);
    return const ThalassemiaState();
  }

  Future<void> loadRequests() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final requests = await _repo.getRequests();
      state = state.copyWith(requests: requests, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadOverview() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final requests = await _repo.getRequests();
      final commitments = await _repo.getCommitments();
      state = state.copyWith(
        requests: requests,
        commitments: commitments.where((c) => c.isActive).toList(),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadCommitmentsForRequest(String requestId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final commitments = await _repo.getCommitmentsForRequest(requestId);
      final schedule = await _repo.getScheduleForRequest(requestId);
      state = state.copyWith(
        commitments: commitments,
        schedule: schedule,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadCommitmentsForDonor(String donorId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final commitments = await _repo.getCommitmentsForDonor(donorId);
      state = state.copyWith(commitments: commitments, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> createRequest(RecurringRequest req) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.createRequest(req);
      await loadOverview();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> joinGroup(DonorCommitment commitment) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.joinGroup(commitment);
      await loadOverview();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> leaveGroup(String donorId, String requestId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.leaveGroup(donorId, requestId);
      await loadOverview();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  bool isDonorInGroup(String donorId, String requestId) {
    return state.commitments.any(
      (c) => c.donorId == donorId && c.requestId == requestId && c.isActive,
    );
  }
}

final thalassemiaProvider =
    NotifierProvider<ThalassemiaNotifier, ThalassemiaState>(
      ThalassemiaNotifier.new,
    );

// ── Scoped async providers ────────────────────────────────────────────────

final recurringRequestsProvider =
    FutureProvider.autoDispose<List<RecurringRequest>>((ref) async {
      final repo = ref.watch(thalassemiaRepositoryProvider);
      return repo.getRequests();
    });

final donorCommitmentsProvider = FutureProvider.autoDispose
    .family<List<DonorCommitment>, String>((ref, requestId) async {
      final repo = ref.watch(thalassemiaRepositoryProvider);
      return repo.getCommitmentsForRequest(requestId);
    });

final scheduleProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, String>((ref, requestId) async {
      final repo = ref.watch(thalassemiaRepositoryProvider);
      return repo.getScheduleForRequest(requestId);
    });
