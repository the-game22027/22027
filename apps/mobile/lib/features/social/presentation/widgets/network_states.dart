import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Offline status strip drawn inside the `Network` artboard.
class NetworkOfflineBanner extends StatelessWidget {
  const NetworkOfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('network-offline-banner'),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: MatchSpacing.medium,
        ),
        decoration: BoxDecoration(
          color: NightMatchColors.warningStrip,
          borderRadius: BorderRadius.circular(MatchRadius.medium),
          border: Border.all(
            color: NightMatchColors.accent.withValues(alpha: 0.4),
          ),
        ),
        child: Text(
          l10n.networkOfflineBanner,
          style: context.matchText.body.copyWith(fontSize: 14, height: 1.6),
        ),
      ),
    );
  }
}

/// Four horizontal gradient skeleton rows matching the `Network` loading state.
class NetworkLoadingSkeletons extends StatelessWidget {
  const NetworkLoadingSkeletons({this.count = 4, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
    child: Column(
      key: const Key('network-loading-skeletons'),
      children: [
        for (var index = 0; index < count; index++) ...[
          if (index > 0) const SizedBox(height: 10),
          Container(
            height: 68,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(MatchRadius.medium + 2),
              gradient: const LinearGradient(
                colors: [
                  NightMatchColors.card,
                  NightMatchColors.raised,
                  NightMatchColors.card,
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// Empty state drawn when there are no incoming or outgoing requests (`Network.dc.html`).
class NetworkEmptyView extends StatelessWidget {
  const NetworkEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      key: const Key('network-empty-view'),
      padding: const EdgeInsetsDirectional.only(top: 40),
      child: Column(
        children: [
          Text(
            l10n.networkEmptyTitle,
            style: context.matchText.headline.copyWith(fontSize: 26),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              l10n.networkEmptyMessage,
              style: context.matchText.body.copyWith(
                fontSize: 14,
                height: 1.7,
                color: NightMatchColors.muted,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

/// Section title with an Oswald count badge (`طلبات جاتلك 3` / `بعتلهم طلب 2`).
class NetworkSectionHeading extends StatelessWidget {
  const NetworkSectionHeading({
    required this.title,
    required this.count,
    required this.countColor,
    super.key,
  });

  final String title;
  final int count;
  final Color countColor;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text.rich(
      TextSpan(
        text: '$title ',
        style: context.matchText.title.copyWith(fontSize: 16, height: 1.3),
        children: [
          TextSpan(
            text: '$count',
            style: context.matchText.digits.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: countColor,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Formats [date] with Western digits (`0-9`) regardless of the active locale.
String formatNetworkDate(DateTime date, String localeCode) {
  final formatted = DateFormat.yMMMd(localeCode).format(date.toLocal());
  const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
  final buffer = StringBuffer();
  for (final codeUnit in formatted.codeUnits) {
    final index = arabicIndic.indexOf(String.fromCharCode(codeUnit));
    buffer.write(index == -1 ? String.fromCharCode(codeUnit) : '$index');
  }
  return buffer.toString();
}
