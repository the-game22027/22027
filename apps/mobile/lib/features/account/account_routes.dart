import 'package:go_router/go_router.dart';

import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/account/presentation/views/account_screen.dart';
import 'package:the_game/features/account/presentation/views/dev_sign_in_screen.dart';
import 'package:the_game/features/account/presentation/views/password_register_screen.dart';
import 'package:the_game/features/account/presentation/views/password_sign_in_screen.dart';
import 'package:the_game/features/account/presentation/views/player_card_setup_screen.dart';
import 'package:the_game/features/account/presentation/views/profile_screen.dart';
import 'package:the_game/features/account/presentation/views/sessions_screen.dart';
import 'package:the_game/features/account/presentation/views/sign_in_screen.dart';

/// First-time player card setup path owned by the account feature.
const playerCardSetupRoute = '/account/setup';

/// Username + password sign-in and sign-up (ADR-0031); open while signed out.
const passwordSignInRoute = '/sign-in/password';
const passwordRegisterRoute = '/sign-in/register';

/// The account tab (Neon's track, screens-plan §3.3).
final List<RouteBase> accountTabRoutes = [
  GoRoute(
    path: AppRoutes.me,
    builder: (context, state) => const AccountScreen(),
  ),
];

/// Sign-in and the account screens pushed over the tabs. Dev sign-in exists only in the dev flavor.
List<RouteBase> buildAccountRoutes({required bool isDevFlavor}) => [
  GoRoute(
    path: AppRoutes.signIn,
    builder: (context, state) => const SignInScreen(),
  ),
  GoRoute(
    path: passwordSignInRoute,
    builder: (context, state) => const PasswordSignInScreen(),
  ),
  GoRoute(
    path: passwordRegisterRoute,
    builder: (context, state) => const PasswordRegisterScreen(),
  ),
  if (isDevFlavor)
    GoRoute(
      path: AppRoutes.devSignIn,
      builder: (context, state) => const DevSignInScreen(),
    ),
  GoRoute(
    path: AppRoutes.account,
    builder: (context, state) => const AccountScreen(),
  ),
  GoRoute(
    path: AppRoutes.accountProfile,
    builder: (context, state) => const ProfileScreen(),
  ),
  GoRoute(
    path: playerCardSetupRoute,
    builder: (context, state) => const PlayerCardSetupScreen(),
  ),
  GoRoute(
    path: AppRoutes.accountSessions,
    builder: (context, state) => const SessionsScreen(),
  ),
];
