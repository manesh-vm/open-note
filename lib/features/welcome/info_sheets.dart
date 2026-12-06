import 'package:flutter/material.dart';
import 'package:open_note/core/theme/tokens.dart';
import 'package:open_note/shared/adaptive_sheet.dart';
import 'package:open_note/shared/app_config.dart';

void showHowItWorks(BuildContext context) {
  showAdaptiveSheet(context, builder: (_) => const _HowItWorks());
}

void showDisclaimer(BuildContext context) {
  showAdaptiveSheet(context, builder: (_) => const _Disclaimer());
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const steps = [
      ('Name a note', 'Pick any name, for example "mynote", or generate a random one.'),
      ('Open the link', 'Your note lives at ${AppConfig.publicHost}/mynote. Open that address on any device.'),
      ('Type anywhere', 'Text you type or paste appears on every device that has the note open.'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetHeader(icon: Icons.help_outline_rounded, title: 'How it works'),
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    '${i + 1}',
                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(steps[i].$1, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        steps[i].$2,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Text(
          'Anyone with a note\'s address can read and edit it. Keep sensitive information out.',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetHeader(icon: Icons.shield_outlined, title: 'Before you share'),
        Text(
          'Open Note is built for temporary text sharing. Never share passwords, keys, financial data or anything '
          'private. Anyone who has a note\'s address can read and change it.',
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
        ),
      ],
    );
  }
}
