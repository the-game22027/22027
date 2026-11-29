import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/router.dart';
import 'package:the_game/core/models/stored_session.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/account/account_routes.dart';

import '../helpers/in_memory_token_storage.dart';

void main() {
  group('a player without a username (ADR-0031)', () {
    final needsSetup = AsyncData<StoredSession?>(
      testSession.copyWithNeedsProfileSetup(true),
    );

    String? redirectFrom(String location) => findRedirectForSession(
      session: needsSetup,
      location: location,
      isDevFlavor: false,
    );

    test('is sent to the setup screen from anywhere signed in', () {
      for (final location in [
        AppRoutes.splash,
        AppRoutes.signIn,
        AppRoutes.home,
        AppRoutes.account,
      ]) {
        expect(redirectFrom(location), playerCardSetupRoute);
      }
    });

    test('stays on the setup screen and can still open the public ones', () {
      expect(redirectFrom(playerCardSetupRoute), isNull);
      expect(redirectFrom(AppRoutes.settings), isNull);
    });

    test('goes on as usual once the username is chosen', () {
      expect(
        findRedirectForSession(
          session: AsyncData<StoredSession?>(testSession),
          location: AppRoutes.home,
          isDevFlavor: false,
        ),
        isNull,
      );
    });
  });
}
