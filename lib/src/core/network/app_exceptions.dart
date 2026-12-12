import 'package:dio/dio.dart';

class AppException implements Exception {
  const AppException({required this.message, this.statusCode});

  factory AppException.fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutException();

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        final serverMessage = _extractMessage(data);

        return switch (statusCode) {
          400 => BadRequestException(serverMessage ?? 'Bad request'),
          401 => UnauthorizedException(serverMessage),
          403 => const ForbiddenException(),
          404 => NotFoundException(serverMessage ?? 'Resource not found'),
          409 => ConflictException(serverMessage ?? 'Conflict'),
          422 => ValidationException(serverMessage ?? 'Validation failed'),
          429 => const RateLimitException(),
          _ => ServerException(
              serverMessage ?? 'Server error (${statusCode ?? 'unknown'})',
              statusCode: statusCode,
            ),
        };

      case DioExceptionType.connectionError:
        return const NetworkException();

      case DioExceptionType.cancel:
        return const CancelledException();

      case DioExceptionType.badCertificate:
        return const AppException(message: 'SSL certificate error');

      case DioExceptionType.unknown:
        if (error.message?.contains('SocketException') ?? false) {
          return const NetworkException();
        }
        return AppException(message: error.message ?? 'An error occurred');
    }
  }

  final String message;
  final int? statusCode;

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'];
      if (msg is String) return msg;
      if (msg is List && msg.isNotEmpty) return msg.first.toString();
      final err = data['error'];
      if (err is String) return err;
      return data['detail'] as String?;
    }
    return null;
  }

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException()
      : super(message: 'No internet connection. Please check your network.');
}

class TimeoutException extends AppException {
  const TimeoutException()
      : super(message: 'Request timed out. Please try again.');
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([String? message])
      : super(
          message: message ?? 'Session expired. Please log in again.',
          statusCode: 401,
        );
}

class ForbiddenException extends AppException {
  const ForbiddenException()
      : super(
          message: 'You don\'t have permission to perform this action.',
          statusCode: 403,
        );
}

class NotFoundException extends AppException {
  const NotFoundException(String message)
      : super(message: message, statusCode: 404);
}

class BadRequestException extends AppException {
  const BadRequestException(String message)
      : super(message: message, statusCode: 400);
}

class ConflictException extends AppException {
  const ConflictException(String message)
      : super(message: message, statusCode: 409);
}

class ValidationException extends AppException {
  const ValidationException(String message)
      : super(message: message, statusCode: 422);
}

class ServerException extends AppException {
  const ServerException(String message, {super.statusCode})
      : super(message: message);
}

class RateLimitException extends AppException {
  const RateLimitException()
      : super(message: 'Too many requests. Please slow down.', statusCode: 429);
}

class CancelledException extends AppException {
  const CancelledException() : super(message: 'Request cancelled.');
}
