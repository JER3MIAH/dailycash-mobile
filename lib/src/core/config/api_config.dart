abstract final class ApiConfig {
  // Switch to your production URL before shipping.
  static const String baseUrl = 'http://localhost:3001';
  static const String apiBasePath = '$baseUrl/api';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}
