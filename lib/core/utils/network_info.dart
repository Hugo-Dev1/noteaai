// ============================================================
// [Core Layer] NetworkInfo
//
// Abstraction for checking internet connectivity status.
// Used by [AiRepositoryImpl] to decide between cloud and on-device AI
// before making a network call.
//
// Why an abstract interface instead of a concrete class?
// Tests can inject a [MockNetworkInfo] that returns a fixed value,
// eliminating the need for real network access in unit tests.
//
// NOTE: Full implementation (using connectivity_plus package) is
// deferred to Phase 2 to keep Phase 1 dependencies minimal.
// ============================================================

/// Contract for network connectivity checks.
///
/// Implemented by [NetworkInfoImpl] in Phase 2 using connectivity_plus.
abstract interface class NetworkInfo {
  /// Returns true if the device has an active internet connection.
  Future<bool> get isConnected;
}

/// Placeholder implementation that always reports connectivity.
///
/// Replaced in Phase 2 with a real implementation using connectivity_plus.
/// This stub allows the architecture to compile without adding
/// the connectivity_plus package as a dependency in Phase 1.
class NetworkInfoImpl implements NetworkInfo {
  const NetworkInfoImpl();

  /// TODO (Phase 2): Implement using connectivity_plus.
  /// Use `Connectivity().checkConnectivity()` and map the result.
  @override
  Future<bool> get isConnected async => true;
}
