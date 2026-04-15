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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pseudo = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  bool _oauthBusy = false;

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    _pseudo.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _sanitizeReturnTo(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    final decoded = Uri.decodeComponent(raw);
    if (!decoded.startsWith('/') || decoded.startsWith('//')) {
      return null;
    }
    if (decoded.startsWith('/auth')) {
      return null;
    }
    return decoded;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _loading = true);
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (!mounted) {
        return;
      }
      final from = _sanitizeReturnTo(GoRouterState.of(context).uri.queryParameters['from']);
      context.go(from ?? '/');
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(e.message),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Connexion impossible : $e'),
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
            content: Text('Impossible d’ouvrir le navigateur pour la connexion.'),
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
            content: Text('Connexion sociale impossible : $e'),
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
      title: 'Connexion',
      subtitle:
          'Ravi de te revoir. La connexion se fait avec ton e-mail et ton mot de passe ; le mobile et le pseudo sont indicatifs (optionnels).',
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
              controller: _phone,
              label: 'Téléphone',
              icon: Icons.phone_android_rounded,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              helperText: 'Optionnel — même numéro qu’à l’inscription si tu veux t’en souvenir.',
              validator: AuthValidators.phoneErrorOptional,
            ),
            SizedBox(height: NseraLayout.space16),
            AuthTextField(
              controller: _pseudo,
              label: 'Pseudo',
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              helperText: 'Optionnel — rappel du nom affiché sur ton compte.',
              validator: AuthValidators.displayNameErrorOptional,
            ),
            SizedBox(height: NseraLayout.space16),
            AuthTextField(
              controller: _password,
              label: 'Mot de passe',
              icon: Icons.lock_outline_rounded,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _submit(),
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _loading || _oauthBusy ? null : () => context.push('/auth/forgot-password'),
                child: Text(
                  'Mot de passe oublié ?',
                  style: textTheme.labelLarge?.copyWith(
                    color: BrandColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(height: NseraLayout.space8),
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
                  : const Text('Se connecter'),
            ),
            SizedBox(height: NseraLayout.space24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Pas encore de compte ?', style: textTheme.bodyMedium),
                TextButton(
                  onPressed: _loading || _oauthBusy ? null : () => context.push('/auth/signup'),
                  child: Text(
                    'S’inscrire',
                    style: textTheme.labelLarge?.copyWith(
                      color: BrandColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
