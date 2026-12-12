import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/feedback_haptics.dart';
import 'package:the_game/features/battles/engine/presentation/widgets/feedback/reduced_motion.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// LTR 3×4 numeric keypad and open-vault action button (`VaultPlay.dc.html`).
class VaultKeypad extends StatelessWidget {
  const VaultKeypad({
    required this.slotCount,
    required this.canSubmit,
    required this.isSubmitting,
    required this.onDigit,
    required this.onBackspace,
    required this.onNextSlot,
    required this.onSubmit,
    super.key,
  });

  final int slotCount;
  final bool canSubmit;
  final bool isSubmitting;
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onNextSlot;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              _row(['1', '2', '3']),
              const SizedBox(height: MatchSpacing.small),
              _row(['4', '5', '6']),
              const SizedBox(height: MatchSpacing.small),
              _row(['7', '8', '9']),
              const SizedBox(height: MatchSpacing.small),
              Row(
                children: [
                  Expanded(
                    child: _KeyButton(
                      buttonKey: const Key('vault-key-del'),
                      label: l10n.vaultBackspaceLabel,
                      semanticsLabel: l10n.vaultBackspaceAria,
                      isDigit: false,
                      onPressed: onBackspace,
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  Expanded(
                    child: _KeyButton(
                      buttonKey: const Key('vault-key-0'),
                      label: '0',
                      semanticsLabel: '0',
                      isDigit: true,
                      onPressed: () => onDigit('0'),
                    ),
                  ),
                  const SizedBox(width: MatchSpacing.small),
                  Expanded(
                    child: _KeyButton(
                      buttonKey: const Key('vault-key-next'),
                      label: l10n.vaultNextSlotLabel,
                      semanticsLabel: l10n.vaultNextSlotAria,
                      isDigit: false,
                      onPressed: onNextSlot,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: MatchSpacing.medium),
        if (canSubmit)
          AccentButton(
            key: const Key('vault-submit'),
            label: l10n.vaultOpenButton,
            onPressed: isSubmitting ? null : onSubmit,
          )
        else
          Container(
            height: MatchSizes.buttonHeight,
            decoration: BoxDecoration(
              color: NightMatchColors.raised,
              borderRadius: BorderRadius.circular(MatchRadius.medium),
            ),
            alignment: Alignment.center,
            child: Text(
              l10n.vaultCompleteCodeHint(slotCount),
              style: context.matchText.body.copyWith(
                color: NightMatchColors.muted,
              ),
            ),
          ),
      ],
    );
  }

  Widget _row(List<String> digits) => Row(
    children: [
      for (var i = 0; i < digits.length; i++) ...[
        if (i > 0) const SizedBox(width: MatchSpacing.small),
        Expanded(
          child: _KeyButton(
            buttonKey: Key('vault-key-${digits[i]}'),
            label: digits[i],
            semanticsLabel: digits[i],
            isDigit: true,
            onPressed: () => onDigit(digits[i]),
          ),
        ),
      ],
    ],
  );
}

/// One key. It squishes while pressed and ticks when it types (games UX pass §12.1): the keypad
/// is Vault's only input, so every press answers the finger.
class _KeyButton extends StatefulWidget {
  const _KeyButton({
    required this.buttonKey,
    required this.label,
    required this.semanticsLabel,
    required this.isDigit,
    required this.onPressed,
  });

  final Key buttonKey;
  final String label;
  final String semanticsLabel;
  final bool isDigit;
  final VoidCallback onPressed;

  @override
  State<_KeyButton> createState() => _KeyButtonState();
}

class _KeyButtonState extends State<_KeyButton> {
  bool _isPressed = false;

  void _press() {
    playTickHaptic();
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.semanticsLabel,
    button: true,
    child: AnimatedScale(
      scale: _isPressed ? 0.92 : 1,
      duration: findMotionDuration(context, const Duration(milliseconds: 90)),
      curve: Curves.easeOut,
      child: Material(
        color: _isPressed
            ? NightMatchColors.raisedHigh
            : NightMatchColors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MatchRadius.small + 2),
          side: const BorderSide(color: NightMatchColors.faintLine),
        ),
        child: InkWell(
          key: widget.buttonKey,
          onTap: _press,
          onHighlightChanged: (isPressed) =>
              setState(() => _isPressed = isPressed),
          borderRadius: BorderRadius.circular(MatchRadius.small + 2),
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                widget.label,
                style: widget.isDigit
                    ? context.matchText.digits.copyWith(fontSize: 22)
                    : context.matchText.label,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
