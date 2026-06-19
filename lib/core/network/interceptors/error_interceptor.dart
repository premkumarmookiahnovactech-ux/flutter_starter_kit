import 'package:dio/dio.dart';
import '../../error/failures.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final failure = _mapError(err);
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: failure,
        message: failure.message,
        type: err.type,
        response: err.response,
      ),
    );
  }

  Failure _mapError(DioException err) {
    return switch (err.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.connectionTimeout =>
        const NetworkFailure(),
      DioExceptionType.badResponse => _mapStatusCode(err.response?.statusCode),
      _ => UnknownFailure(err.message ?? 'Unknown error'),
    };
  }

  Failure _mapStatusCode(int? code) {
    return switch (code) {
      401 => const UnauthorizedFailure(),
      403 => const ServerFailure('Forbidden', statusCode: 403),
      404 => const ServerFailure('Not found', statusCode: 404),
      422 => const ValidationFailure('Validation failed'),
      500 => const ServerFailure('Internal server error', statusCode: 500),
      _ => ServerFailure('Server error', statusCode: code),
    };
  }
}
