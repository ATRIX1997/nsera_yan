import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';
import 'widgets/nsera_logo_mark.dart';

/// Accueil : slides de présentation du projet, puis connexion ou inscription.
class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key});

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _IntroSlide {
  const _IntroSlide({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

class _LaunchScreenState extends State<LaunchScreen> with TickerProviderStateMixin {
  static const List<_IntroSlide> _slides = [
    _IntroSlide(
      icon: Icons.shield_rounded,
      title: 'Voyagez l’esprit tranquille',
      body:
          'N’Sera veille sur vos trajets importants : partage discret avec vos proches '
          'et filet de sécurité si quelque chose ne se passe pas comme prévu.',
    ),
    _IntroSlide(
      icon: Icons.route_rounded,
      title: 'Trajets depuis vos favoris',
      body:
          'Enregistrez vos destinations, lancez un trajet en quelques gestes '
          'et suivez statut, marge et arrivée prévue au même endroit.',
    ),
    _IntroSlide(
      icon: Icons.groups_rounded,
      title: 'Contacts de confiance',
      body:
          'Choisissez qui peut être informé en cas d’alerte. '
          'Vous gardez la main : confirmez votre arrivée ou indiquez que tout va bien.',
    ),
  ];

  static const int _lastIndex = 3;

  late final PageController _pageController;
  late final AnimationController _ambient;
  late final AnimationController _pulse;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _ambient = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _ambient.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _goLogin() => context.go('/auth/login');
  void _goSignup() => context.go('/auth/signup');

  /// « Passer » : connexion si déconnecté·e, sinon accès direct à l’app (évite la redirection login → /).
  void _onSkipIntro() {
    if (Supabase.instance.client.auth.currentSession != null) {
      context.go('/');
    } else {
      context.go('/auth/login');
    }
  }

  Future<void> _switchAccount() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      context.go('/auth/login');
    }
  }

  void _nextPage() {
    if (_pageIndex >= _lastIndex) {
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradientColors = isDark ? BrandColors.launchGradientDark : BrandColors.launchGradientLight;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _ambient,
        builder: (context, _) {
          final t = _ambient.value * 2 * math.pi;
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(math.cos(t * 0.35) * 0.55, -1),
                end: Alignment(math.sin(t * 0.28) * 0.45, 1.05),
                colors: gradientColors,
              ),
            ),
            child: Stack(
              children: [
                ..._floatingOrbs(isDark, t),
                SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: NseraLayout.space8,
                          vertical: NseraLayout.space8,
                        ),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _onSkipIntro,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white.withValues(alpha: 0.92),
                              minimumSize: const Size(48, 48),
                            ),
                            child: Text(
                              'Passer',
                              style: textTheme.labelLarge?.copyWith(
                                color: Colors.white.withValues(alpha: 0.92),
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.white54,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: _lastIndex + 1,
                          onPageChanged: (i) => setState(() => _pageIndex = i),
                          itemBuilder: (context, index) {
                            if (index < _slides.length) {
                              return _IntroSlidePage(
                                slide: _slides[index],
                                showLogo: index == 0,
                                pulse: _pulse,
                                textTheme: textTheme,
                              );
                            }
                            return _AuthCtaPage(
                              textTheme: textTheme,
                              loggedIn: Supabase.instance.client.auth.currentSession != null,
                              onLogin: _goLogin,
                              onSignup: _goSignup,
                              onContinueToApp: () => context.go('/'),
                              onSwitchAccount: _switchAccount,
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          NseraLayout.space24,
                          NseraLayout.space8,
                          NseraLayout.space24,
                          NseraLayout.space24,
                        ),
                        child: Column(
                          children: [
                            _PageDots(
                              count: _lastIndex + 1,
                              activeIndex: _pageIndex,
                            ),
                            if (_pageIndex < _lastIndex) ...[
                              SizedBox(height: NseraLayout.space16),
                              Semantics(
                                button: true,
                                label: 'Slide suivante',
                                child: FilledButton.icon(
                                  onPressed: _nextPage,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: BrandColors.primaryDeep,
                                    minimumSize: NseraLayout.ctaMinSize,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: NseraLayout.space24,
                                      vertical: 14,
                                    ),
                                  ),
                                  icon: const Icon(Icons.arrow_forward_rounded),
                                  label: const Text('Suivant'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _floatingOrbs(bool isDark, double t) {
    final a = isDark ? 0.06 : 0.12;
    return [
      Positioned(
        top: 80 + 12 * math.sin(t),
        right: -30,
        child: _orb(140, BrandColors.primaryLight.withValues(alpha: a)),
      ),
      Positioned(
        bottom: 220 + 10 * math.cos(t * 0.8),
        left: -40,
        child: _orb(120, BrandColors.accentBright.withValues(alpha: a * 0.9)),
      ),
    ];
  }

  Widget _orb(double d, Color color) {
    return IgnorePointer(
      child: Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}

class _IntroSlidePage extends StatelessWidget {
  const _IntroSlidePage({
    required this.slide,
    required this.showLogo,
    required this.pulse,
    required this.textTheme,
  });

  final _IntroSlide slide;
  final bool showLogo;
  final AnimationController pulse;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: NseraLayout.space24),
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showLogo) ...[
                  NseraLogoMark(
                    pulse: pulse,
                    size: 100,
                  ),
                  SizedBox(height: NseraLayout.space24),
                  Text(
                    'N’Sera',
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  SizedBox(height: NseraLayout.space8),
                  Text(
                    'Votre trajet, votre tranquillité.',
                    textAlign: TextAlign.center,
                    style: textTheme.titleSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.88),
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: NseraLayout.space32),
                ],
                Icon(
                  slide.icon,
                  size: showLogo ? 56 : 72,
                  color: Colors.white.withValues(alpha: 0.95),
                ),
                SizedBox(height: NseraLayout.space24),
                Text(
                  slide.title,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: NseraLayout.space16),
                Text(
                  slide.body,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AuthCtaPage extends StatelessWidget {
  const _AuthCtaPage({
    required this.textTheme,
    required this.loggedIn,
    required this.onLogin,
    required this.onSignup,
    required this.onContinueToApp,
    required this.onSwitchAccount,
  });

  final TextTheme textTheme;
  final bool loggedIn;
  final VoidCallback onLogin;
  final VoidCallback onSignup;
  final VoidCallback onContinueToApp;
  final Future<void> Function() onSwitchAccount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: NseraLayout.space24),
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.rocket_launch_rounded,
                  size: 64,
                  color: Colors.white.withValues(alpha: 0.95),
                ),
                SizedBox(height: NseraLayout.space24),
                Text(
                  'C’est parti',
                  textAlign: TextAlign.center,
                  style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: NseraLayout.space12),
                Text(
                  loggedIn
                      ? 'Vous êtes déjà connecté·e. Poursuivez vers l’app ou choisissez un autre compte.'
                      : 'Connectez-vous ou créez un compte pour utiliser N’Sera.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.45,
                  ),
                ),
                SizedBox(height: NseraLayout.space32),
                if (loggedIn) ...[
                  Semantics(
                    button: true,
                    label: 'Continuer vers l’app',
                    child: FilledButton(
                      onPressed: onContinueToApp,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: BrandColors.primaryDeep,
                        minimumSize: NseraLayout.ctaMinSize,
                      ),
                      child: const Text('Continuer vers l’app'),
                    ),
                  ),
                  SizedBox(height: NseraLayout.space12),
                  Semantics(
                    button: true,
                    label: 'Se connecter avec un autre compte',
                    child: OutlinedButton(
                      onPressed: () => unawaited(onSwitchAccount()),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70, width: 1.5),
                        minimumSize: NseraLayout.ctaMinSize,
                      ),
                      child: const Text('Autre compte'),
                    ),
                  ),
                ] else ...[
                  Semantics(
                    button: true,
                    label: 'Se connecter',
                    child: FilledButton(
                      onPressed: onLogin,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: BrandColors.primaryDeep,
                        minimumSize: NseraLayout.ctaMinSize,
                      ),
                      child: const Text('Se connecter'),
                    ),
                  ),
                  SizedBox(height: NseraLayout.space12),
                  Semantics(
                    button: true,
                    label: 'Créer un compte',
                    child: OutlinedButton(
                      onPressed: onSignup,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70, width: 1.5),
                        minimumSize: NseraLayout.ctaMinSize,
                      ),
                      child: const Text('Créer un compte'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({
    required this.count,
    required this.activeIndex,
  });

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 22 : 8,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: active
                ? Colors.white
                : Colors.white.withValues(alpha: 0.35),
          ),
        );
      }),
    );
  }
}
