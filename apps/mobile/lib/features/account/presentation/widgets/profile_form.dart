import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/core/design/components/match_buttons.dart';
import 'package:the_game/core/design/components/top_notice.dart';
import 'package:the_game/core/design/match_spacing.dart';
import 'package:the_game/core/design/match_typography.dart';
import 'package:the_game/core/design/night_match_colors.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/presentation/view_models/profile_form_errors.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';
import 'package:the_game/features/account/presentation/widgets/favourite_team_picker.dart';
import 'package:the_game/features/account/presentation/widgets/player_card_fields.dart';
import 'package:the_game/features/account/presentation/widgets/player_card_preview.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

final _usernamePattern = RegExp(r'^[A-Za-z0-9_]{3,20}$');

/// Night match player-card form used for first-time setup (`PlayerCardSetup.dc.html`) and
/// profile editing; saving sends only what changed.
class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({
    required this.profile,
    this.submitLabel,
    this.teams = const [],
    this.onSaved,
    super.key,
  });

  final PlayerAccountProfile profile;
  final String? submitLabel;
  final List<FavouriteTeamOption> teams;
  final VoidCallback? onSaved;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _displayNameController = TextEditingController(
    text: widget.profile.displayName,
  );
  late final _usernameController = TextEditingController(
    text: widget.profile.username ?? '',
  );
  late String? _selectedTeamId = widget.profile.favouriteTeamId;
  bool _isSaving = false;
  ProfileFormErrors _errors = const ProfileFormErrors();

  @override
  void dispose() {
    _displayNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  String? get _selectedTeamName => widget.teams
      .where((team) => team.id == _selectedTeamId)
      .firstOrNull
      ?.name;

  Future<void> _saveChangedFields() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errors = const ProfileFormErrors();
    });
    try {
      final hasSaved = await ref
          .read(profileViewModelProvider.notifier)
          .saveChangedFields(
            displayName: _displayNameController.text.trim(),
            username: _usernameController.text.trim(),
            favouriteTeamId: _selectedTeamId,
            updateFavouriteTeam: widget.teams.isNotEmpty,
          );
      if (!mounted) return;
      if (hasSaved && widget.onSaved == null) {
        TopNotice.show(context, AppLocalizations.of(context).profileSaved);
      }
      if (widget.onSaved != null) {
        widget.onSaved!();
      } else {
        context.pop();
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errors = assignProfileSaveErrorToFields(
          error,
          AppLocalizations.of(context),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final usernameText = _usernameController.text;
    final hasValidFormat =
        usernameText.isEmpty || _usernamePattern.hasMatch(usernameText);
    final usernameError =
        _errors.username ??
        (hasValidFormat ? null : l10n.signInUsernameFormatError);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: MatchSpacing.screenGutter,
              vertical: MatchSpacing.small,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PlayerCardPreview(
                    displayName: _displayNameController.text,
                    username: usernameText,
                    avatarUrl: widget.profile.avatarUrl,
                    favouriteTeamName: _selectedTeamName,
                  ),
                  const SizedBox(height: MatchSpacing.large),
                  if (_errors.form case final formError?) ...[
                    Text(
                      formError,
                      style: context.matchText.caption.copyWith(
                        fontSize: 13,
                        color: NightMatchColors.wrong,
                      ),
                    ),
                    const SizedBox(height: MatchSpacing.medium),
                  ],
                  PlayerCardFields(
                    displayNameController: _displayNameController,
                    usernameController: _usernameController,
                    displayNameError: _errors.displayName,
                    usernameError: usernameError,
                    onDisplayNameChanged: (_) => setState(() {}),
                    onUsernameChanged: (_) => setState(() {
                      if (_errors.username != null) {
                        _errors = ProfileFormErrors(
                          displayName: _errors.displayName,
                          form: _errors.form,
                        );
                      }
                    }),
                  ),
                  if (widget.teams.isNotEmpty) ...[
                    const SizedBox(height: MatchSpacing.large),
                    FavouriteTeamPicker(
                      teams: widget.teams,
                      selectedTeamId: _selectedTeamId,
                      onSelected: (teamId) =>
                          setState(() => _selectedTeamId = teamId),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            MatchSpacing.screenGutter,
            MatchSpacing.medium,
            MatchSpacing.screenGutter,
            MatchSpacing.bottomSafeGap,
          ),
          child: AccentButton(
            key: const Key('profile-save'),
            label: widget.submitLabel ?? l10n.saveButton,
            isBusy: _isSaving,
            onPressed: _saveChangedFields,
          ),
        ),
      ],
    );
  }
}
