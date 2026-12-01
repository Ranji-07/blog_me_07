import 'package:flutter/material.dart';
import 'package:portfolio/core/app_theme.dart';

/// One retry pattern for section load failures: a message plus a Try again
/// button, shared by Home, About, Work, and Contact so every section reads
/// the same when content cannot load.
class SectionLoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const SectionLoadError(
      {super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, style: t.body.copyWith(color: t.text)),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
