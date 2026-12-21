import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/auth_errors.dart';
import 'package:ahead/features/auth/auth_form_scaffold.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/features/auth/auth_validators.dart';
import 'package:ahead/features/auth/widgets/auth_error_banner.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';
import 'package:ahead/features/auth/widgets/password_field.dart';

/// S-1 sign-up (FR-1, PRD M1 US-M1-1). On success the student is signed in
/// and the auth gate moves her to My Day.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({
    required this.auth,
    required this.onGoToSignIn,
    super.key,
  });

  final AuthRepository auth;
  final VoidCallback onGoToSignIn;

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final result = await widget.auth.signUpWithEmail(
      name: _name.text.trim(),
      email: AuthValidators.normalizeEmail(_email.text),
      password: _password.text,
    );
    if (!mounted) return;
    switch (result) {
      case Ok():
        TextInput.finishAutofillContext();
        setState(() => _busy = false);
      case Err(:final error):
        setState(() {
          _busy = false;
          _error = authErrorText(AppLocalizations.of(context), error.kind);
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return AuthFormScaffold(
      title: AppLocalizations.of(context).authSignUpTitle,
      children: [
        Text(
          AppLocalizations.of(context).authSignUpIntro,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const DemoModeNotice(),
        AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  validator: (v) =>
                      AuthValidators.name(AppLocalizations.of(context), v),
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).authNameLabel,
                    errorMaxLines: 2,
                  ),
                ),
                SizedBox(height: context.tokens.spaceMd),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) =>
                      AuthValidators.email(AppLocalizations.of(context), v),
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).authEmailLabel,
                    errorMaxLines: 2,
                  ),
                ),
                SizedBox(height: context.tokens.spaceMd),
                PasswordField(
                  controller: _password,
                  label: AppLocalizations.of(context).authPasswordLabel,
                  helperText: AppLocalizations.of(context).authPasswordHint,
                  validator: (v) => AuthValidators.newPassword(
                    AppLocalizations.of(context),
                    v,
                  ),
                  autofillHints: const [AutofillHints.newPassword],
                ),
                SizedBox(height: context.tokens.spaceMd),
                PasswordField(
                  controller: _confirm,
                  label: AppLocalizations.of(context).authConfirmPasswordLabel,
                  validator: (value) => AuthValidators.confirmPassword(
                    AppLocalizations.of(context),
                    value,
                    _password.text,
                  ),
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  onSubmitted: _submit,
                ),
              ],
            ),
          ),
        ),
        if (error != null) AuthErrorBanner(message: error),
        AheadPrimaryButton(
          label: _busy
              ? AppLocalizations.of(context).authSigningUp
              : AppLocalizations.of(context).authSignUpAction,
          icon: Icons.person_add_alt_1,
          onPressed: _busy ? null : _submit,
        ),
        if (_busy) const LinearProgressIndicator(),
        TextButton(
          onPressed: _busy ? null : widget.onGoToSignIn,
          child: Text(AppLocalizations.of(context).authGoToSignIn),
        ),
      ],
    );
  }
}
