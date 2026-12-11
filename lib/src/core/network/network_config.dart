import 'package:dio/dio.dart';

class NetworkConfig {
  const NetworkConfig({
    required this.baseUrl,
    required this.defaultHeaders,
    required this.connectTimeout,
    required this.receiveTimeout,
  });

  final String baseUrl;
  final Map<String, String> defaultHeaders;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  Dio createDio() {
    final options = BaseOptions(
      baseUrl: baseUrl,
      headers: defaultHeaders,
      connectTimeout: connectTimeout,
      receiveTimeout: receiveTimeout,
      responseType: ResponseType.json,
    );
    return Dio(options);
  }
}
