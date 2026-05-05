import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:core_configuration/core_configuration.dart';
import 'package:core/core.dart';

part 'core_providers.g.dart';

/// Provides the environment configuration
@Riverpod(keepAlive: true)
EnvironmentConfig environmentConfig(Ref ref) {
  return EnvironmentConfig.current;
}

/// Provides the local storage service
@Riverpod(keepAlive: true)
Future<LocalStorageService> localStorageService(Ref ref) async {
  final service = LocalStorageService();
  await service.init();
  return service;
}

/// Provides the secure storage service
@Riverpod(keepAlive: true)
SecureStorageService secureStorageService(Ref ref) {
  return SecureStorageService();
}

/// Provides the DioClient configured with environment settings
@Riverpod(keepAlive: true)
DioClient dioClient(Ref ref) {
  final config = ref.watch(environmentConfigProvider);

  return DioClient(
    baseUrl: config.apiBaseUrl,
    connectTimeout: Duration(seconds: config.apiTimeout),
    receiveTimeout: Duration(seconds: config.apiTimeout),
    sendTimeout: Duration(seconds: config.apiTimeout),
  );
}
