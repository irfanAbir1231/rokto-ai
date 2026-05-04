abstract class ApiClient {
  Future<T> get<T>(
    String endpoint, {
    Map<String, String>? headers,
    T Function(Map<String, dynamic>)? fromJson,
  });

  Future<T> post<T>(
    String endpoint, {
    required Map<String, dynamic> body,
    Map<String, String>? headers,
    T Function(Map<String, dynamic>)? fromJson,
  });

  Future<T> put<T>(
    String endpoint, {
    required Map<String, dynamic> body,
    Map<String, String>? headers,
    T Function(Map<String, dynamic>)? fromJson,
  });

  Future<T> delete<T>(
    String endpoint, {
    Map<String, String>? headers,
    T Function(Map<String, dynamic>)? fromJson,
  });

  Future<List<T>> getList<T>(
    String endpoint, {
    Map<String, String>? headers,
    required T Function(Map<String, dynamic>) fromJson,
  });
}
