// ============================================================
// [Domain Layer] Failure Types
//
// Sealed class hierarchy representing all possible domain failures.
// Used as the error channel in repository return types.
//
// Why sealed classes instead of exceptions?
// Exceptions are flow-control mechanisms; Failures are value types.
// Returning a Failure as part of a record ({T? value, Failure? failure})
// forces the caller to handle the error path explicitly at compile time,
// unlike try/catch which can be silently omitted.
//
// Why not use Either<Failure, T> (fpdart/dartz)?
// Records ({T? value, Failure? failure}) are idiomatic Dart 3 and avoid
// adding a functional-programming dependency. The trade-off is slightly
// less expressive composition, but better readability for a team
// not familiar with fp-patterns.
// ============================================================

/// Base class for all domain failures.
///
/// All concrete failure types must extend [Failure].
/// The [message] is human-readable for debugging — it should NOT
/// be displayed directly to users (use localized UI strings instead).
sealed class Failure {
  const Failure(this.message);

  /// Developer-facing description of what went wrong.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Failures originating from local database operations (Isar).
///
/// Thrown when: Isar cannot open, a write fails, or a query errors.
final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

/// Failures from remote AI API calls (Gemini Pro/Flash).
///
/// Includes network timeouts, 4xx/5xx responses, and malformed responses.
final class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Failure when the monthly AI budget ($10 USD) is exceeded.
///
/// When this is returned, the [AiRepositoryImpl] MUST route the request
/// to on-device Gemma Nano. If Gemma is also unavailable, the feature
/// is disabled and the UI shows the budget-exceeded state.
final class BudgetExceededFailure extends Failure {
  const BudgetExceededFailure()
      : super(
          'Monthly AI budget of \$10.00 USD has been reached. '
          'Using on-device AI only.',
        );
}

/// Failure when on-device AI (Gemma Nano) is unavailable.
///
/// Reasons include: model not downloaded, device not supported,
/// or insufficient RAM. The [message] carries the specific reason.
final class LocalAIUnavailableFailure extends Failure {
  const LocalAIUnavailableFailure(super.message);
}

/// Failure for unexpected or unclassified errors.
///
/// Use this as a catch-all when no specific failure type applies.
/// Always include enough context in [message] to diagnose the issue.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
