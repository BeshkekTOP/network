import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor that automatically injects an API token into request headers.
///
/// The header name required by api-ninjas: `X-Api-Key`.
class ApiTokenInterceptor extends Interceptor {
  ApiTokenInterceptor({
    required ValueListenable<String?> token,
    String headerName = 'X-Api-Key',
  })  : _token = token,
        _headerName = headerName;

  final ValueListenable<String?> _token;
  final String _headerName;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    final token = _token.value;
    if (token != null && token.isNotEmpty) {
      options.headers[_headerName] = token;
    }
    handler.next(options);
  }
}

