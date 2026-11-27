/// Route paths, shared so features can navigate without importing each other.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const signIn = '/sign-in';

  /// Registered only in the dev flavor.
  static const devSignIn = '/dev-sign-in';
  static const home = '/home';
  static const account = '/account';
  static const accountProfile = '/account/profile';
  static const accountSessions = '/account/sessions';
  static const serverStatus = '/server-status';
  static const settings = '/settings';

  /// A room link `https://<links host>/r/<code>` opened from outside (`03` §3.6). The router
  /// keeps the code and goes home; the battles feature joins the room.
  static const roomLink = '/r/:code';
}
