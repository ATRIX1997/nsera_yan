import 'package:flutter/material.dart';

import '../../../../core/theme/nsera_layout.dart';

/// Boutons Google / Facebook (styles distincts, hauteur CTA).
class SocialAuthButtons extends StatelessWidget {
  const SocialAuthButtons({
    super.key,
    required this.busy,
    required this.onGoogle,
    required this.onFacebook,
  });

  final bool busy;
  final VoidCallback onGoogle;
  final VoidCallback onFacebook;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton(
          onPressed: busy ? null : onGoogle,
          style: OutlinedButton.styleFrom(
            minimumSize: NseraLayout.ctaMinSize,
            padding: const EdgeInsets.symmetric(horizontal: NseraLayout.space20, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            side: BorderSide(color: scheme.outline.withValues(alpha: 0.45)),
            backgroundColor: scheme.surface,
            foregroundColor: scheme.onSurface,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _GoogleMark(size: 22),
              const SizedBox(width: 12),
              Text(
                'Continuer avec Google',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        SizedBox(height: NseraLayout.space12),
        FilledButton(
          onPressed: busy ? null : onFacebook,
          style: FilledButton.styleFrom(
            minimumSize: NseraLayout.ctaMinSize,
            padding: const EdgeInsets.symmetric(horizontal: NseraLayout.space20, vertical: 14),
            backgroundColor: const Color(0xFF1877F2),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.facebook_rounded, size: 24),
              const SizedBox(width: 10),
              Text(
                'Continuer avec Facebook',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// « G » approximatif (évite dépendance assets ; proche du branding Google).
class _GoogleMark extends StatelessWidget {
  const _GoogleMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size * 0.2),
          border: Border.all(color: const Color(0xFFdadce0)),
        ),
        child: Center(
          child: Text(
            'G',
            style: TextStyle(
              fontSize: size * 0.55,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF4285F4),
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

/// Libellé + ligne « ou » pour séparer OAuth et formulaire e-mail.
class AuthMethodDivider extends StatelessWidget {
  const AuthMethodDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NseraLayout.space20),
      child: Row(
        children: [
          Expanded(child: Divider(color: scheme.outline.withValues(alpha: 0.35))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: NseraLayout.space16),
            child: Text(
              'ou avec ton e-mail',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(child: Divider(color: scheme.outline.withValues(alpha: 0.35))),
        ],
      ),
    );
  }
}
