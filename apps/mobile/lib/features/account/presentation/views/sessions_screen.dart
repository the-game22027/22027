import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:the_game/core/design/components/message_cards.dart';
import 'package:the_game/core/design/components/pill.dart';
import 'package:the_game/core/design/components/pull_to_refresh.dart';
import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/components/status_views.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/errors/describe_error_for_user.dart';
import 'package:the_game/features/account/domain/models/player_session.dart';
import 'package:the_game/features/account/presentation/view_models/sessions_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  Future<void> _confirmAndRevoke(
    BuildContext context,
    WidgetRef ref,
    PlayerSession session,
  ) async {
    final l10n = AppLocalizations.of(context);
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.revokeSessionConfirmTitle),
        content: Text(l10n.revokeSessionConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            key: const Key('confirm-revoke-session'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.signOutButton),
          ),
        ],
      ),
    );
    if (isConfirmed != true) return;

    final error = await ref
        .read(sessionsViewModelProvider.notifier)
        .revoke(session);
    if (error == null || !context.mounted) return;
    TopNotice.show(context, describeErrorForUser(error, l10n));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sessions = ref.watch(sessionsViewModelProvider);
    final sessionsError = sessions.error;
    final showOfflineBanner =
        sessionsError != null && isOfflineError(sessionsError);
    return Scaffold(
      backgroundColor: NightMatchColors.pitchNight,
      body: Column(
        children: [
          if (showOfflineBanner)
            SafeArea(
              bottom: false,
              child: OfflineBanner(message: l10n.accountOfflineBanner),
            ),
          ScreenHeader(title: l10n.sessionsTitle),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.screenGutter,
                MatchSpacing.small,
                MatchSpacing.screenGutter,
                MatchSpacing.huge,
              ),
              child: switch (sessions) {
                AsyncData(:final value) when value.isEmpty => EmptyState(
                  title: l10n.accountSessionsEmptyTitle,
                  message: l10n.accountSessionsEmptyMessage,
                ),
                AsyncData(:final value) => PullToRefresh(
                  onRefresh: () async {
                    ref.invalidate(sessionsViewModelProvider);
                    await ref.read(sessionsViewModelProvider.future);
                  },
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: value.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: MatchSpacing.small),
                    itemBuilder: (context, index) => _SessionRow(
                      session: value[index],
                      onRevoke: () =>
                          _confirmAndRevoke(context, ref, value[index]),
                    ),
                  ),
                ),
                AsyncError(:final error) => ErrorCard(
                  title: l10n.sessionsTitle,
                  message: describeErrorForUser(error, l10n),
                  retryLabel: l10n.tryAgainButton,
                  onRetry: () => ref.invalidate(sessionsViewModelProvider),
                ),
                _ => const LoadingCards(count: 2),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.onRevoke});

  final PlayerSession session;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SolidCard(
      key: Key('session-${session.id}'),
      radius: MatchRadius.large,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: MatchSpacing.medium,
      ),
      child: Row(
        children: [
          Icon(
            session.platform == 'ios'
                ? Icons.phone_iphone
                : Icons.phone_android,
            color: NightMatchColors.muted,
          ),
          const SizedBox(width: MatchSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _describeDevice(session, l10n),
                  style: context.matchText.body.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (session.lastUsedAt case final lastUsedAt?) ...[
                  const SizedBox(height: MatchSpacing.tiny),
                  Text(
                    l10n.sessionLastUsed(
                      _formatLocalDateTime(lastUsedAt, context),
                    ),
                    style: context.matchText.caption,
                  ),
                ],
              ],
            ),
          ),
          if (session.isThisDevice) ...[
            const SizedBox(width: MatchSpacing.small),
            Pill(label: l10n.thisDeviceBadge, color: NightMatchColors.right),
          ],
          IconButton(
            key: Key('revoke-session-${session.id}'),
            tooltip: l10n.revokeSessionTooltip,
            icon: const Icon(Icons.logout, color: NightMatchColors.muted),
            onPressed: onRevoke,
          ),
        ],
      ),
    );
  }
}

String _describeDevice(PlayerSession session, AppLocalizations l10n) {
  if (session.deviceName case final name? when name.isNotEmpty) return name;
  return switch (session.platform) {
    'android' => 'Android',
    'ios' => 'iOS',
    'web' => 'Web',
    _ => l10n.unknownDevice,
  };
}

/// The server sends UTC; players read their own time zone, in the app language.
String _formatLocalDateTime(DateTime utc, BuildContext context) {
  final localeCode = Localizations.localeOf(context).languageCode;
  return DateFormat.yMMMd(localeCode).add_jm().format(utc.toLocal());
}
