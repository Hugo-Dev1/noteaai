// ============================================================
// [Core Layer] Custom Exception Types
//
// Infrastructure exceptions are thrown by datasources and caught
// by repository implementations, which convert them into domain
// [Failure] types. Exceptions NEVER cross the repository boundary.
//
// Why separate exceptions from failures?
// Exceptions are Dart's mechanism for unexpected error propagation
// across call stacks (try/catch). Failures are value types returned
// intentionally as part of the API contract. Having both enables:
//   - Clear datasource error signaling via exceptions
//   - Explicit error handling at the repository boundary
//   - Zero raw exceptions reaching the UI layer
// ============================================================

/// Thrown when an Isar database operation fails.
///
/// Caught in repository implementations and converted to [DatabaseFailure].
class DatabaseException implements Exception {
  const DatabaseException(this.message);

  final String message;

  @override
  String toString() => 'DatabaseException: $message';
}

/// Thrown when a Gemini API call fails.
///
/// Includes HTTP errors, timeout, and malformed response.
/// Caught in [AiRepositoryImpl] and converted to [NetworkFailure].
class NetworkException implements Exception {
  const NetworkException(this.message, {this.statusCode});

  final String message;

  /// HTTP status code if available (null for timeout/DNS errors).
  final int? statusCode;

  @override
  String toString() => 'NetworkException($statusCode): $message';
}

/// Thrown when the Gemma Nano model is not ready for inference.
///
/// Reasons: model not downloaded, insufficient device RAM,
/// or the flutter_gemma plugin is not properly initialized.
class LocalAIException implements Exception {
  const LocalAIException(this.message);

  final String message;

  @override
  String toString() => 'LocalAIException: $message';
}
