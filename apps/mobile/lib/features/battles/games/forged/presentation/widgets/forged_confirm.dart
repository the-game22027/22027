import 'package:flutter/widgets.dart';

import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/battles/games/forged/presentation/widgets/forged_tool_button.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// «ابعت» and «تراجع» side by side: every move in مضروبة is sent only after you look at it.
class ForgedConfirmRow extends StatelessWidget {
  const ForgedConfirmRow({
    required this.confirmLabel,
    required this.cancelLabel,
    required this.onConfirm,
    required this.onCancel,
    super.key,
  });

  final String confirmLabel;
  final String cancelLabel;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: ForgedToolButton(
          label: confirmLabel,
          color: NightMatchColors.accent,
          edge: NightMatchColors.accent.withValues(alpha: .6),
          isDashed: false,
          onPressed: onConfirm,
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: ForgedToolButton(
          label: cancelLabel,
          color: NightMatchColors.muted,
          edge: NightMatchColors.faintLine,
          onPressed: onCancel,
        ),
      ),
    ],
  );
}

/// A one-tap tool (send it clean, call it clean, the lens) that asks first: the first tap turns
/// it into «ابعت» / «تراجع», and only «ابعت» acts.
class ForgedConfirmedTool extends StatefulWidget {
  const ForgedConfirmedTool({
    required this.label,
    required this.color,
    required this.edge,
    required this.onConfirmed,
    this.isDashed = true,
    super.key,
  });

  final String label;
  final Color color;
  final Color edge;
  final bool isDashed;

  /// Null when the tool is used up.
  final VoidCallback? onConfirmed;

  @override
  State<ForgedConfirmedTool> createState() => _ForgedConfirmedToolState();
}

class _ForgedConfirmedToolState extends State<ForgedConfirmedTool> {
  bool _isAsking = false;

  @override
  Widget build(BuildContext context) {
    final onConfirmed = widget.onConfirmed;
    if (_isAsking && onConfirmed != null) {
      final l10n = AppLocalizations.of(context);
      return ForgedConfirmRow(
        confirmLabel: l10n.forgedConfirmSend,
        cancelLabel: l10n.forgedConfirmUndo,
        onConfirm: () {
          setState(() => _isAsking = false);
          onConfirmed();
        },
        onCancel: () => setState(() => _isAsking = false),
      );
    }
    return ForgedToolButton(
      label: widget.label,
      color: widget.color,
      edge: widget.edge,
      isDashed: widget.isDashed,
      onPressed: onConfirmed == null
          ? null
          : () => setState(() => _isAsking = true),
    );
  }
}
