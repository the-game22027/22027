import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:the_game/core/design/icons/app_icon.dart';
import 'package:the_game/core/design/icons/app_icons.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/social/presentation/widgets/squad_bench_avatar.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Fixed first seat ("أنا" / "إنت") on `SquadNext.dc.html`.
class SquadBenchMeSeat extends StatelessWidget {
  const SquadBenchMeSeat({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      width: squadBenchSeatWidth,
      child: Column(
        children: [
          Container(
            width: squadBenchAvatarSize,
            height: squadBenchAvatarSize,
            decoration: BoxDecoration(
              color: NightMatchColors.accent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(color: NightMatchColors.accent, width: 2),
            ),
            alignment: Alignment.center,
            child: Text(
              l10n.squadBenchMeInitials,
              style: context.matchText.label.copyWith(
                fontSize: 15,
                color: NightMatchColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.squadBenchMeLabel,
            style: context.matchText.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: NightMatchColors.accent,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Trailing dashed "+" seat ("زوّد") that opens Discover (`SquadNext.dc.html`).
class SquadBenchAddSeat extends StatelessWidget {
  const SquadBenchAddSeat({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InkWell(
      key: const Key('squad-bench-add'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: squadBenchSeatWidth,
        child: Column(
          children: [
            CustomPaint(
              painter: _DashedCirclePainter(
                color: NightMatchColors.chalk.withValues(alpha: 0.28),
              ),
              child: const SizedBox.square(
                dimension: squadBenchAvatarSize,
                child: Center(
                  child: AppIcon(
                    AppIcons.plus,
                    size: 20,
                    color: NightMatchColors.muted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.squadBenchAddLabel,
              style: context.matchText.caption.copyWith(
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final radius = (math.min(size.width, size.height) - 1.5) / 2;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    const dashCount = 16;
    const step = (math.pi * 2) / dashCount;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(rect, i * step, step * 0.55, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}
