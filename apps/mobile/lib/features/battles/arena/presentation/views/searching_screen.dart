import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/back_icon_button.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/core/models/game_type.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/features/battles/arena/presentation/view_models/search_view_model.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/leave_search_sheet.dart';
import 'package:the_game/features/battles/arena/presentation/widgets/search_status_card.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/engine/presentation/view_models/battle_session_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Waiting for an opponent (artboard `ArenaSearching`). The server pairs players or brings in a
/// bot at `botFallbackAt`; `battle:found` then opens the battle.
class SearchingScreen extends ConsumerStatefulWidget {
  const SearchingScreen({this.gameType, super.key});

  /// Null: the random match. A game: that game's queue (development demo).
  final GameType? gameType;

  @override
  ConsumerState<SearchingScreen> createState() => _SearchingScreenState();
}

class _SearchingScreenState extends ConsumerState<SearchingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ref
          .read(searchViewModelProvider(widget.gameType).notifier)
          .startSearching(),
    );
  }

  Future<void> _leave() async {
    if (!await askToLeaveSearch(context) || !mounted) return;
    await ref
        .read(searchViewModelProvider(widget.gameType).notifier)
        .stopSearching();
    if (mounted) context.go(AppRoutes.play);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final search = ref.watch(searchViewModelProvider(widget.gameType));
    final ticket = ref.watch(
      battleSessionProvider.select((session) => session.queuedTicket),
    );
    ref.listen(
      battleSessionProvider.select((session) => session.battle?.battleId),
      (_, battleId) {
        if (battleId != null) context.go(PlayPaths.battle);
      },
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: WorldScaffold(
        world: const PitchWorld(),
        body: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.extraLarge,
            6,
            MatchSpacing.extraLarge,
            MatchSpacing.extraLarge,
          ),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BackIconButton(onPressed: _leave),
                ),
                const SizedBox(height: 40),
                Text(
                  l10n.playTitle,
                  style: context.matchText.headline.copyWith(fontSize: 52),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                if (search.refusalCode != null)
                  ErrorCard(
                    title: l10n.battleSearchFailedTitle,
                    message: switch (search.refusalCode) {
                      'NO_CONTENT' => l10n.battleNoContent,
                      'PLAYER_BUSY' => l10n.errorConflict,
                      _ => l10n.errorUnexpected,
                    },
                    retryLabel: l10n.tryAgainButton,
                    onRetry: () => context.go(AppRoutes.play),
                  )
                else
                  SearchStatusCard(ticket: ticket),
                const SizedBox(height: MatchSpacing.medium),
                TextButton(
                  onPressed: _leave,
                  child: Text(l10n.battleCancelButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
