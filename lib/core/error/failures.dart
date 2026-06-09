import 'package:dio/dio.dart';

// domain-level failures — these are what cubits/usecases work with
abstract class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Session expired. Please log in again.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong.']);
}

// maps dio exceptions to our domain failures
Failure dioToFailure(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionError:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return const NetworkFailure();
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode;
      if (code == 401) return const AuthFailure();
      final msg = e.response?.data?['message'] ?? 'Server error ($code).';
      return ServerFailure(msg, statusCode: code);
    default:
      return const UnknownFailure();
  }
}
