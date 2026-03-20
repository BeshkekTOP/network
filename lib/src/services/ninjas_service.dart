import 'package:dio/dio.dart';

import '../models/dog_breed.dart';
import '../network/ninjas_dio_client.dart';

class NinjasApiException implements Exception {
  const NinjasApiException({
    required this.message,
    this.statusCode,
    this.body,
  });

  final String message;
  final int? statusCode;
  final dynamic body;

  @override
  String toString() => 'NinjasApiException($statusCode): $message';
}

class NinjasService {
  NinjasService({required NinjasDioClient client}) : _dio = client.dio;

  final Dio _dio;

  Future<List<String>> fetchFacts({required int limit}) async {
    try {
      final response = await _dio.get(
        '/v1/facts',
        queryParameters: {'limit': limit},
      );

      return _parseFacts(response.data);
    } on DioException catch (e) {
      throw _toNinjasApiException(e);
    }
  }

  Future<List<DogBreed>> searchDogs({String? name}) async {
    try {
      final response = await _dio.get(
        '/v1/dogs',
        queryParameters: {
          if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        },
      );

      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(DogBreed.fromJson)
            .toList();
      }

      // Иногда API может вернуть не список (например, ошибку/неожиданный формат).
      if (data is Map<String, dynamic>) {
        return data.entries
            .map((e) => e.value)
            .whereType<Map<String, dynamic>>()
            .map(DogBreed.fromJson)
            .toList();
      }

      return <DogBreed>[];
    } on DioException catch (e) {
      throw _toNinjasApiException(e);
    }
  }

  NinjasApiException _toNinjasApiException(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;

    // Попробуем достать сообщение из типичных форматов ошибок.
    String message = 'Network error';
    if (e.message != null && e.message!.isNotEmpty) {
      message = e.message!;
    }

    if (data is Map<String, dynamic>) {
      final possible = [
        data['message'],
        data['error'],
        data['errors'],
      ];
      for (final v in possible) {
        if (v is String && v.trim().isNotEmpty) {
          message = v.trim();
          break;
        }
      }
    }

    return NinjasApiException(
      message: message,
      statusCode: statusCode,
      body: data,
    );
  }

  List<String> _parseFacts(dynamic data) {
    if (data is List) {
      return data.map((e) => _factToString(e)).toList();
    }

    if (data is Map) {
      // Часто факты бывают строками или объектами; пробуем ключи по смыслу.
      final keys = const ['facts', 'data', 'result', 'fact'];
      for (final key in keys) {
        final v = data[key];
        if (v != null) {
          final parsed = _parseFacts(v);
          if (parsed.isNotEmpty) return parsed;
        }
      }
      return [_factToString(data)];
    }

    return <String>[data?.toString() ?? ''];
  }

  String _factToString(dynamic item) {
    if (item == null) return '';
    if (item is String) return item;
    if (item is Map) {
      final possibleKeys = const ['fact', 'text', 'definition', 'value'];
      for (final key in possibleKeys) {
        final v = item[key];
        if (v is String && v.trim().isNotEmpty) return v.trim();
        if (v is num) return v.toString();
      }
      return item.toString();
    }
    return item.toString();
  }
}

