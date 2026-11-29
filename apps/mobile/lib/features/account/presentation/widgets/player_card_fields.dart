import 'package:flutter/material.dart';

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Display name and `@username` inputs of the Night match player card (`PlayerCardSetup.dc.html`).
class PlayerCardFields extends StatelessWidget {
  const PlayerCardFields({
    required this.displayNameController,
    required this.usernameController,
    required this.onDisplayNameChanged,
    required this.onUsernameChanged,
    this.displayNameError,
    this.usernameError,
    super.key,
  });

  final TextEditingController displayNameController;
  final TextEditingController usernameController;
  final ValueChanged<String> onDisplayNameChanged;
  final ValueChanged<String> onUsernameChanged;
  final String? displayNameError;
  final String? usernameError;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasUsernameError = usernameError != null;
    final errorBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(MatchRadius.medium),
      borderSide: const BorderSide(color: NightMatchColors.wrong, width: 1.5),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.signInNameLabel, style: context.matchText.label),
        const SizedBox(height: MatchSpacing.small),
        TextFormField(
          key: const Key('profile-display-name'),
          controller: displayNameController,
          maxLength: 30,
          onChanged: onDisplayNameChanged,
          decoration: InputDecoration(
            counterText: '',
            errorText: displayNameError,
          ),
          validator: (value) =>
              (value ?? '').trim().isEmpty ? l10n.fieldRequiredMessage : null,
        ),
        const SizedBox(height: MatchSpacing.large),
        Text.rich(
          TextSpan(
            text: '${l10n.signInUsernameLabel} ',
            style: context.matchText.label,
            children: [
              TextSpan(
                text: l10n.signInUsernameOptionalHint,
                style: context.matchText.caption.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.small),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextFormField(
            key: const Key('profile-username'),
            controller: usernameController,
            maxLength: 20,
            autocorrect: false,
            enableSuggestions: false,
            onChanged: onUsernameChanged,
            decoration: InputDecoration(
              counterText: '',
              prefixText: '@',
              prefixStyle: context.matchText.body.copyWith(
                color: NightMatchColors.muted,
              ),
              enabledBorder: hasUsernameError ? errorBorder : null,
              focusedBorder: hasUsernameError ? errorBorder : null,
            ),
            validator: (value) =>
                (value ?? '').trim().isEmpty ? l10n.fieldRequiredMessage : null,
          ),
        ),
        const SizedBox(height: MatchSpacing.tiny),
        Text(
          usernameError ?? l10n.signInUsernameRuleHint,
          style: context.matchText.caption.copyWith(
            color: hasUsernameError
                ? NightMatchColors.wrong
                : NightMatchColors.muted,
          ),
        ),
      ],
    );
  }
}
