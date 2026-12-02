import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The field and button of the write screen: a name in accent, a read in orange (artboard
/// `ExclusiveWrite`). Typed text is judged by the server at the reveal, never here.
class ExclusiveEntryInput extends StatefulWidget {
  const ExclusiveEntryInput({
    required this.placeholder,
    required this.sendLabel,
    required this.accent,
    required this.onSubmitted,
    this.isEnabled = true,
    super.key,
  });

  final String placeholder;
  final String sendLabel;
  final Color accent;
  final bool isEnabled;

  /// Returns true when the server accepted the text, which clears the field.
  final Future<bool> Function(String text) onSubmitted;

  @override
  State<ExclusiveEntryInput> createState() => _ExclusiveEntryInputState();
}

class _ExclusiveEntryInputState extends State<ExclusiveEntryInput> {
  final _controller = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || !widget.isEnabled || _isSending) return;
    setState(() => _isSending = true);
    final isAccepted = await widget.onSubmitted(text);
    if (!mounted) return;
    if (isAccepted) _controller.clear();
    setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: TextField(
          controller: _controller,
          enabled: widget.isEnabled,
          autocorrect: false,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _send(),
          style: context.matchText.body.copyWith(fontSize: 16, height: 1.2),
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
          onPressed: widget.isEnabled && !_isSending ? _send : null,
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
  );
}
