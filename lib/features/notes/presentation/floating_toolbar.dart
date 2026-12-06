import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:open_note/core/theme/tokens.dart';
import 'package:open_note/features/notes/application/note_sync_controller.dart';
import 'package:open_note/features/notes/presentation/share_sheet.dart';
import 'package:open_note/features/notes/presentation/sync_status_badge.dart';
import 'package:open_note/features/welcome/info_sheets.dart';
import 'package:open_note/shared/clipboard.dart';
import 'package:open_note/shared/download.dart';
import 'package:provider/provider.dart';

/// Pill-shaped action bar that floats over the editor.
class FloatingToolbar extends StatelessWidget {
  const FloatingToolbar({super.key, required this.noteName});

  final String noteName;

  void _download(BuildContext context) {
    final text = context.read<NoteSyncController>().editor.text;
    if (text.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Nothing to download yet')));
      return;
    }
    downloadTextFile('$noteName.txt', text);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 480;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Material(
            color: scheme.surfaceContainerHigh.withValues(alpha: 0.85),
            shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SyncStatusBadge(compact: compact),
                  const SizedBox(height: 20, child: VerticalDivider(width: AppSpacing.md)),
                  IconButton(
                    tooltip: 'Copy text',
                    icon: const Icon(Icons.content_copy_rounded),
                    onPressed: () => copyWithFeedback(
                      context,
                      context.read<NoteSyncController>().editor.text,
                      message: 'Text copied',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Download as .txt',
                    icon: const Icon(Icons.download_rounded),
                    onPressed: () => _download(context),
                  ),
                  IconButton(
                    tooltip: 'Open on another device',
                    icon: const Icon(Icons.qr_code_2_rounded),
                    onPressed: () => showShareSheet(context, noteName),
                  ),
                  IconButton(
                    tooltip: 'Disclaimer',
                    icon: const Icon(Icons.info_outline_rounded),
                    onPressed: () => showDisclaimer(context),
                  ),
                  IconButton(tooltip: 'Home', icon: const Icon(Icons.home_outlined), onPressed: () => context.go('/')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
