import 'package:flutter/material.dart';

import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// Account management actions card (`AccountScreen` + `Settings.dc.html` account group).
class AccountActionsCard extends StatelessWidget {
  const AccountActionsCard({
    required this.isBusy,
    required this.linkedIdentities,
    required this.onOpenSessions,
    required this.onSignOut,
    required this.onDeleteAccount,
    super.key,
  });

  final bool isBusy;
  final List<LinkedIdentity> linkedIdentities;
  final VoidCallback onOpenSessions;
  final VoidCallback onSignOut;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final linkedSummary = _formatLinkedProviders(linkedIdentities, l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.accountManageSectionTitle,
          style: context.matchText.caption.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: MatchSpacing.small),
        SolidCard(
          padding: EdgeInsets.zero,
          radius: MatchRadius.large,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(MatchRadius.large),
            child: Column(
              children: [
                _ActionRow(
                  rowKey: const Key('open-sessions'),
                  label: l10n.accountSignedInDevices,
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: NightMatchColors.muted,
                  ),
                  onTap: onOpenSessions,
                ),
                const _RowDivider(),
                _ActionRow(
                  label: l10n.accountLinkedAccountsLabel,
                  detail: linkedSummary,
                ),
                const _RowDivider(),
                _ActionRow(
                  rowKey: const Key('sign-out'),
                  label: l10n.accountSignOutLabel,
                  onTap: isBusy ? null : onSignOut,
                ),
                const _RowDivider(),
                _ActionRow(
                  rowKey: const Key('delete-account'),
                  label: l10n.accountDeleteLabel,
                  labelColor: NightMatchColors.wrong,
                  onTap: isBusy ? null : onDeleteAccount,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.label,
    this.rowKey,
    this.detail,
    this.trailing,
    this.labelColor,
    this.onTap,
  });

  final Key? rowKey;
  final String label;
  final String? detail;
  final Widget? trailing;
  final Color? labelColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: MatchSpacing.large,
        vertical: MatchSpacing.medium + 2,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: context.matchText.body.copyWith(
                fontWeight: FontWeight.w500,
                color: labelColor ?? NightMatchColors.ink,
              ),
            ),
          ),
          if (detail case final text?)
            Text(text, style: context.matchText.caption.copyWith(fontSize: 13)),
          ?trailing,
        ],
      ),
    );

    if (onTap == null && rowKey == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: rowKey,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: MatchSizes.touchTarget),
          child: content,
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: NightMatchColors.faintLine);
}

String _formatLinkedProviders(
  List<LinkedIdentity> identities,
  AppLocalizations l10n,
) {
  if (identities.isEmpty) return l10n.accountLinkedAccountsNone;
  final names = identities
      .map(
        (identity) => switch (identity.provider) {
          SignInProvider.google => 'Google',
          SignInProvider.facebook => 'Facebook',
          SignInProvider.x => 'X',
          SignInProvider.unknown => identity.label,
        },
      )
      .where((name) => name.isNotEmpty)
      .toSet();
  return names.isEmpty ? l10n.accountLinkedAccountsNone : names.join(', ');
}
