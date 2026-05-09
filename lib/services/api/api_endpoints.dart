class ApiEndpoints {
  static const String baseUrl = 'api.roktoai.com';

  // Auth endpoints
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String verifyOtp = '/auth/verify-otp';

  // Blood Request endpoints
  static const String requests = '/requests';
  static const String requestDetail = '/requests/{id}';
  static const String createRequest = '/requests';
  static const String updateRequest = '/requests/{id}';
  static const String requestsByHospital = '/hospitals/{hospitalId}/requests';
  static const String requestsByPatient = '/patients/{patientId}/requests';

  // Donor endpoints
  static const String donors = '/donors';
  static const String donorDetail = '/donors/{id}';
  static const String registerDonor = '/donors/register';
  static const String searchDonors = '/donors/search';
  static const String donorAvailability = '/donors/{id}/availability';

  // Hospital endpoints
  static const String hospitals = '/hospitals';
  static const String hospitalDetail = '/hospitals/{id}';
  static const String hospitalProfile = '/hospitals/profile';
  static const String hospitalInventory = '/hospitals/{id}/inventory';
  static const String hospitalStaff = '/hospitals/{id}/staff';

  // Inventory endpoints
  static const String inventory = '/inventory';
  static const String inventoryMovements = '/inventory/movements';
  static const String inventoryByHospital = '/hospitals/{hospitalId}/inventory';

  // Patient endpoints
  static const String patients = '/patients';
  static const String patientDetail = '/patients/{id}';
  static const String patientRequests = '/patients/{id}/requests';

  // Hospital registration endpoint
  static const String registerHospital = '/hospitals/register';

  // Donation endpoints
  static const String donations = '/donations';
  static const String donationHistory = '/donations/history';

  // Thalassemia / Recurring Donation endpoints
  static const String recurringRequests = '/thalassemia/requests';
  static const String recurringRequestDetail = '/thalassemia/requests/{id}';
  static const String recurringRequestsByPatient =
      '/thalassemia/patients/{patientId}/requests';
  static const String joinGroup =
      '/thalassemia/requests/{requestId}/commitments';
  static const String leaveGroup =
      '/thalassemia/requests/{requestId}/commitments/{donorId}';
  static const String groupSchedule =
      '/thalassemia/requests/{requestId}/schedule';
  static const String donorCommitments = '/thalassemia/donors/{donorId}/commitments';

  static String replacePath(String path, Map<String, String> params) {
    String result = path;
    params.forEach((key, value) {
      result = result.replaceAll('{$key}', value);
    });
    return result;
  }
}
