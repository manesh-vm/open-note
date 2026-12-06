import 'package:flutter/material.dart';
import 'package:open_note/core/theme/tokens.dart';
import 'package:open_note/features/notes/application/note_sync_controller.dart';
import 'package:open_note/features/notes/data/notes_repository.dart';
import 'package:open_note/features/notes/presentation/floating_toolbar.dart';
import 'package:open_note/features/notes/presentation/note_editor.dart';
import 'package:provider/provider.dart';

/// One shared note: full-bleed editor with a floating toolbar.
class NotePage extends StatelessWidget {
  const NotePage({super.key, required this.noteName});

  final String noteName;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<NoteSyncController>(
      key: ValueKey(noteName),
      create: (context) => NoteSyncController(repository: context.read<NotesRepository>(), noteId: noteName),
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(child: NoteEditor(noteName: noteName)),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: FloatingToolbar(noteName: noteName),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
