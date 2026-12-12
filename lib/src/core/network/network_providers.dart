import 'package:dailycash/src/core/config/api_config.dart';
import 'package:dailycash/src/core/network/api_client.dart';
import 'package:dailycash/src/core/network/network_config.dart';
import 'package:dailycash/src/core/network/token_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Overridden in main.dart with the real TokenStorage implementation.
final tokenStorageProvider = Provider<TokenStorage>((ref) {
  throw UnimplementedError(
    'tokenStorageProvider must be overridden in ProviderScope',
  );
});

final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);

  final dio = const NetworkConfig(
    baseUrl: ApiConfig.apiBasePath,
    defaultHeaders: ApiConfig.defaultHeaders,
    connectTimeout: ApiConfig.connectTimeout,
    receiveTimeout: ApiConfig.receiveTimeout,
  ).createDio();

  return ApiClient(dio: dio, tokenStorage: tokenStorage);
});
