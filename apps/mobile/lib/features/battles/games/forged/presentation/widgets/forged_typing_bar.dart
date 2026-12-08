import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_bar.dart';

/// The answer bar once a name is picked (artboard `ForgedPlay`, `forgeTyping` and
/// `investigateTyping`), with the server's refusal above it and «اختار اسم تاني» to unpick.
class ForgedTypingBar extends StatelessWidget {
  const ForgedTypingBar({
    required this.prompt,
    required this.placeholder,
    required this.sendLabel,
    required this.skipLabel,
    required this.onSubmitted,
    required this.onSkip,
    super.key,
    this.deadline,
    this.totalTime,
    this.error,
  });

  final String prompt;
  final String placeholder;
  final String sendLabel;
  final String skipLabel;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onSkip;
  final DateTime? deadline;
  final Duration? totalTime;
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (error case final error?)
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.screenGutter,
            0,
            MatchSpacing.screenGutter,
            MatchSpacing.small,
          ),
          child: Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: NightMatchColors.wrong.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: NightMatchColors.wrong.withValues(alpha: .45),
                ),
              ),
              child: Text(
                error,
                style: context.matchText.caption.copyWith(
                  fontSize: 12.5,
                  height: 1.5,
                  color: NightMatchColors.wrong,
                ),
              ),
            ),
          ),
        ),
      AnswerBar(
        prompt: prompt,
        placeholder: placeholder,
        sendLabel: sendLabel,
        deadline: deadline,
        totalTime: totalTime,
        skipLabel: skipLabel,
        onSkip: onSkip,
        onSubmitted: onSubmitted,
      ),
    ],
  );
}
