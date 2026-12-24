import 'package:equatable/equatable.dart';

/// Base exception for all application errors.
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic stackTrace;

  AppException(this.message, {this.code, this.stackTrace});

  @override
  String toString() => 'AppException$code: $message';
}

/// Thrown when a financial operation fails (calculation, validation).
class FinancialException extends AppException {
  FinancialException(super.message, {super.code, super.stackTrace});
}

/// Thrown when database operations fail.
class DatabaseException extends AppException {
  DatabaseException(super.message, {super.code, super.stackTrace});
}

/// Thrown when authentication (PIN / biometric) fails.
class AuthenticationException extends AppException {
  AuthenticationException(super.message, {super.code, super.stackTrace});
}

/// Thrown when notification operations fail.
class NotificationException extends AppException {
  NotificationException(super.message, {super.code, super.stackTrace});
}

/// Thrown when AI / analysis operations fail.
class AnalysisException extends AppException {
  AnalysisException(super.message, {super.code, super.stackTrace});
}

/// Result type for operations that can succeed or fail.
abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

/// A generic failure wrapping an [AppException].
class AppFailure extends Failure {
  const AppFailure(super.message, {super.code});
}

/// A failure with no specific error (e.g. empty result).
class EmptyFailure extends Failure {
  const EmptyFailure() : super('No data available', code: 'EMPTY');
}

/// A failure when the device is offline.
class OfflineFailure extends Failure {
  const OfflineFailure() : super('Device is offline', code: 'OFFLINE');
}

/// A failure when the user is not authenticated.
class UnauthenticatedFailure extends Failure {
  const UnauthenticatedFailure()
      : super('User not authenticated', code: 'UNAUTHENTICATED');
}
