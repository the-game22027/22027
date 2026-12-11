import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/answer_timer_line.dart';

/// The bottom of every typed-answer screen (artboard `AnswerBar`): what to type, the time left
/// on the server clock, the field and the send button. Typed text is judged by the server only.
class AnswerBar extends StatefulWidget {
  const AnswerBar({
    required this.prompt,
    required this.placeholder,
    required this.sendLabel,
    required this.onSubmitted,
    this.deadline,
    this.totalTime,
    this.isEnabled = true,
    this.accent = NightMatchColors.accent,
    this.skipLabel,
    this.onSkip,
    this.autofocus = false,
    super.key,
  });

  final String prompt;
  final String placeholder;
  final String sendLabel;
  final ValueChanged<String> onSubmitted;

  /// When the answer window closes (server time); no timer without it.
  final DateTime? deadline;

  /// The whole window, to draw how much of it is left.
  final Duration? totalTime;
  final bool isEnabled;
  final Color accent;
  final String? skipLabel;
  final VoidCallback? onSkip;

  /// Opens the keyboard as soon as the bar shows: البازر's answer window is a few seconds.
  final bool autofocus;

  @override
  State<AnswerBar> createState() => _AnswerBarState();
}

class _AnswerBarState extends State<AnswerBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.isEnabled) return;
    widget.onSubmitted(text);
    _controller.clear();
  }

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
        if (widget.deadline != null)
          AnswerTimerLine(
            prompt: widget.prompt,
            deadline: widget.deadline!,
            totalTime: widget.totalTime,
            accent: widget.accent,
          )
        else
          Text(
            widget.prompt,
            style: context.matchText.label.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: widget.isEnabled,
                autofocus: widget.autofocus,
                autocorrect: false,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                style: context.matchText.body.copyWith(
                  fontSize: 17,
                  height: 1.2,
                ),
                decoration: InputDecoration(
                  hintText: widget.placeholder,
                  contentPadding: const EdgeInsetsDirectional.symmetric(
                    horizontal: MatchSpacing.large,
                    vertical: 15,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(MatchRadius.medium),
                    borderSide: BorderSide(color: widget.accent, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(width: MatchSpacing.small),
            SizedBox(
              width: 76,
              height: 52,
              child: FilledButton(
                onPressed: widget.isEnabled ? _send : null,
                style: FilledButton.styleFrom(
                  backgroundColor: widget.accent,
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
        if (widget.skipLabel != null && widget.onSkip != null)
          TextButton(
            onPressed: widget.onSkip,
            style: TextButton.styleFrom(
              foregroundColor: NightMatchColors.muted,
            ),
            child: Text(widget.skipLabel!),
          ),
      ],
    ),
  );
}
