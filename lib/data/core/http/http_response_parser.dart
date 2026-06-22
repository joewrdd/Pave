import 'package:dio/dio.dart' as dio;

import 'package:pave/data/core/models/standard_response.dart';
import 'package:pave/data/core/status_code_mapper.dart';
import 'package:pave/infra/logging/logger.dart';
import 'package:pave/utils/error/app_exception.dart';

/// Parses Dio responses, mapping errors to typed [AppException]s.
class HttpResponseParser {
  const HttpResponseParser();

  dynamic processResponse(dio.Response<dynamic> response) {
    final statusCode = response.statusCode;
    if (statusCode == 200 || statusCode == 201) {
      return _parseSuccessResponse(response);
    }
    throw StatusCodeMapper.fromStatusCode(
      statusCode,
      responseData: response.data,
      retryAfter: StatusCodeMapper.parseRetryAfter(
        response.headers.value('retry-after'),
      ),
    );
  }

  dynamic _parseSuccessResponse(dio.Response<dynamic> response) {
    try {
      final standardResponse = StandardResponse<dynamic>.fromJson(
        response.data as Map<String, dynamic>,
        (data) => data,
      );
      if (!standardResponse.success) {
        throw ValidationException(
          standardResponse.message,
          userMessage: standardResponse.message,
        );
      }
      return standardResponse.data;
    } catch (e) {
      if (e is AppException) rethrow;
      Log.warning(
        'API response does not match StandardResponse contract. '
        'Path: ${response.requestOptions.path}, Error: $e. '
        'Falling back to raw response.',
        'HttpResponseParser',
      );
      return response.data;
    }
  }

  AppException mapDioError(dio.DioException e) {
    if (e.type == dio.DioExceptionType.cancel) {
      return const NetworkException(
        'Request cancelled',
        userMessage: 'Request was cancelled.',
        code: 'CANCELLED',
      );
    }
    if (e.type == dio.DioExceptionType.connectionTimeout ||
        e.type == dio.DioExceptionType.sendTimeout ||
        e.type == dio.DioExceptionType.receiveTimeout) {
      return const TimeoutException();
    }
    if (e.type == dio.DioExceptionType.connectionError) {
      return NoInternetException(originalException: e);
    }
    if (e.response != null) {
      try {
        processResponse(e.response!);
        return ServerException(
          message: 'Unexpected response',
          statusCode: e.response?.statusCode,
          originalException: e,
        );
      } catch (processed) {
        if (processed is AppException) return processed;
        return NetworkException(
          'Error processing response: $processed',
          originalException: e,
        );
      }
    }
    return NetworkException(
      'Network error: ${e.message}',
      userMessage:
          'A network error occurred. Please check your connection.',
      originalException: e,
    );
  }
}
