import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'network_service.dart';

class DioClient {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static final FlutterSecureStorage storage = const FlutterSecureStorage();

  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            sendTimeout: const Duration(seconds: 10),
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              final token = await storage.read(key: 'access_token');

              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }

              handler.next(options);
            },
          ),
        );

  /// Check backend health status: GET /api/v1/health
  static Future<Response> checkHealth() async {
    final quality = await NetworkService.instance.checkConnectivity();
    if (quality == NetworkQuality.offline) {
      throw const NetworkException(NetworkService.noInternetMessage);
    }
    try {
      return await dio.get('/api/v1/health');
    } on DioException catch (e) {
      throw NetworkService.mapDioException(e);
    }
  }
}
