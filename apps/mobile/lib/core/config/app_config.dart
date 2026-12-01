import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppFlavor { dev, prod }

/// Thrown at startup when `config/<flavor>.json` misses a value or holds a bad one.
class InvalidAppConfigError extends Error {
  InvalidAppConfigError(this.message);

  final String message;

  @override
  String toString() => 'InvalidAppConfigError: $message';
}

/// Values passed at build time with `--dart-define-from-file=config/<flavor>.json`.
class AppConfig {
  const AppConfig({
    required this.flavor,
    required this.apiBaseUrl,
    this.googleServerClientId = '',
    this.useSampleLeaderboard = false,
  });

  /// Validates raw values and fails fast, so a bad build never reaches a screen.
  factory AppConfig.fromValues({
    required String flavor,
    required String apiBaseUrl,
    String googleServerClientId = '',
    bool useSampleLeaderboard = false,
  }) {
    final parsedFlavor = AppFlavor.values.asNameMap()[flavor];
    if (parsedFlavor == null) {
      throw InvalidAppConfigError(
        'flavor must be one of ${AppFlavor.values.map((f) => f.name)}, got "$flavor". '
        'Run with --dart-define-from-file=config/<flavor>.json',
      );
    }
    final parsedUrl = Uri.tryParse(apiBaseUrl);
    if (apiBaseUrl.isEmpty ||
        parsedUrl == null ||
        !parsedUrl.hasScheme ||
        parsedUrl.host.isEmpty) {
      throw InvalidAppConfigError(
        'apiBaseUrl must be an absolute URL, got "$apiBaseUrl"',
      );
    }
    if (googleServerClientId.isNotEmpty &&
        !googleServerClientId.endsWith('.apps.googleusercontent.com')) {
      throw InvalidAppConfigError(
        'googleServerClientId must be a web OAuth client id '
        '(…apps.googleusercontent.com), got "$googleServerClientId"',
      );
    }
    return AppConfig(
      flavor: parsedFlavor,
      apiBaseUrl: apiBaseUrl,
      googleServerClientId: googleServerClientId,
      useSampleLeaderboard: useSampleLeaderboard,
    );
  }

  /// Reads the compile-time values. They are empty strings when the define file was not passed.
  factory AppConfig.fromEnvironment() => AppConfig.fromValues(
    flavor: const String.fromEnvironment('flavor'),
    apiBaseUrl: const String.fromEnvironment('apiBaseUrl'),
    googleServerClientId: const String.fromEnvironment('googleServerClientId'),
    useSampleLeaderboard: const bool.fromEnvironment('useSampleLeaderboard'),
  );

  final AppFlavor flavor;
  final String apiBaseUrl;

  /// Our **web** OAuth client id. Google puts it in the ID token's `aud`, which the backend
  /// checks against `GOOGLE_CLIENT_IDS` (ADR-0017). Empty until the owner creates the clients.
  final String googleServerClientId;

  /// Development only: the ranking shows made-up players, so its design can be judged before
  /// the dev database holds enough real ones (PO, 2026-12-01). Ignored in the prod flavor.
  final bool useSampleLeaderboard;

  bool get isDevFlavor => flavor == AppFlavor.dev;

  bool get showsSampleLeaderboard => isDevFlavor && useSampleLeaderboard;

  bool get isGoogleSignInConfigured => googleServerClientId.isNotEmpty;
}

/// Overridden in `main.dart` with the validated config; tests override it with their own.
final appConfigProvider = Provider<AppConfig>(
  (ref) => throw UnimplementedError('appConfigProvider must be overridden'),
);
