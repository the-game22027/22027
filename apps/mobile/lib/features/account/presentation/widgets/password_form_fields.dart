import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// A labelled field of the password screens (`PasswordSignIn.dc.html`, `PasswordRegister.dc.html`):
/// left to right like the value it holds, with a leading icon and a note under it that turns
/// red on an error.
class PasswordFormField extends StatefulWidget {
  const PasswordFormField({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.isPassword,
    this.labelHint,
    this.note,
    this.error,
    this.autofillHints = const [],
    this.onSubmitted,
    super.key,
  });

  final Key fieldKey;
  final String label;
  final String? labelHint;
  final TextEditingController controller;

  /// Hides the text and adds the show/hide button; otherwise a username field.
  final bool isPassword;
  final String? note;
  final String? error;
  final Iterable<String> autofillHints;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PasswordFormField> createState() => _PasswordFormFieldState();
}

class _PasswordFormFieldState extends State<PasswordFormField> {
  bool _isPasswordShown = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasError = widget.error != null;
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      borderSide: const BorderSide(color: NightMatchColors.wrong, width: 1.5),
    );
    final note = widget.error ?? widget.note;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: widget.label,
            style: context.matchText.label,
            children: [
              if (widget.labelHint != null)
                TextSpan(
                  text: ' ${widget.labelHint}',
                  style: context.matchText.caption.copyWith(fontSize: 14),
                ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.small),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            key: widget.fieldKey,
            controller: widget.controller,
            obscureText: widget.isPassword && !_isPasswordShown,
            maxLength: widget.isPassword ? null : 20,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: widget.autofillHints,
            textInputAction: widget.onSubmitted == null
                ? TextInputAction.next
                : TextInputAction.done,
            onSubmitted: widget.onSubmitted,
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: NightMatchColors.raised,
              prefixIcon: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: AppIcon(
                  widget.isPassword ? AppIcons.lockShort : AppIcons.user,
                  size: 20,
                  color: NightMatchColors.muted,
                ),
              ),
              enabledBorder: hasError ? errorBorder : null,
              focusedBorder: hasError ? errorBorder : null,
              suffixIcon: widget.isPassword
                  ? IconButton(
                      tooltip: _isPasswordShown
                          ? l10n.passwordHideButton
                          : l10n.passwordShowButton,
                      icon: AppIcon(
                        AppIcons.eye,
                        size: 22,
                        color: _isPasswordShown
                            ? NightMatchColors.accent
                            : NightMatchColors.muted,
                      ),
                      onPressed: () =>
                          setState(() => _isPasswordShown = !_isPasswordShown),
                    )
                  : null,
            ),
          ),
        ),
        if (note != null) ...[
          const SizedBox(height: MatchSpacing.tiny),
          Text(
            note,
            style: context.matchText.caption.copyWith(
              color: hasError ? NightMatchColors.wrong : NightMatchColors.muted,
            ),
          ),
        ],
      ],
    );
  }
}
