import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_note/core/theme/tokens.dart';
import 'package:open_note/features/notes/application/note_sync_controller.dart';
import 'package:open_note/features/notes/data/note.dart';
import 'package:open_note/shared/app_config.dart';
import 'package:open_note/shared/clipboard.dart';
import 'package:provider/provider.dart';

/// Full-bleed editor: a quiet address line above a readable text column.
class NoteEditor extends StatelessWidget {
  const NoteEditor({super.key, required this.noteName});

  final String noteName;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < AppLayout.compactWidth;
    final state = context.select<NoteSyncController, (bool, bool)>((c) => (c.loading, c.loadFailed));
    final (loading, failed) = state;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.editorMaxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: compact ? AppSpacing.xl - 4 : AppSpacing.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _AddressLine(noteName: noteName),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.normal,
                  child: loading
                      ? const Center(key: ValueKey('loading'), child: _Spinner())
                      : failed
                      ? const _LoadError(key: ValueKey('error'))
                      : const _TextArea(key: ValueKey('text')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddressLine extends StatelessWidget {
  const _AddressLine({required this.noteName});

  final String noteName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Tooltip(
          message: 'Copy link',
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.md),
            onTap: () => copyWithFeedback(context, AppConfig.noteUrl(noteName), message: 'Link copied'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
              child: Text(
                '${AppConfig.displayHost}/$noteName',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TextArea extends StatelessWidget {
  const _TextArea({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<NoteSyncController>();
    final theme = Theme.of(context);
    return TextField(
      controller: controller.editor,
      onChanged: (_) => controller.onEdited(),
      inputFormatters: [LengthLimitingTextInputFormatter(Note.maxContentLength)],
      maxLines: null,
      expands: true,
      textAlignVertical: TextAlignVertical.top,
      style: theme.textTheme.bodyLarge,
      cursorColor: theme.colorScheme.primary,
      decoration: InputDecoration(
        hintText: 'Start typing...',
        hintStyle: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
        ),
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        // Room at the bottom so the last lines clear the floating toolbar.
        contentPadding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm, 120),
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading note',
      child: const SizedBox.square(dimension: 28, child: CircularProgressIndicator(strokeWidth: 2.5)),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_off_rounded, size: 40, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: AppSpacing.lg),
          Text('Could not load this note', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Check your connection and try again.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.tonal(onPressed: context.read<NoteSyncController>().retry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
