import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_join_refusal.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A room link or code the server refused (artboard `RoomLinkFailed`): one screen per reason.
class RoomLinkFailedScreen extends StatelessWidget {
  const RoomLinkFailedScreen({required this.refusal, super.key});

  final RoomJoinRefusal refusal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, body, button) = switch (refusal) {
      RoomJoinRefusal.full => (
        l10n.roomLinkFullTitle,
        l10n.roomLinkFullBody,
        l10n.roomLinkPlayRandomButton,
      ),
      RoomJoinRefusal.notFound => (
        l10n.roomLinkNotFoundTitle,
        l10n.roomLinkNotFoundBody,
        l10n.roomLinkPlayRandomButton,
      ),
      RoomJoinRefusal.started => (
        l10n.roomLinkStartedTitle,
        l10n.roomLinkStartedBody,
        l10n.roomLinkOkButton,
      ),
      RoomJoinRefusal.busy => (
        l10n.roomLinkBusyTitle,
        l10n.roomLinkBusyBody,
        l10n.roomLinkBackToMatchButton,
      ),
    };
    final cardColor = switch (refusal) {
      RoomJoinRefusal.notFound => NightMatchColors.wrong,
      _ => NightMatchColors.yellowCard,
    };
    return Scaffold(
      body: PitchWorld(
        lightsOn: false,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              MatchSpacing.extraLarge,
              0,
              MatchSpacing.extraLarge,
              MatchSpacing.huge,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 2),
                Center(
                  child: Transform.rotate(
                    angle: -0.14,
                    child: Container(
                      width: 72,
                      height: 100,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(MatchRadius.small),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: MatchSpacing.extraLarge),
                Text(
                  title,
                  style: context.matchText.headline,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: MatchSpacing.medium),
                Text(
                  body,
                  style: context.matchText.body.copyWith(
                    color: NightMatchColors.muted,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(flex: 3),
                AccentButton(
                  label: button,
                  onPressed: () => switch (refusal) {
                    RoomJoinRefusal.full ||
                    RoomJoinRefusal.notFound => context.go(PlayPaths.searching),
                    RoomJoinRefusal.started => context.go(AppRoutes.play),
                    RoomJoinRefusal.busy => context.go(PlayPaths.battle),
                  },
                ),
                TextButton(
                  onPressed: () => context.go(AppRoutes.home),
                  child: Text(l10n.roomLinkBackHomeButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
