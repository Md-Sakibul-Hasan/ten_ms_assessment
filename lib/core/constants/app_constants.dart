/// App-wide constants that are not environment specific.
abstract final class AppConstants {
  /// Artificial latency used by the mock API so loading states stay visible.
  static const Duration mockNetworkDelay = Duration(seconds: 5);

  /// How long transient feedback (e.g. snackbars) stays on screen.
  static const Duration feedbackDuration = Duration(seconds: 4);
}
