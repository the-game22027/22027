import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/code_cells.dart';
import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/design/worlds/pitch_world.dart';
import 'package:the_game/core/design/worlds/world_scaffold.dart';
import 'package:the_game/features/battles/battles_routes.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_join_refusal.dart';
import 'package:the_game/features/battles/lobby/domain/models/room_link.dart';
import 'package:the_game/features/battles/lobby/presentation/view_models/join_room_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Joining a friend's room by its code (artboard `JoinCode`, room kind).
class JoinCodeScreen extends ConsumerStatefulWidget {
  const JoinCodeScreen({super.key});

  @override
  ConsumerState<JoinCodeScreen> createState() => _JoinCodeScreenState();
}

class _JoinCodeScreenState extends ConsumerState<JoinCodeScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _join() {
    if (_controller.text.length != roomCodeLength) return;
    ref.read(joinRoomViewModelProvider.notifier).joinWithCode(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final join = ref.watch(joinRoomViewModelProvider);
    ref.listen(joinRoomViewModelProvider, (_, next) {
      if (next.hasJoined) context.pushReplacement(PlayPaths.lobby);
      final refusal = next.refusal;
      if (refusal != null && refusal != RoomJoinRefusal.notFound) {
        context.pushReplacement(PlayPaths.linkFailed(refusal));
      }
    });
    final isNotFound = join.refusal == RoomJoinRefusal.notFound;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: PitchWorld(
        child: KeyboardInsetPadding(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ScreenHeader(title: l10n.roomJoinTitle),
              Padding(
                padding: const EdgeInsetsDirectional.all(
                  MatchSpacing.screenGutter,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.roomJoinHint,
                      style: context.matchText.body.copyWith(
                        color: NightMatchColors.muted,
                      ),
                    ),
                    const SizedBox(height: MatchSpacing.extraLarge),
                    CodeCells(
                      controller: _controller,
                      allowedCharacters: roomCodeCharacter,
                      hasError: isNotFound,
                      semanticLabel: l10n.roomJoinCodeLabel,
                      onCompleted: (_) => _join(),
                    ),
                    const SizedBox(height: MatchSpacing.medium),
                    SizedBox(
                      height: 22,
                      child: isNotFound
                          ? Text(
                              l10n.roomJoinNotFound,
                              style: context.matchText.caption.copyWith(
                                color: NightMatchColors.wrong,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: MatchSpacing.medium),
                    ListenableBuilder(
                      listenable: _controller,
                      builder: (context, _) => AccentButton(
                        label: l10n.roomJoinButton,
                        isBusy: join.isJoining,
                        onPressed: _controller.text.length == roomCodeLength
                            ? _join
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
