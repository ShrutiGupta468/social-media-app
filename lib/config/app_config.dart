class AppConfig {
  /// Toggle this flag to switch between Local Mock Data Mode and Real Firebase Backend Mode.
  /// Set to [false] for local testing without Firebase configuration.
  /// Set to [true] when Firebase is configured (google-services.json/GoogleService-Info.plist added).
  static const bool useFirebase = false;

  static const String appName = 'VibeNet';
  static const String appVersion = '1.0.0';

  /// Artificial network delay for simulated operations in Mock Mode
  static const Duration mockDelay = Duration(milliseconds: 600);
}
