import 'package:flutter/material.dart';

import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';

/// The warning on `PasswordRegister.dc.html`: a forgotten password cannot be recovered yet.
class NoPasswordRecoveryWarning extends StatelessWidget {
  const NoPasswordRecoveryWarning({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Row(
    key: const Key('no-password-recovery-warning'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const AppIcon(AppIcons.warning, size: 18, color: NightMatchColors.accent),
      const SizedBox(width: MatchSpacing.small),
      Expanded(
        child: Text(
          message,
          style: context.matchText.body.copyWith(fontSize: 12, height: 1.6),
        ),
      ),
    ],
  );
}
