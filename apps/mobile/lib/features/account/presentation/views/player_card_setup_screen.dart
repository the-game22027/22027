import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_look.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/favourite_team_picker.dart';
import 'package:the_game/features/account/presentation/widgets/profile_form.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// First-time player card setup (`design/preview/project/PlayerCardSetup.dc.html`).
class PlayerCardSetupScreen extends ConsumerWidget {
  const PlayerCardSetupScreen({this.teams = const [], super.key});

  /// Supplied once a backend teams list endpoint exists; empty hides the optional picker.
  final List<FavouriteTeamOption> teams;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileViewModelProvider);
    // Keep the headline below the floodlight lamp banks (`y = 61` in `PitchPainter`).
    final topClearance = math.max(
      MediaQuery.paddingOf(context).top + MatchSpacing.large,
      MatchSpacing.huge * 2 + MatchSpacing.medium,
    );

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: PitchWorld(
        presence: WorldPresence.faint,
        child: KeyboardInsetPadding(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  MatchSpacing.screenGutter,
                  topClearance,
                  MatchSpacing.screenGutter,
                  MatchSpacing.small,
                ),
                child: Text(
                  l10n.signInPlayerCardTitle,
                  style: context.matchText.headline.copyWith(fontSize: 36),
                ),
              ),
              Expanded(
                child: switch (profile) {
                  AsyncData(:final value) => ProfileForm(
                    profile: value,
                    submitLabel: l10n.signInStartButton,
                    teams: teams,
                    onSaved: () => context.go(AppRoutes.home),
                  ),
                  AsyncError(:final error) => Center(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(
                        MatchSpacing.extraLarge,
                      ),
                      child: ErrorCard(
                        title: l10n.signInPlayerCardTitle,
                        message: describeErrorForUser(error, l10n),
                        retryLabel: l10n.tryAgainButton,
                        onRetry: () => ref.invalidate(profileViewModelProvider),
                      ),
                    ),
                  ),
                  _ => const Padding(
                    padding: EdgeInsetsDirectional.all(
                      MatchSpacing.screenGutter,
                    ),
                    child: LoadingCards(),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
