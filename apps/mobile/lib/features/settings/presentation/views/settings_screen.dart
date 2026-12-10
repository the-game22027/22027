import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/design/components/screen_header.dart';
import 'package:the_game/core/design/components/solid_card.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/core/routing/app_routes.dart';
import 'package:the_game/core/routing/open_or_return_to.dart';
import 'package:the_game/features/settings/presentation/view_models/settings_view_model.dart';
import 'package:the_game/features/settings/presentation/widgets/language_segmented_control.dart';
import 'package:the_game/features/settings/presentation/widgets/settings_link_row.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// App settings (`Settings.dc.html`): language selector, the account group, and version footer.
/// The account group (devices, linked accounts, sign out, delete) exists only for a signed-in
/// player: the app layer passes [onSignOut] and [onDeleteAccount] then, so `settings` never imports
/// `features/account`, and a signed-out player sees the language alone.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    this.devicesDetail,
    this.linkedAccountsDetail,
    this.onSignOut,
    this.onDeleteAccount,
    super.key,
  });

  final String? devicesDetail;
  final String? linkedAccountsDetail;
  final VoidCallback? onSignOut;
  final VoidCallback? onDeleteAccount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selectedLanguage = ref.watch(
      settingsViewModelProvider.select((state) => state.selectedLanguage),
    );

    return Scaffold(
      backgroundColor: NightMatchColors.pitchNight,
      body: Column(
        children: [
          ScreenHeader(title: l10n.settingsTitle),
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                MatchSpacing.screenGutter,
                MatchSpacing.tiny,
                MatchSpacing.screenGutter,
                MatchSpacing.huge,
              ),
              children: [
                Text(
                  l10n.settingsLanguageSectionTitle,
                  style: context.matchText.caption.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: MatchSpacing.small),
                LanguageSegmentedControl(
                  selected: selectedLanguage,
                  onSelected: (language) {
                    // The language changes at once; saving it to disk can finish in the background.
                    unawaited(
                      ref
                          .read(settingsViewModelProvider.notifier)
                          .selectLanguage(language),
                    );
                  },
                ),
                const SizedBox(height: MatchSpacing.extraLarge),
                if (onSignOut != null && onDeleteAccount != null) ...[
                  _AccountGroup(
                    devicesDetail: devicesDetail,
                    linkedAccountsDetail: linkedAccountsDetail,
                    onSignOut: onSignOut!,
                    onDeleteAccount: onDeleteAccount!,
                  ),
                ],
                const SizedBox(height: MatchSpacing.extraLarge),
                Text(
                  l10n.settingsFooterLine,
                  textAlign: TextAlign.center,
                  style: context.matchText.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsRowDivider extends StatelessWidget {
  const _SettingsRowDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, thickness: 1, color: NightMatchColors.faintLine);
}

/// Devices, linked accounts, sign out and delete: what the account screen also offers, here for
/// a player who came to settings first.
class _AccountGroup extends StatelessWidget {
  const _AccountGroup({
    required this.devicesDetail,
    required this.linkedAccountsDetail,
    required this.onSignOut,
    required this.onDeleteAccount,
  });

  final String? devicesDetail;
  final String? linkedAccountsDetail;
  final VoidCallback onSignOut;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.settingsAccountSectionTitle,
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
                SettingsLinkRow(
                  key: const Key('settings-open-devices'),
                  label: l10n.settingsDevicesRow,
                  detail: devicesDetail,
                  onTap: () =>
                      context.openOrReturnTo(AppRoutes.accountSessions),
                ),
                const _SettingsRowDivider(),
                SettingsLinkRow(
                  key: const Key('settings-open-linked'),
                  label: l10n.settingsLinkedAccountsRow,
                  detail: linkedAccountsDetail,
                  onTap: () => context.openOrReturnTo(AppRoutes.account),
                ),
                const _SettingsRowDivider(),
                SettingsLinkRow(
                  key: const Key('settings-sign-out'),
                  label: l10n.settingsSignOutRow,
                  showChevron: false,
                  onTap: onSignOut,
                ),
                const _SettingsRowDivider(),
                SettingsLinkRow(
                  key: const Key('settings-delete-account'),
                  label: l10n.settingsDeleteAccountRow,
                  labelColor: NightMatchColors.wrong,
                  showChevron: false,
                  onTap: onDeleteAccount,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
