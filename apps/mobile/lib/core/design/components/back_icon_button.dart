import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/world_icon_button.dart';
import 'package:the_game/core/design/icons/app_icons.dart';

/// The app's one back button (PO, 2026-11-30): a round icon, no text; its name shows as a tooltip on
/// a long press. [onPressed] defaults to going back one screen.
class BackIconButton extends StatelessWidget {
  const BackIconButton({this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => WorldIconButton(
    icon: AppIcons.chevronStart,
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
  );
}
