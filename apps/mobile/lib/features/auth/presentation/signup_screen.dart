import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/auth/auth_validators.dart';
import '../../../core/auth/social_auth_service.dart';
import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';
import 'auth_shell.dart';
import 'widgets/auth_text_field.dart';
import 'widgets/social_auth_buttons.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pseudo = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _oauthBusy = false;

  @override
  void dispose() {
    _pseudo.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _loading = true);
    try {
      final pseudo = _pseudo.text.trim();
      final phone = _phone.text.trim();
      final res = await Supabase.instance.client.auth.signUp(
        email: _email.text.trim(),
        password: _password.text,
        data: {
          'display_name': pseudo,
          'phone': phone,
        },
      );
      if (!mounted) {
        return;
      }
      if (res.session != null) {
        context.go('/');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: const Text(
              'Compte créé. Vérifie ta boîte mail si la confirmation est activée sur le projet.',
            ),
          ),
        );
        context.go('/auth/login');
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(behavior: SnackBarBehavior.floating, content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Inscription impossible : $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _startSocialAuth(OAuthProvider provider) async {
    setState(() => _oauthBusy = true);
    try {
      final ok = await SocialAuthService.signInWithOAuth(provider);
      if (!mounted) {
        return;
      }
      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Impossible d’ouvrir le navigateur pour l’inscription.'),
          ),
        );
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(behavior: SnackBarBehavior.floating, content: Text(e.message)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Inscription sociale impossible : $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _oauthBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return AuthShell(
      title: 'Créer un compte',
      subtitle:
          'Pseudo, mobile et e-mail : on prépare ton profil N’Sera. Choisis un mot de passe solide.',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SocialAuthButtons(
              busy: _loading || _oauthBusy,
              onGoogle: () => _startSocialAuth(OAuthProvider.google),
              onFacebook: () => _startSocialAuth(OAuthProvider.facebook),
            ),
            const AuthMethodDivider(),
            AuthTextField(
              controller: _pseudo,
              label: 'Pseudo',
              icon: Icons.badge_outlined,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newUsername],
              helperText: 'Nom affiché dans l’app (2 à 32 caractères).',
              validator: AuthValidators.displayNameError,
            ),
            SizedBox(height: NseraLayout.space16),
            AuthTextField(
              controller: _phone,
              label: 'Téléphone',
              icon: Icons.phone_android_rounded,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              helperText: 'Mobile avec indicatif si besoin (ex. +33…).',
              validator: AuthValidators.phoneError,
            ),
            SizedBox(height: NseraLayout.space16),
            AuthTextField(
              controller: _email,
              label: 'E-mail',
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: AuthValidators.emailError,
            ),
            SizedBox(height: NseraLayout.space16),
            AuthTextField(
              controller: _password,
              label: 'Mot de passe',
              icon: Icons.lock_outline_rounded,
              obscureText: _obscure,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              helperText: 'Au moins 8 caractères.',
              suffixIcon: IconButton(
                tooltip: _obscure ? 'Afficher' : 'Masquer',
                icon: Icon(
                  _obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
              validator: AuthValidators.passwordError,
            ),
            SizedBox(height: NseraLayout.space16),
            AuthTextField(
              controller: _confirm,
              label: 'Confirmer le mot de passe',
              icon: Icons.lock_person_outlined,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onFieldSubmitted: (_) => _submit(),
              validator: (v) => AuthValidators.confirmPasswordError(_password.text, v),
            ),
            SizedBox(height: NseraLayout.space24),
            FilledButton(
              onPressed: _loading || _oauthBusy ? null : _submit,
              style: NseraLayout.primaryCtaStyle().copyWith(
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Créer mon compte'),
            ),
            SizedBox(height: NseraLayout.space12),
            TextButton(
              onPressed: _loading || _oauthBusy ? null : () => context.pop(),
              child: Text(
                'Déjà un compte ? Se connecter',
                style: textTheme.labelLarge?.copyWith(
                  color: BrandColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
