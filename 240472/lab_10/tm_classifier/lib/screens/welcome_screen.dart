import 'package:flutter/material.dart';
import '../services/classifier.dart';
import '../theme/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.classifier,
    required this.onRetry,
    required this.onGetStarted,
  });

  final bool isLoading;
  final String? errorMessage;
  final Classifier? classifier;
  final VoidCallback onRetry;
  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(
                Icons.center_focus_strong_rounded,
                size: 72,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppTheme.spacingMd),
              Text(
                'Teach It, Ship It',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingSm),
              Text(
                'Offline on-device image classifier powered by your custom TensorFlow Lite model.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingLg),
              if (isLoading) ...[
                const Center(child: CircularProgressIndicator()),
                const SizedBox(height: AppTheme.spacingMd),
                Text(
                  'Loading TensorFlow Lite interpreter...',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ] else if (errorMessage != null) ...[
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: theme.colorScheme.onErrorContainer,
                        ),
                        const SizedBox(height: AppTheme.spacingSm),
                        Text(
                          errorMessage!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingMd),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry Loading Model'),
                ),
              ] else if (classifier != null) ...[
                Text(
                  'Recognised Classes (${classifier!.labels.length})',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.spacingSm),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppTheme.spacingSm,
                  runSpacing: AppTheme.spacingSm,
                  children: [
                    for (final label in classifier!.labels)
                      Chip(label: Text(label)),
                  ],
                ),
              ],
              const Spacer(),
              FilledButton(
                onPressed: (!isLoading && classifier != null) ? onGetStarted : null,
                child: const Text('Get started'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}