import 'package:flutter/material.dart';
import 'package:open_note/core/theme/tokens.dart';
import 'package:open_note/features/notes/application/note_sync_controller.dart';
import 'package:provider/provider.dart';

/// Shows whether the note is saved; tapping it retries after an error.
class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({super.key, this.compact = false});

  /// Icon only, no text label.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final status = context.select<NoteSyncController, SyncStatus>((c) => c.status);
    final scheme = Theme.of(context).colorScheme;

    final (String label, Widget icon, Color color) = switch (status) {
      SyncStatus.saved => (
        'Saved',
        Icon(Icons.check_circle_outline_rounded, size: 18, color: scheme.primary),
        scheme.onSurfaceVariant,
      ),
      SyncStatus.pending || SyncStatus.saving => (
        'Saving...',
        SizedBox.square(
          dimension: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: scheme.onSurfaceVariant),
        ),
        scheme.onSurfaceVariant,
      ),
      SyncStatus.error => (
        'Not saved. Retry',
        Icon(Icons.cloud_off_rounded, size: 18, color: scheme.error),
        scheme.error,
      ),
    };

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 20,
          child: Center(
            child: AnimatedSwitcher(
              duration: AppMotion.fast,
              child: KeyedSubtree(key: ValueKey(status), child: icon),
            ),
          ),
        ),
        if (!compact) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color)),
        ],
      ],
    );

    return Semantics(
      liveRegion: true,
      label: label,
      button: status == SyncStatus.error,
      child: Tooltip(
        message: label,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: status == SyncStatus.error ? context.read<NoteSyncController>().retry : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: content,
          ),
        ),
      ),
    );
  }
}
