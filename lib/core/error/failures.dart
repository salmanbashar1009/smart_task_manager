import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

abstract class AppFailure {
  final String message;
  const AppFailure(this.message);
}

class NetworkFailure extends AppFailure {
  const NetworkFailure(super.message);
}

class ServerFailure extends AppFailure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});
}

class AuthFailure extends AppFailure {
  const AuthFailure(super.message);
}

class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message);
}

class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message);
}

class UnknownFailure extends AppFailure {
  const UnknownFailure(super.message);
}

typedef AppResult<T> = Either<AppFailure, T>;
typedef AppFuture<T> = Future<AppResult<T>>;

AppFailure mapDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return const NetworkFailure('Connection timed out. Please check your network.');
    case DioExceptionType.connectionError:
      return const NetworkFailure('No internet connection. Please try again.');
    case DioExceptionType.badResponse:
      final status = e.response?.statusCode;
      final data = e.response?.data;
      final msg = _extractMessage(data) ?? e.message ?? 'Server error';
      if (status == 401) return AuthFailure(msg);
      if (status == 403) return const AuthFailure('You don\'t have permission for this action.');
      if (status == 404) return NotFoundFailure(msg);
      if (status == 422) return ValidationFailure(msg);
      return ServerFailure(msg, statusCode: status);
    default:
      return UnknownFailure(e.message ?? 'An unknown error occurred');
  }
}

String? _extractMessage(dynamic data) {
  if (data == null) return null;
  if (data is Map) {
    return data['detail']?.toString() ?? data['message']?.toString();
  }
  return data.toString();
}
