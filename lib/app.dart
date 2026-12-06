import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:open_note/core/router.dart';
import 'package:open_note/core/theme/app_theme.dart';
import 'package:open_note/features/notes/data/firestore_notes_repository.dart';
import 'package:open_note/features/notes/data/notes_repository.dart';
import 'package:provider/provider.dart';

class OpenNoteApp extends StatefulWidget {
  /// [repository] and [initialLocation] exist so tests can run without Firebase.
  const OpenNoteApp({super.key, this.repository, this.initialLocation});

  final NotesRepository? repository;
  final String? initialLocation;

  @override
  State<OpenNoteApp> createState() => _OpenNoteAppState();
}

class _OpenNoteAppState extends State<OpenNoteApp> {
  late final NotesRepository _repository = widget.repository ?? FirestoreNotesRepository();
  late final GoRouter _router = createRouter(initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Provider<NotesRepository>.value(
      value: _repository,
      child: MaterialApp.router(
        title: 'Open Note',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        routerConfig: _router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
