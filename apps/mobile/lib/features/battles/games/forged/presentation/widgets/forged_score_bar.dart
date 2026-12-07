import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_timer_line.dart';

/// The bottom bar once the score is picked: a number field for each team (digits only, two at
/// most) and the send button. Forging the score and accusing it use the same bar.
class ForgedScoreBar extends StatefulWidget {
  const ForgedScoreBar({
    required this.prompt,
    required this.homeName,
    required this.awayName,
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
  final String homeName;
  final String awayName;
  final String sendLabel;
  final String skipLabel;
  final void Function(int home, int away) onSubmitted;
  final VoidCallback onSkip;
  final DateTime? deadline;
  final Duration? totalTime;
  final String? error;

  @override
  State<ForgedScoreBar> createState() => _ForgedScoreBarState();
}

class _ForgedScoreBarState extends State<ForgedScoreBar> {
  final _home = TextEditingController();
  final _away = TextEditingController();

  @override
  void dispose() {
    _home.dispose();
    _away.dispose();
    super.dispose();
  }

  bool get _isReady => _home.text.isNotEmpty && _away.text.isNotEmpty;

  void _send() {
    if (!_isReady) return;
    widget.onSubmitted(int.parse(_home.text), int.parse(_away.text));
  }

  Widget _field(String team, TextEditingController controller) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(team, style: context.matchText.caption),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(2),
          ],
          onChanged: (_) => setState(() {}),
          style: context.matchText.digits.copyWith(fontSize: 26),
          decoration: InputDecoration(
            hintText: '0',
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(MatchRadius.medium),
              borderSide: const BorderSide(
                color: NightMatchColors.accent,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsetsDirectional.fromSTEB(
      MatchSpacing.extraLarge,
      14,
      MatchSpacing.extraLarge,
      MatchSpacing.large + MediaQuery.paddingOf(context).bottom,
    ),
    decoration: const BoxDecoration(
      color: NightMatchColors.card,
      border: Border(top: BorderSide(color: NightMatchColors.line)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.error case final error?)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: Text(
              error,
              style: context.matchText.caption.copyWith(
                color: NightMatchColors.wrong,
              ),
            ),
          ),
        if (widget.deadline case final deadline?)
          AnswerTimerLine(
            prompt: widget.prompt,
            deadline: deadline,
            totalTime: widget.totalTime,
            accent: NightMatchColors.accent,
          )
        else
          Text(widget.prompt, style: context.matchText.label),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _field(widget.homeName, _home),
            const SizedBox(width: 10),
            _field(widget.awayName, _away),
            const SizedBox(width: MatchSpacing.small),
            SizedBox(
              width: 76,
              height: 52,
              child: FilledButton(
                onPressed: _isReady ? _send : null,
                style: FilledButton.styleFrom(
                  backgroundColor: NightMatchColors.accent,
                  foregroundColor: NightMatchColors.onAccent,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(MatchRadius.medium),
                  ),
                ),
                child: Text(widget.sendLabel, style: context.matchText.button),
              ),
            ),
          ],
        ),
        TextButton(onPressed: widget.onSkip, child: Text(widget.skipLabel)),
      ],
    ),
  );
}
