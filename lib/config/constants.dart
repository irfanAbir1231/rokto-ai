class AppConstants {
  // Storage keys
  static const String userRoleKey = 'user_role';
  static const String userIdKey = 'user_id';
  static const String workflowStateKey = 'workflow_state_v1';
  static const String authTokenKey = 'auth_token';
  static const String lastSyncKey = 'last_sync_timestamp';
  static const String userProfileCompleteKey = 'user_profile_complete';

  // Error messages
  static const String networkErrorMessage =
      'Network error. Please check your connection.';
  static const String serverErrorMessage =
      'Server error. Please try again later.';
  static const String timeoutErrorMessage =
      'Request timed out. Please try again.';
  static const String validationErrorMessage =
      'Please check your input and try again.';
  static const String unknownErrorMessage =
      'Something went wrong. Please try again.';

  // Success messages
  static const String operationSuccessMessage =
      'Operation completed successfully';
  static const String savedSuccessMessage = 'Changes saved successfully';
  static const String deletedSuccessMessage = 'Deleted successfully';

  // UI
  static const double defaultPadding = 20.0;
  static const double defaultBorderRadius = 12.0;
  static const double defaultElevation = 2.0;

  // Distance
  static const double maxSearchRadiusKm = 50.0;
  static const double defaultSearchRadiusKm = 10.0;

  // Time
  static const Duration requestTimeout = Duration(seconds: 30);
  static const Duration cacheExpiration = Duration(hours: 24);
}

class ErrorMessages {
  static const String invalidPhoneNumber = 'Please enter a valid phone number';
  static const String invalidEmail = 'Please enter a valid email address';
  static const String invalidAge = 'Age must be between 18 and 70';
  static const String invalidUnits = 'Units must be between 1 and 5';
  static const String fieldRequired = 'This field is required';
  static const String passwordMismatch = 'Passwords do not match';
  static const String weakPassword = 'Password must be at least 6 characters';

  static const String noRequestsFound = 'No blood requests found';
  static const String noDonorsFound = 'No matching donors found';
  static const String noHistoryFound = 'No history found';
  static const String noInventoryFound = 'No inventory data found';
}
