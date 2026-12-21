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

/// S-1 sign-in (FR-1, PRD M1 US-M1-2). On success the auth gate moves the
/// student to My Day; this screen does not navigate by itself.
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    required this.auth,
    required this.onGoToSignUp,
    super.key,
  });

  final AuthRepository auth;
  final VoidCallback onGoToSignUp;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _error = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final result = await widget.auth.signInWithEmail(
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
      title: AppLocalizations.of(context).authSignInTitle,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AheadEmoji(
              '🌤️',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(width: context.tokens.spaceSm),
            Expanded(
              child: Text(
                AppLocalizations.of(context).authWelcome,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ],
        ),
        const DemoModeNotice(),
        AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                  validator: (v) => AuthValidators.existingPassword(
                    AppLocalizations.of(context),
                    v,
                  ),
                  autofillHints: const [AutofillHints.password],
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
              ? AppLocalizations.of(context).authSigningIn
              : AppLocalizations.of(context).authSignInAction,
          icon: Icons.login,
          onPressed: _busy ? null : _submit,
        ),
        if (_busy) const LinearProgressIndicator(),
        TextButton(
          onPressed: _busy ? null : widget.onGoToSignUp,
          child: Text(AppLocalizations.of(context).authGoToSignUp),
        ),
      ],
    );
  }
}
