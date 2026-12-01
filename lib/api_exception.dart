import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDioException(DioException exception) {
    final response = exception.response;
    final responseData = response?.data;
    if (responseData is Map<String, dynamic>) {
      final errors = responseData['errors'];
      if (errors is List && errors.isNotEmpty) {
        final firstError = errors.first;
        if (firstError is Map<String, dynamic>) {
          final detail = firstError['detail'];
          if (detail is String && detail.isNotEmpty) {
            return ApiException(detail, statusCode: response?.statusCode);
          }
        }
      }
    }

    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.sendTimeout:
        return const ApiException('Sending the request took too long.');
      case DioExceptionType.receiveTimeout:
        return const ApiException('The server took too long to respond.');
      case DioExceptionType.transformTimeout:
        return const ApiException('Processing the response took too long.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ApiException('Secure connection failed.');
      case DioExceptionType.badResponse:
        return _fromStatusCode(response?.statusCode);
      case DioExceptionType.unknown:
        return const ApiException('Something went wrong. Please try again.');
    }
  }

  factory ApiException._fromStatusCode(int? code) {
    switch (code) {
      case 400:
        return ApiException(
          'Bad request. Check the filters and page size.',
          statusCode: code,
        );
      case 406:
        return ApiException(
          'The server cannot return the requested format (406).',
          statusCode: code,
        );
      case 401:
        return ApiException('Unauthorized. Please log in again.', statusCode: code);
      case 403:
        return ApiException(
          "You don't have permission to do this.",
          statusCode: code,
        );
      case 404:
        return ApiException('Requested data was not found.', statusCode: code);
      case 429:
        return ApiException(
          'Too many requests. Slow down a little.',
          statusCode: code,
        );
      case 500:
      case 502:
      case 503:
        return ApiException('Server error. Please try again later.', statusCode: code);
      default:
        return ApiException('Unexpected error ($code).', statusCode: code);
    }
  }

  @override
  String toString() => message;
}
