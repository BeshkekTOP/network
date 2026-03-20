import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import 'api_token_interceptor.dart';

/// Dio client preconfigured for `https://api.api-ninjas.com`.
class NinjasDioClient {
  NinjasDioClient({
    required ValueListenable<String?> token,
  }) : dio = Dio(
          BaseOptions(
            baseUrl: 'https://api.api-ninjas.com',
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 20),
            // Ninjas returns JSON; Dio will decode it automatically.
            responseType: ResponseType.json,
          ),
        ) {
    // Adds auth token automatically for every request.
    dio.interceptors.add(ApiTokenInterceptor(token: token));

    // Logs requests/responses to help you debug networking.
    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        compact: true,
        enabled: kDebugMode,
      ),
    );
  }

  final Dio dio;
}

