import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/app/shell/side_menu/side_menu_invite_button.dart';
import 'package:the_game/app/shell/side_menu/side_menu_language_toggle.dart';
import 'package:the_game/app/shell/side_menu/side_menu_rows.dart';
import 'package:the_game/app/shell/side_menu/side_menu_sign_out.dart';
import 'package:the_game/app/shell/side_menu/side_menu_stats.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/l10n/app_language_controller.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/account/presentation/view_models/account_view_model.dart';
import 'package:the_game/features/account/presentation/view_models/sessions_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Shown in the footer; `--dart-define=APP_VERSION=...` replaces it in a release build.
const appVersionLabel = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '1.0.0',
);

/// What the side menu holds (`SideMenu` artboard): the player card, the invite button, the list,
/// and the way out. It lives in the app layer because it reads the account, social and
/// leaderboards features, which never import each other.
class SideMenuContent extends ConsumerWidget {
  const SideMenuContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final deviceCount = ref.watch(sessionsViewModelProvider).value?.length;
    final language = ref.watch(appLanguageControllerProvider);

    void goTo(String route, {bool isTab = false}) {
      navigator.pop();
      isTab ? router.go(route) : router.push(route);
    }

    // Scrolls on a short phone; on a tall one the footer sits at the bottom.
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SideMenuPlayerCardLoader(
                onAvatarTap: () => goTo(AppRoutes.account),
              ),
              const SizedBox(height: MatchSpacing.medium + 2),
              SideMenuInviteButton(
                onPressed: () => goTo(AppRoutes.network, isTab: true),
              ),
              const SizedBox(height: MatchSpacing.medium + 2),
              SideMenuListCard(
                rows: [
                  SideMenuRowData(
                    icon: AppIcons.menuAccount,
                    label: l10n.sideMenuAccount,
                    onTap: () => goTo(AppRoutes.account),
                  ),
                  SideMenuRowData(
                    icon: AppIcons.menuLeagues,
                    label: l10n.sideMenuLeagues,
                    onTap: () => goTo(AppRoutes.squad, isTab: true),
                  ),
                  SideMenuRowData(
                    icon: AppIcons.menuDevices,
                    label: l10n.sideMenuDevices,
                    value: deviceCount?.toString(),
                    onTap: () => goTo(AppRoutes.accountSessions),
                  ),
                  SideMenuRowData(
                    icon: AppIcons.menuSettings,
                    label: l10n.sideMenuSettings,
                    onTap: () => goTo(AppRoutes.settings),
                  ),
                  // The language switches here at once, no settings page in between (PO,
                  // 2026-12-01): a press on the row flips it, the toggle shows which is on.
                  SideMenuRowData(
                    icon: AppIcons.menuLanguage,
                    label: l10n.sideMenuLanguage,
                    onTap: () => ref
                        .read(appLanguageControllerProvider.notifier)
                        .changeLanguage(
                          language == AppLanguage.arabic
                              ? AppLanguage.english
                              : AppLanguage.arabic,
                        ),
                    trailing: SideMenuLanguageToggle(language: language),
                  ),
                ],
              ),
              const SizedBox(height: MatchSpacing.large),
              const Spacer(),
              SideMenuFooter(
                version: appVersionLabel,
                onSignOut: () {
                  navigator.pop();
                  ref.read(accountViewModelProvider.notifier).signOut();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
