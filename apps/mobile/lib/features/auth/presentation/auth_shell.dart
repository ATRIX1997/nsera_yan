import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/brand_colors.dart';
import '../../../core/theme/nsera_layout.dart';

/// Auth : bandeau dégradé + carte formulaire (Material 3, marque N’Sera).
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = true,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final bool showBackButton;
  final Widget child;

  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/launch');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerLowest,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          final headerH = (h * 0.30).clamp(200.0, 280.0);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: headerH + 36,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        BrandColors.primaryDeep,
                        BrandColors.primary,
                        Color(0xFF1976A3),
                      ],
                      stops: [0.0, 0.55, 1.0],
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, NseraLayout.space24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showBackButton)
                            IconButton(
                              onPressed: () => _onBack(context),
                              icon: const Icon(Icons.arrow_back_rounded),
                              color: Colors.white,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.12),
                              ),
                            )
                          else
                            const SizedBox(height: 48),
                          const Spacer(),
                          Text(
                            title,
                            style: textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                            ),
                          ),
                          if (subtitle != null) ...[
                            const SizedBox(height: NseraLayout.space12),
                            Text(
                              subtitle!,
                              style: textTheme.bodyLarge?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                height: 1.4,
                              ),
                            ),
                          ],
                          const SizedBox(height: NseraLayout.space24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                top: headerH - 24,
                child: Material(
                  color: scheme.surface,
                  elevation: 6,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        NseraLayout.space24,
                        NseraLayout.space32,
                        NseraLayout.space24,
                        NseraLayout.space32 + bottomInset,
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: scheme.copyWith(primary: BrandColors.primary),
                        ),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
