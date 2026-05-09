import 'dart:convert';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/logger.dart';
import '../services/notifications/backend_notification_service.dart';
import 'notification_provider.dart';
import 'repository_providers.dart';
import 'user_provider.dart';

enum DonorProgress { available, accepted, checkedIn, screeningFailed, donated }

enum RequestProgress {
  draft,
  published,
  notified,
  accepted,
  donorArrived,
  screeningFailed,
  screeningPassed,
  unitCollected,
  issuedToPatient,
  fulfilled,
  closed,
}

class WorkflowRequest {
  const WorkflowRequest({
    required this.id,
    required this.patientName,
    required this.bloodGroup,
    required this.unitsNeeded,
    required this.urgency,
    required this.deadline,
    required this.ward,
    required this.notes,
    this.unitsSecured = 0,
    this.progress = RequestProgress.published,
    this.hospitalId,
    this.hospitalName = '',
    this.isPublic = true,
    this.createdBy,
    this.createdByRole,
  });

  final String id;
  final String patientName;
  final String bloodGroup;
  final int unitsNeeded;
  final String urgency;
  final String deadline;
  final String ward;
  final String notes;
  final int unitsSecured;
  final RequestProgress progress;
  final String? hospitalId;
  final String hospitalName;
  final bool isPublic;
  final String? createdBy;
  final String? createdByRole;

  factory WorkflowRequest.fromJson(Map<String, dynamic> json) {
    return WorkflowRequest(
      id: json['id'] as String,
      patientName: json['patientName'] as String,
      bloodGroup: json['bloodGroup'] as String,
      unitsNeeded: json['unitsNeeded'] as int,
      urgency: json['urgency'] as String,
      deadline: json['deadline'] as String,
      ward: json['ward'] as String,
      notes: json['notes'] as String,
      unitsSecured: json['unitsSecured'] as int? ?? 0,
      progress: RequestProgress.values.byName(
        json['progress'] as String? ?? RequestProgress.published.name,
      ),
      hospitalId: json['hospitalId'] as String?,
      hospitalName: json['hospitalName'] as String? ?? '',
      isPublic: json['isPublic'] as bool? ?? true,
      createdBy: json['createdBy'] as String?,
      createdByRole: json['createdByRole'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientName': patientName,
      'bloodGroup': bloodGroup,
      'unitsNeeded': unitsNeeded,
      'urgency': urgency,
      'deadline': deadline,
      'ward': ward,
      'notes': notes,
      'unitsSecured': unitsSecured,
      'progress': progress.name,
      'hospitalId': hospitalId,
      'hospitalName': hospitalName,
      'isPublic': isPublic,
      'createdBy': createdBy,
      'createdByRole': createdByRole,
    };
  }

  WorkflowRequest copyWith({
    String? id,
    String? patientName,
    String? bloodGroup,
    int? unitsNeeded,
    String? urgency,
    String? deadline,
    String? ward,
    String? notes,
    int? unitsSecured,
    RequestProgress? progress,
    String? hospitalId,
    String? hospitalName,
    bool? isPublic,
    String? createdBy,
    String? createdByRole,
  }) {
    return WorkflowRequest(
      id: id ?? this.id,
      patientName: patientName ?? this.patientName,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      unitsNeeded: unitsNeeded ?? this.unitsNeeded,
      urgency: urgency ?? this.urgency,
      deadline: deadline ?? this.deadline,
      ward: ward ?? this.ward,
      notes: notes ?? this.notes,
      unitsSecured: unitsSecured ?? this.unitsSecured,
      progress: progress ?? this.progress,
      hospitalId: hospitalId ?? this.hospitalId,
      hospitalName: hospitalName ?? this.hospitalName,
      isPublic: isPublic ?? this.isPublic,
      createdBy: createdBy ?? this.createdBy,
      createdByRole: createdByRole ?? this.createdByRole,
    );
  }
}

class InventoryMovement {
  const InventoryMovement({
    required this.bloodGroup,
    required this.type,
    required this.units,
    required this.reason,
    required this.linkedRequestId,
  });

  final String bloodGroup;
  final String type;
  final int units;
  final String reason;
  final String linkedRequestId;

  factory InventoryMovement.fromJson(Map<String, dynamic> json) {
    return InventoryMovement(
      bloodGroup: json['bloodGroup'] as String,
      type: json['type'] as String,
      units: json['units'] as int,
      reason: json['reason'] as String,
      linkedRequestId: json['linkedRequestId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bloodGroup': bloodGroup,
      'type': type,
      'units': units,
      'reason': reason,
      'linkedRequestId': linkedRequestId,
    };
  }
}

class StaffMember {
  const StaffMember({
    required this.name,
    required this.role,
    required this.permission,
    this.active = true,
  });

  final String name;
  final String role;
  final String permission;
  final bool active;

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      name: json['name'] as String,
      role: json['role'] as String,
      permission: json['permission'] as String,
      active: json['active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'role': role,
      'permission': permission,
      'active': active,
    };
  }
}

class HospitalProfileDraft {
  const HospitalProfileDraft({
    required this.name,
    required this.address,
    required this.ward,
    required this.phone,
    required this.email,
  });

  final String name;
  final String address;
  final String ward;
  final String phone;
  final String email;

  factory HospitalProfileDraft.fromJson(Map<String, dynamic> json) {
    return HospitalProfileDraft(
      name: json['name'] as String,
      address: json['address'] as String,
      ward: json['ward'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'ward': ward,
      'phone': phone,
      'email': email,
    };
  }
}

class DonorRegistration {
  const DonorRegistration({
    required this.name,
    required this.phone,
    required this.bloodGroup,
    required this.location,
    required this.age,
    required this.lastDonationDate,
    required this.medicalNotes,
    this.available = true,
  });

  final String name;
  final String phone;
  final String bloodGroup;
  final String location;
  final int age;
  final String lastDonationDate;
  final String medicalNotes;
  final bool available;

  factory DonorRegistration.fromJson(Map<String, dynamic> json) {
    return DonorRegistration(
      name: json['name'] as String,
      phone: json['phone'] as String,
      bloodGroup: json['bloodGroup'] as String,
      location: json['location'] as String,
      age: json['age'] as int,
      lastDonationDate: json['lastDonationDate'] as String,
      medicalNotes: json['medicalNotes'] as String? ?? '',
      available: json['available'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'bloodGroup': bloodGroup,
      'location': location,
      'age': age,
      'lastDonationDate': lastDonationDate,
      'medicalNotes': medicalNotes,
      'available': available,
    };
  }

  DonorRegistration copyWith({bool? available}) {
    return DonorRegistration(
      name: name,
      phone: phone,
      bloodGroup: bloodGroup,
      location: location,
      age: age,
      lastDonationDate: lastDonationDate,
      medicalNotes: medicalNotes,
      available: available ?? this.available,
    );
  }
}

class WorkflowState {
  const WorkflowState({
    required this.requests,
    required this.activeRequestId,
    required this.inventory,
    required this.inventoryMovements,
    required this.staff,
    required this.hospitalProfile,
    this.donorRegistration,
    this.donorProgress = DonorProgress.available,
    this.donorCommittedUnits = 1,
    this.broadcastCount = 0,
  });

  factory WorkflowState.initial() {
    return const WorkflowState(
      activeRequestId: '',
      requests: [],
      inventory: {},
      inventoryMovements: [],
      staff: [],
      hospitalProfile: HospitalProfileDraft(
        name: '',
        address: '',
        ward: '',
        phone: '',
        email: '',
      ),
    );
  }

  factory WorkflowState.fromJson(Map<String, dynamic> json) {
    return WorkflowState(
      requests: (json['requests'] as List<dynamic>)
          .map((item) => WorkflowRequest.fromJson(item as Map<String, dynamic>))
          .toList(),
      activeRequestId: json['activeRequestId'] as String? ?? '',
      inventory: (json['inventory'] as Map<String, dynamic>? ?? {}).map(
        (key, value) => MapEntry(key, value as int),
      ),
      inventoryMovements: (json['inventoryMovements'] as List<dynamic>? ?? [])
          .map(
            (item) => InventoryMovement.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      staff: (json['staff'] as List<dynamic>? ?? [])
          .map((item) => StaffMember.fromJson(item as Map<String, dynamic>))
          .toList(),
      hospitalProfile: json['hospitalProfile'] == null
          ? const HospitalProfileDraft(
              name: '',
              address: '',
              ward: '',
              phone: '',
              email: '',
            )
          : HospitalProfileDraft.fromJson(
              json['hospitalProfile'] as Map<String, dynamic>,
            ),
      donorRegistration: json['donorRegistration'] == null
          ? null
          : DonorRegistration.fromJson(
              json['donorRegistration'] as Map<String, dynamic>,
            ),
      donorProgress: DonorProgress.values.byName(
        json['donorProgress'] as String? ?? DonorProgress.available.name,
      ),
      donorCommittedUnits: json['donorCommittedUnits'] as int? ?? 1,
      broadcastCount: json['broadcastCount'] as int? ?? 0,
    );
  }

  final List<WorkflowRequest> requests;
  final String activeRequestId;
  final Map<String, int> inventory;
  final List<InventoryMovement> inventoryMovements;
  final List<StaffMember> staff;
  final HospitalProfileDraft hospitalProfile;
  final DonorRegistration? donorRegistration;
  final DonorProgress donorProgress;
  final int donorCommittedUnits;
  final int broadcastCount;

  Map<String, dynamic> toJson() {
    return {
      'requests': requests.map((request) => request.toJson()).toList(),
      'activeRequestId': activeRequestId,
      'inventory': inventory,
      'inventoryMovements': inventoryMovements
          .map((movement) => movement.toJson())
          .toList(),
      'staff': staff.map((staffMember) => staffMember.toJson()).toList(),
      'hospitalProfile': hospitalProfile.toJson(),
      'donorRegistration': donorRegistration?.toJson(),
      'donorProgress': donorProgress.name,
      'donorCommittedUnits': donorCommittedUnits,
      'broadcastCount': broadcastCount,
    };
  }

  WorkflowRequest get activeRequest => requestById(activeRequestId);
  bool get hasActiveRequest => requests.isNotEmpty;
  RequestProgress get requestProgress => activeRequest.progress;
  int get unitsSecured => activeRequest.unitsSecured;
  int get oPositiveUnits => inventory['O+'] ?? 0;
  int get staffCount => staff.length;
  bool get isDonorRegistered => donorRegistration != null;

  bool get donorAccepted => donorProgress != DonorProgress.available;
  bool get donorCheckedIn =>
      donorProgress == DonorProgress.checkedIn ||
      donorProgress == DonorProgress.donated;
  bool get screeningFailed =>
      donorProgress == DonorProgress.screeningFailed ||
      requestProgress == RequestProgress.screeningFailed;
  bool get donationComplete => donorProgress == DonorProgress.donated;
  bool get requestClosed => requestProgress == RequestProgress.closed;
  bool get canCloseActiveRequest => canCloseRequest(activeRequest);

  WorkflowRequest requestById(String id) {
    return requests.firstWhere(
      (request) => request.id == id,
      orElse: () => requests.isEmpty
          ? const WorkflowRequest(
              id: '',
              patientName: '',
              bloodGroup: '',
              unitsNeeded: 0,
              urgency: '',
              deadline: '',
              ward: '',
              notes: '',
              progress: RequestProgress.draft,
            )
          : requests.first,
    );
  }

  String get requestStatusLabel => statusLabel(requestProgress);

  static bool canCloseRequest(WorkflowRequest request) {
    return request.progress.index >= RequestProgress.fulfilled.index;
  }

  static String statusLabel(RequestProgress progress) {
    switch (progress) {
      case RequestProgress.draft:
        return 'Draft';
      case RequestProgress.published:
        return 'Published';
      case RequestProgress.notified:
        return 'Donors notified';
      case RequestProgress.accepted:
        return 'Donor accepted';
      case RequestProgress.donorArrived:
        return 'Donor arrived';
      case RequestProgress.screeningFailed:
        return 'Screening failed';
      case RequestProgress.screeningPassed:
        return 'Screening passed';
      case RequestProgress.unitCollected:
        return 'Unit collected';
      case RequestProgress.issuedToPatient:
        return 'Issued to patient';
      case RequestProgress.fulfilled:
        return 'Fulfilled';
      case RequestProgress.closed:
        return 'Closed';
    }
  }

  WorkflowState copyWith({
    List<WorkflowRequest>? requests,
    String? activeRequestId,
    Map<String, int>? inventory,
    List<InventoryMovement>? inventoryMovements,
    List<StaffMember>? staff,
    HospitalProfileDraft? hospitalProfile,
    DonorRegistration? donorRegistration,
    DonorProgress? donorProgress,
    int? donorCommittedUnits,
    int? broadcastCount,
  }) {
    return WorkflowState(
      requests: requests ?? this.requests,
      activeRequestId: activeRequestId ?? this.activeRequestId,
      inventory: inventory ?? this.inventory,
      inventoryMovements: inventoryMovements ?? this.inventoryMovements,
      staff: staff ?? this.staff,
      hospitalProfile: hospitalProfile ?? this.hospitalProfile,
      donorRegistration: donorRegistration ?? this.donorRegistration,
      donorProgress: donorProgress ?? this.donorProgress,
      donorCommittedUnits: donorCommittedUnits ?? this.donorCommittedUnits,
      broadcastCount: broadcastCount ?? this.broadcastCount,
    );
  }
}

class WorkflowNotifier extends Notifier<WorkflowState> {
  static const _storageKey = 'workflow_state_v1';

  @override
  WorkflowState build() {
    return _loadFromStorage();
  }

  void selectRequest(String requestId) {
    final request = state.requestById(requestId);
    state = state.copyWith(
      activeRequestId: requestId,
      donorProgress: _donorProgressForRequest(request),
      donorCommittedUnits: 1,
    );
    _persist();
  }

  void cacheRequest(WorkflowRequest request) {
    final requests = [
      request,
      ...state.requests.where((item) => item.id != request.id),
    ];
    state = state.copyWith(
      requests: requests,
      activeRequestId: request.id,
      donorProgress: _donorProgressForRequest(request),
      donorCommittedUnits: 1,
    );
    _persist();
  }

  void publishRequest(WorkflowRequest request) {
    final published = request.copyWith(progress: RequestProgress.published);
    state = state.copyWith(
      activeRequestId: request.id,
      requests: [published, ...state.requests],
      donorProgress: DonorProgress.available,
      donorCommittedUnits: 1,
    );
    unawaited(
      ref
          .read(bloodRequestRepositoryProvider)
          .createBloodRequest(published)
          .catchError((Object e) {
        AppLogger.error(
          'Firestore createBloodRequest failed: $e',
          tag: 'Workflow',
        );
      }),
    );
    // Notify hospital and patient, but only available donors
    ref
        .read(notificationProvider.notifier)
        .add(
          title: '${request.bloodGroup} blood request published',
          body:
              '${request.patientName} needs ${request.unitsNeeded} unit${request.unitsNeeded == 1 ? '' : 's'} at ${request.ward}.',
          audiences: const [UserRole.donor, UserRole.hospital],
          type: AppNotificationType.requestPublished,
          requestId: request.id,
          route: '/home/request-details',
        );
    // Only push-notify donors who are currently available
    final isDonorAvailable = state.donorRegistration?.available ?? true;
    if (isDonorAvailable) {
      unawaited(
        BackendNotificationService.sendDonorNotification(
          requestId: request.id,
          title: '${request.bloodGroup} blood request published',
          body:
              '${request.patientName} needs ${request.unitsNeeded} unit${request.unitsNeeded == 1 ? '' : 's'} at ${request.ward}.',
          type: AppNotificationType.requestPublished,
        ),
      );
    }
    _persist();
  }

  void notifyDonors() {
    final request = state.activeRequest;
    _updateActiveRequest(progress: RequestProgress.notified);
    state = state.copyWith(broadcastCount: state.broadcastCount + 1);
    // In-app: only go to available donors
    final isDonorAvailable = state.donorRegistration?.available ?? true;
    if (isDonorAvailable) {
      ref
          .read(notificationProvider.notifier)
          .add(
            title: 'Emergency donor broadcast sent',
            body:
                '${request.urgency} ${request.bloodGroup} alert sent for ${request.ward}.',
            audiences: const [UserRole.donor, UserRole.hospital],
            type: AppNotificationType.donorBroadcast,
            requestId: request.id,
            route: '/home/request-details',
          );
      unawaited(
        BackendNotificationService.sendDonorNotification(
          requestId: request.id,
          title: 'Emergency donor broadcast sent',
          body:
              '${request.urgency} ${request.bloodGroup} alert for ${request.ward}.',
          type: AppNotificationType.donorBroadcast,
        ),
      );
    } else {
      // Hospital still gets the broadcast notification
      ref
          .read(notificationProvider.notifier)
          .add(
            title: 'Donor broadcast sent',
            body:
                '${request.urgency} ${request.bloodGroup} alert for ${request.ward}.',
            audiences: const [UserRole.hospital],
            type: AppNotificationType.donorBroadcast,
            requestId: request.id,
            route: '/hospital/request-detail?id=${request.id}',
          );
    }
    _persist();
  }

  void acceptDonation({int committedUnits = 1}) {
    if (state.donorProgress.index >= DonorProgress.accepted.index) return;
    if (state.requestProgress.index > RequestProgress.notified.index) return;
    final request = state.activeRequest;
    final remainingUnits = (request.unitsNeeded - request.unitsSecured)
        .clamp(1, request.unitsNeeded)
        .toInt();
    final acceptedUnits = committedUnits.clamp(1, remainingUnits).toInt();
    _updateActiveRequest(progress: RequestProgress.accepted);
    state = state.copyWith(
      donorProgress: DonorProgress.accepted,
      donorCommittedUnits: acceptedUnits,
    );
    _addNotificationAndPush(
      title: 'Donor accepted ${request.id}',
      body:
          '${state.donorRegistration?.name ?? 'A donor'} accepted $acceptedUnits unit${acceptedUnits == 1 ? '' : 's'} for the ${request.bloodGroup} request.',
      audiences: const [UserRole.hospital, UserRole.patient],
      type: AppNotificationType.donorAccepted,
      requestId: request.id,
      route: '/hospital/request-detail?id=${request.id}',
    );
    _persist();
  }

  void checkInDonor() {
    if (!state.donorAccepted || state.donorCheckedIn) return;
    final request = state.activeRequest;
    _updateActiveRequest(progress: RequestProgress.donorArrived);
    state = state.copyWith(donorProgress: DonorProgress.checkedIn);
    _addNotificationAndPush(
      title: 'Donor checked in',
      body:
          '${state.donorRegistration?.name ?? 'The donor'} arrived for request ${request.id}.',
      audiences: const [UserRole.hospital, UserRole.patient],
      type: AppNotificationType.donorArrived,
      requestId: request.id,
      route: '/hospital/update-request?id=${request.id}',
    );
    _persist();
  }

  void passScreening() {
    if (!state.donorCheckedIn) return;
    if (state.requestProgress != RequestProgress.donorArrived) return;
    final request = state.activeRequest;
    _updateActiveRequest(progress: RequestProgress.screeningPassed);
    _addNotificationAndPush(
      title: 'Screening approved',
      body:
          'Hospital staff approved donor screening for ${request.id}. Collection can continue.',
      audiences: const [UserRole.donor, UserRole.patient],
      type: AppNotificationType.screeningPassed,
      requestId: request.id,
      route: '/donor/completion',
    );
    _persist();
  }

  void failScreening() {
    if (!state.donorCheckedIn) return;
    if (state.requestProgress != RequestProgress.donorArrived) return;
    final request = state.activeRequest;
    _updateActiveRequest(progress: RequestProgress.screeningFailed);
    state = state.copyWith(donorProgress: DonorProgress.screeningFailed);
    _addNotificationAndPush(
      title: 'Screening not approved',
      body:
          'Hospital staff marked screening failed for ${request.id}. A new donor may be needed.',
      audiences: const [UserRole.donor, UserRole.patient, UserRole.hospital],
      type: AppNotificationType.screeningFailed,
      requestId: request.id,
      route: '/donor/completion',
    );
    _persist();
  }

  void collectUnit() {
    if (!state.donorCheckedIn ||
        state.screeningFailed ||
        state.donationComplete) {
      return;
    }
    if (state.requestProgress != RequestProgress.screeningPassed) return;
    final request = state.activeRequest;
    final collectedUnits = state.donorCommittedUnits
        .clamp(1, request.unitsNeeded)
        .toInt();
    final securedUnits = (request.unitsSecured + collectedUnits)
        .clamp(0, request.unitsNeeded)
        .toInt();
    _updateActiveRequest(
      progress: RequestProgress.unitCollected,
      unitsSecured: securedUnits,
    );
    state = state.copyWith(donorProgress: DonorProgress.donated);
    _addNotificationAndPush(
      title: 'Blood unit collected',
      body:
          '$collectedUnits unit${collectedUnits == 1 ? '' : 's'} of ${request.bloodGroup} blood ${collectedUnits == 1 ? 'was' : 'were'} collected for ${request.id}.',
      audiences: const [UserRole.donor, UserRole.patient, UserRole.hospital],
      type: AppNotificationType.unitCollected,
      requestId: request.id,
      route: '/donor/history-detail',
    );
    addInventoryMovement(
      InventoryMovement(
        bloodGroup: request.bloodGroup,
        type: 'Collected from donor',
        units: collectedUnits,
        reason: 'Linked collection for ${request.id}',
        linkedRequestId: request.id,
      ),
    );
    _persist();
  }

  void issueBloodToPatient() {
    final request = state.activeRequest;
    final stock = Map<String, int>.from(state.inventory);
    stock[request.bloodGroup] =
        ((stock[request.bloodGroup] ?? 0) - request.unitsNeeded)
            .clamp(0, 999)
            .toInt();
    _updateActiveRequest(progress: RequestProgress.issuedToPatient);
    state = state.copyWith(
      inventory: stock,
      inventoryMovements: [
        InventoryMovement(
          bloodGroup: request.bloodGroup,
          type: 'Issued to patient',
          units: -request.unitsNeeded,
          reason: 'Issued for transfusion',
          linkedRequestId: request.id,
        ),
        ...state.inventoryMovements,
      ],
    );
    unawaited(
      ref.read(hospitalRepositoryProvider).updateInventoryMovement(
        InventoryMovement(
          bloodGroup: request.bloodGroup,
          type: 'Issued to patient',
          units: -request.unitsNeeded,
          reason: 'Issued for transfusion',
          linkedRequestId: request.id,
        ).toJson(),
      ).catchError((Object e) {
        AppLogger.error(
          'Firestore inventory movement failed: $e',
          tag: 'Workflow',
        );
      }),
    );
    _addNotificationAndPush(
      title: 'Blood issued to patient',
      body:
          '${request.unitsNeeded} unit${request.unitsNeeded == 1 ? '' : 's'} issued for ${request.id}.',
      audiences: const [UserRole.patient, UserRole.hospital],
      type: AppNotificationType.bloodIssued,
      requestId: request.id,
      route: '/patient/active-request',
    );
    _persist();
  }

  void markFulfilled() {
    final request = state.activeRequest;
    _updateActiveRequest(progress: RequestProgress.fulfilled);
    _addNotificationAndPush(
      title: 'Request fulfilled',
      body: '${request.id} is fulfilled and ready for closure.',
      audiences: const [UserRole.patient, UserRole.hospital],
      type: AppNotificationType.requestFulfilled,
      requestId: request.id,
      route: '/patient/complete-request',
    );
    _persist();
  }

  void closeRequest() {
    if (!state.canCloseActiveRequest) return;
    final request = state.activeRequest;
    _updateActiveRequest(progress: RequestProgress.closed);
    _addNotificationAndPush(
      title: 'Request closed',
      body: '${request.id} has been closed.',
      audiences: const [UserRole.donor, UserRole.patient, UserRole.hospital],
      type: AppNotificationType.requestClosed,
      requestId: request.id,
      route: '/history',
    );
    _persist();
  }

  void addInventoryMovement(InventoryMovement movement) {
    final stock = Map<String, int>.from(state.inventory);
    stock[movement.bloodGroup] =
        ((stock[movement.bloodGroup] ?? 0) + movement.units)
            .clamp(0, 999)
            .toInt();
    state = state.copyWith(
      inventory: stock,
      inventoryMovements: [movement, ...state.inventoryMovements],
    );
    ref
        .read(notificationProvider.notifier)
        .add(
          title: '${movement.bloodGroup} inventory updated',
          body:
              '${movement.type}: ${movement.units > 0 ? '+' : ''}${movement.units} unit${movement.units.abs() == 1 ? '' : 's'}.',
          audiences: const [UserRole.hospital],
          type: AppNotificationType.inventory,
          requestId: movement.linkedRequestId,
          route: '/history',
        );
    unawaited(
      ref
          .read(hospitalRepositoryProvider)
          .updateInventoryMovement(movement.toJson())
          .catchError((Object e) {
        AppLogger.error(
          'Firestore inventory movement failed: $e',
          tag: 'Workflow',
        );
      }),
    );
    _persist();
  }

  void addStaffMember(StaffMember staffMember) {
    state = state.copyWith(staff: [...state.staff, staffMember]);
    ref
        .read(notificationProvider.notifier)
        .add(
          title: 'Staff member added',
          body: '${staffMember.name} was added as ${staffMember.role}.',
          audiences: const [UserRole.hospital],
          type: AppNotificationType.staff,
          route: '/hospital/staff',
        );
    _persist();
  }

  void saveHospitalProfile(HospitalProfileDraft profile) {
    state = state.copyWith(hospitalProfile: profile);
    _persist();
  }

  void registerDonor(DonorRegistration registration) {
    state = state.copyWith(donorRegistration: registration);
    _persist();
  }

  void _updateActiveRequest({RequestProgress? progress, int? unitsSecured}) {
    WorkflowRequest? changed;
    final updated = state.requests.map((request) {
      if (request.id != state.activeRequestId) return request;
      changed = request.copyWith(progress: progress, unitsSecured: unitsSecured);
      return changed!;
    }).toList();
    state = state.copyWith(requests: updated);
    if (changed != null) {
      unawaited(
        ref
            .read(bloodRequestRepositoryProvider)
            .updateBloodRequest(changed!.id, changed!.toJson())
            .catchError((Object e) {
          AppLogger.error(
            'Firestore updateBloodRequest failed: $e',
            tag: 'Workflow',
          );
        }),
      );
    }
  }

  DonorProgress _donorProgressForRequest(WorkflowRequest request) {
    if (request.progress == RequestProgress.screeningFailed) {
      return DonorProgress.screeningFailed;
    }
    if (request.progress.index >= RequestProgress.unitCollected.index) {
      return DonorProgress.donated;
    }
    if (request.progress.index >= RequestProgress.donorArrived.index) {
      return DonorProgress.checkedIn;
    }
    if (request.progress.index >= RequestProgress.accepted.index) {
      return DonorProgress.accepted;
    }
    return DonorProgress.available;
  }

  void _addNotificationAndPush({
    required String title,
    required String body,
    required List<UserRole> audiences,
    required AppNotificationType type,
    required String requestId,
    required String route,
  }) {
    final notificationId = ref
        .read(notificationProvider.notifier)
        .add(
          title: title,
          body: body,
          audiences: audiences,
          type: type,
          requestId: requestId,
          route: route,
        );
    unawaited(
      BackendNotificationService.sendWorkflowNotification(
        notificationId: notificationId,
        requestId: requestId,
        title: title,
        body: body,
        audiences: audiences,
        type: type,
        route: route,
      ),
    );
  }

  WorkflowState _loadFromStorage() {
    final storage = ref.read(appStorageProvider);
    final storedState = storage.getString(_storageKey);
    if (storedState == null) {
      AppLogger.debug(
        'No stored workflow state found',
        tag: 'WorkflowProvider',
      );
      return WorkflowState.initial();
    }

    try {
      final decoded = jsonDecode(storedState) as Map<String, dynamic>;
      final hydratedState = WorkflowState.fromJson(decoded);
      final restoredState = hydratedState.requests.isEmpty
          ? WorkflowState.initial()
          : hydratedState;
      AppLogger.info(
        'Workflow state loaded from storage',
        tag: 'WorkflowProvider',
      );
      return restoredState;
    } on FormatException catch (e, st) {
      AppLogger.warning(
        'Invalid stored workflow state format',
        tag: 'WorkflowProvider',
        error: e,
        stackTrace: st,
      );
      unawaited(storage.remove(_storageKey));
    } on TypeError catch (e, st) {
      AppLogger.warning(
        'Type error loading workflow state',
        tag: 'WorkflowProvider',
        error: e,
        stackTrace: st,
      );
      unawaited(storage.remove(_storageKey));
    } on ArgumentError catch (e, st) {
      AppLogger.warning(
        'Argument error loading workflow state',
        tag: 'WorkflowProvider',
        error: e,
        stackTrace: st,
      );
      unawaited(storage.remove(_storageKey));
    }
    return WorkflowState.initial();
  }

  Future<void> _persist() async {
    final storage = ref.read(appStorageProvider);
    try {
      await storage.saveString(_storageKey, jsonEncode(state.toJson()));
      AppLogger.debug('Workflow state persisted', tag: 'WorkflowProvider');
    } catch (e, st) {
      AppLogger.error(
        'Failed to persist workflow state',
        tag: 'WorkflowProvider',
        error: e,
        stackTrace: st,
      );
    }
  }
}

final workflowProvider = NotifierProvider<WorkflowNotifier, WorkflowState>(
  WorkflowNotifier.new,
);
