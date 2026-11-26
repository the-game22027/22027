import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/presentation/view_models/profile_form_errors.dart';
import 'package:the_game/features/account/presentation/view_models/profile_view_model.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

/// The editable profile fields; saving sends only what changed, then goes back.
class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({super.key, required this.profile});

  final PlayerAccountProfile profile;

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
  bool _isSaving = false;
  ProfileFormErrors _errors = const ProfileFormErrors();

  @override
  void dispose() {
    _displayNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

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
          );
      if (!mounted) return;
      if (!hasSaved) {
        context.pop();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).profileSaved)),
      );
      context.pop();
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
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_errors.form case final formError?)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 16),
                child: Text(
                  formError,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            TextFormField(
              key: const Key('profile-display-name'),
              controller: _displayNameController,
              decoration: InputDecoration(
                labelText: l10n.displayNameLabel,
                errorText: _errors.displayName,
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.fieldRequiredMessage
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('profile-username'),
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: l10n.usernameLabel,
                helperText: l10n.usernameHelper,
                errorText: _errors.username,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('profile-save'),
              onPressed: _isSaving ? null : _saveChangedFields,
              child: Text(l10n.saveButton),
            ),
          ],
        ),
      ),
    );
  }
}
