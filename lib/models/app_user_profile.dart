import '../providers/user_provider.dart';

class AppUserProfile {
  const AppUserProfile({
    required this.uid,
    required this.email,
    required this.accountName,
    required this.displayName,
    required this.photoUrl,
    required this.role,
    required this.patientProfileComplete,
  });

  final String uid;
  final String? email;
  /// Immutable Google login name. Never overwritten by profile updates.
  final String? accountName;
  final String? displayName;
  final String? photoUrl;
  final UserRole? role;
  final bool patientProfileComplete;

  factory AppUserProfile.fromMap(String uid, Map<String, dynamic>? data) {
    final roleName = data?['role'] as String?;
    UserRole? role;
    if (roleName != null) {
      try {
        role = UserRole.values.byName(roleName);
      } on ArgumentError {
        role = null;
      }
    }

    return AppUserProfile(
      uid: uid,
      email: data?['email'] as String?,
      accountName: data?['accountName'] as String? ??
          data?['displayName'] as String?,
      displayName: data?['displayName'] as String?,
      photoUrl: data?['photoUrl'] as String?,
      role: role,
      patientProfileComplete: data?['patientProfileComplete'] == true,
    );
  }
}
