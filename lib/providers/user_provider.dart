import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/constants.dart';
import '../config/logger.dart';
import 'repository_providers.dart';

enum UserRole { donor, patient, hospital }

extension UserRoleAuthorization on UserRole {
  /// Placeholder for future server-authorized roles/custom claims.
  bool get canAccessAdmin => false;

  String get claimName => name;
}

class UserRoleNotifier extends Notifier<UserRole> {
  @override
  UserRole build() {
    final storage = ref.read(appStorageProvider);
    final storedRole = storage.getString(AppConstants.userRoleKey);
    if (storedRole == null) return UserRole.donor;

    try {
      return UserRole.values.byName(storedRole);
    } on ArgumentError catch (e, st) {
      AppLogger.warning(
        'Invalid stored user role',
        tag: 'UserProvider',
        error: e,
        stackTrace: st,
      );
      unawaited(storage.remove(AppConstants.userRoleKey));
      return UserRole.donor;
    }
  }

  @override
  set state(UserRole role) {
    super.state = role;
    unawaited(
      ref
          .read(appStorageProvider)
          .saveString(AppConstants.userRoleKey, role.name),
    );
  }
}

final userRoleProvider = NotifierProvider<UserRoleNotifier, UserRole>(
  UserRoleNotifier.new,
);
