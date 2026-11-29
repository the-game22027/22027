import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/router.dart';
import 'package:the_game/core/models/stored_session.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/account/account_routes.dart';

import '../helpers/in_memory_token_storage.dart';

void main() {
  const signedOut = AsyncData<StoredSession?>(null);
  final signedIn = AsyncData<StoredSession?>(testSession);

  String? redirect(AsyncValue<StoredSession?> session, String location) =>
      findRedirectForSession(
        session: session,
        location: location,
        isDevFlavor: false,
      );

  test('a signed-out player can open both password screens', () {
    expect(redirect(signedOut, passwordSignInRoute), isNull);
    expect(redirect(signedOut, passwordRegisterRoute), isNull);
  });

  test('signing in with a password goes home', () {
    expect(redirect(signedIn, passwordSignInRoute), AppRoutes.home);
  });

  test('a new password account goes on to the player card', () {
    expect(redirect(signedIn, passwordRegisterRoute), playerCardSetupRoute);
  });
}
