import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/back_icon_button.dart';
import 'package:the_game/core/design/components/glass_edge.dart';
import 'package:the_game/core/design/components/logo_placeholder.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/widgets/app_language_button.dart';
import 'package:the_game/features/account/account_routes.dart';
import 'package:the_game/features/account/presentation/widgets/sign_in_mode_tabs.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The frame both username screens share: back and language buttons, the logo spot and title,
/// and one glass card with the sign-in/new account switch, the fields and the main button.
/// It all scrolls, so a focused field stays above the keyboard.
class PasswordFormLayout extends StatelessWidget {
  const PasswordFormLayout({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.logoSize,
    required this.fields,
    required this.submitButton,
    this.footnote,
    super.key,
  });

  final SignInMode mode;
  final String title;
  final String subtitle;
  final double logoSize;
  final List<Widget> fields;
  final Widget submitButton;
  final Widget? footnote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: PitchWorld(
        presence: WorldPresence.faint,
        child: KeyboardInsetPadding(
          child: SafeArea(
            child: AutofillGroup(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  MatchSpacing.screenGutter,
                  MatchSpacing.small,
                  MatchSpacing.screenGutter,
                  MatchSpacing.large,
                ),
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [BackIconButton(), AppLanguageButton()],
                  ),
                  Center(
                    child: LogoPlaceholder(
                      size: logoSize,
                      label: l10n.signInLogoPlaceholder,
                    ),
                  ),
                  const SizedBox(height: MatchSpacing.medium),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.matchText.headlineLarge.copyWith(
                      fontSize: 32,
                      height: 1.2,
                    ),
                  ),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: context.matchText.caption.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: MatchSpacing.large),
                  GlassEdge(
                    borderRadius: BorderRadius.circular(MatchRadius.card),
                    child: Padding(
                      padding: const EdgeInsets.all(MatchSpacing.large),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SignInModeTabs(
                            selected: mode,
                            onSelected: (next) => context.pushReplacement(
                              next == SignInMode.register
                                  ? passwordRegisterRoute
                                  : passwordSignInRoute,
                            ),
                          ),
                          for (final field in fields) ...[
                            const SizedBox(height: MatchSpacing.medium),
                            field,
                          ],
                          const SizedBox(height: MatchSpacing.large),
                          submitButton,
                        ],
                      ),
                    ),
                  ),
                  if (footnote != null) ...[
                    const SizedBox(height: MatchSpacing.medium),
                    footnote!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
