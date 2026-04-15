import 'package:flutter/material.dart';

import '../theme/brand_colors.dart';
import '../theme/nsera_layout.dart';

/// État vide centré (liste, onboarding secondaire, etc.).
class NseraEmptyState extends StatelessWidget {
  const NseraEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(NseraLayout.space32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: BrandColors.primary.withValues(alpha: 0.42),
            ),
            SizedBox(height: NseraLayout.space24),
            Text(
              title,
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            if (message != null && message!.isNotEmpty) ...[
              SizedBox(height: NseraLayout.space12),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ],
            if (action != null) ...[
              SizedBox(height: NseraLayout.space24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Erreur plein écran avec réessai.
class NseraErrorState extends StatelessWidget {
  const NseraErrorState({
    super.key,
    required this.message,
    required this.onRetry,
    this.title,
  });

  final String message;
  final VoidCallback onRetry;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(NseraLayout.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 56,
              color: scheme.error,
            ),
            SizedBox(height: NseraLayout.space16),
            if (title != null)
              Text(
                title!,
                textAlign: TextAlign.center,
                style: text.titleMedium?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (title != null) SizedBox(height: NseraLayout.space8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: scheme.onSurface),
            ),
            SizedBox(height: NseraLayout.space24),
            FilledButton.icon(
              onPressed: onRetry,
              style: NseraLayout.primaryCtaStyle(),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bandeau d’erreur compact (carte ou section).
class NseraInlineErrorBlock extends StatelessWidget {
  const NseraInlineErrorBlock({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Réessayer',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      color: scheme.errorContainer,
      borderRadius: BorderRadius.circular(NseraLayout.cardRadius),
      child: Padding(
        padding: const EdgeInsets.all(NseraLayout.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.error_outline_rounded, color: scheme.onErrorContainer),
                SizedBox(width: NseraLayout.space12),
                Expanded(
                  child: Text(
                    message,
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onErrorContainer,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            if (onRetry != null) ...[
              SizedBox(height: NseraLayout.space12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(retryLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
