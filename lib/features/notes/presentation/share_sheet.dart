import 'package:flutter/material.dart';
import 'package:open_note/core/theme/tokens.dart';
import 'package:open_note/shared/adaptive_sheet.dart';
import 'package:open_note/shared/app_config.dart';
import 'package:open_note/shared/clipboard.dart';
import 'package:qr_flutter/qr_flutter.dart';

void showShareSheet(BuildContext context, String noteName) {
  showAdaptiveSheet(context, builder: (_) => ShareSheet(noteName: noteName));
}

class ShareSheet extends StatelessWidget {
  const ShareSheet({super.key, required this.noteName});

  final String noteName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = AppConfig.noteUrl(noteName);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SheetHeader(icon: Icons.qr_code_2_rounded, title: 'Open on another device'),
        Text(
          'Scan the code with your phone, or copy the link.',
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: Semantics(
            label: 'QR code for $url',
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.lg)),
              child: QrImageView(data: url, size: 200, backgroundColor: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        SelectableText(url, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.lg),
        FilledButton.tonalIcon(
          onPressed: () => copyWithFeedback(context, url, message: 'Link copied'),
          icon: const Icon(Icons.link_rounded),
          label: const Text('Copy link'),
        ),
      ],
    );
  }
}
