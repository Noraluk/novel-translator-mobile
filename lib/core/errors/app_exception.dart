sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends AppException {
  const NetworkException(super.message, {this.statusCode, this.code});

  final int? statusCode;

  /// Machine-readable error code from the API's `error.code` field
  /// (e.g. `duplicate_novel_url`), when present. Lets the presentation
  /// layer branch on the specific failure instead of matching messages.
  final String? code;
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
