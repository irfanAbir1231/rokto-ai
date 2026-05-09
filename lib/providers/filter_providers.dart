import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DonorRequestFilterMode { all, myBloodGroup, near, urgent }

class DonorSearchNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String value) => state = value;
}

class DonorFilterNotifier extends Notifier<DonorRequestFilterMode> {
  @override
  DonorRequestFilterMode build() => DonorRequestFilterMode.all;
  void set(DonorRequestFilterMode value) => state = value;
}

final donorRequestSearchProvider =
    NotifierProvider<DonorSearchNotifier, String>(DonorSearchNotifier.new);
final donorRequestFilterProvider =
    NotifierProvider<DonorFilterNotifier, DonorRequestFilterMode>(
        DonorFilterNotifier.new);

void resetDonorRequestFilters(WidgetRef ref) {
  ref.read(donorRequestSearchProvider.notifier).set('');
  ref
      .read(donorRequestFilterProvider.notifier)
      .set(DonorRequestFilterMode.all);
}

enum HospitalStatusFilter { all, critical, inProgress, fulfilled }

class HospitalStatusNotifier extends Notifier<HospitalStatusFilter> {
  @override
  HospitalStatusFilter build() => HospitalStatusFilter.all;
  void set(HospitalStatusFilter value) => state = value;
}

class HospitalBloodGroupNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? value) => state = value;
}

final hospitalStatusFilterProvider =
    NotifierProvider<HospitalStatusNotifier, HospitalStatusFilter>(
        HospitalStatusNotifier.new);
final hospitalBloodGroupFilterProvider =
    NotifierProvider<HospitalBloodGroupNotifier, String?>(
        HospitalBloodGroupNotifier.new);

void resetHospitalRequestFilters(WidgetRef ref) {
  ref
      .read(hospitalStatusFilterProvider.notifier)
      .set(HospitalStatusFilter.all);
  ref.read(hospitalBloodGroupFilterProvider.notifier).set(null);
}

class DonationBloodGroupNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? value) => state = value;
}

class DonationHospitalNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String value) => state = value;
}

final donationHistoryBloodGroupProvider =
    NotifierProvider<DonationBloodGroupNotifier, String?>(
        DonationBloodGroupNotifier.new);
final donationHistoryHospitalProvider =
    NotifierProvider<DonationHospitalNotifier, String>(
        DonationHospitalNotifier.new);

void resetDonationHistoryFilters(WidgetRef ref) {
  ref.read(donationHistoryBloodGroupProvider.notifier).set(null);
  ref.read(donationHistoryHospitalProvider.notifier).set('');
}
