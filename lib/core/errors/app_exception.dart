sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends AppException {
  const NetworkException(super.message, {this.statusCode});

  final int? statusCode;
}

class AuthException extends AppException {
  const AuthException(super.message);
}

class CancelledByUserException extends AppException {
  const CancelledByUserException() : super('Cancelled by user');
}

class TranslationException extends AppException {
  const TranslationException(super.message);
}
