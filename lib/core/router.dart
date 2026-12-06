import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:open_note/features/notes/domain/note_name.dart';
import 'package:open_note/features/notes/presentation/note_page.dart';
import 'package:open_note/features/welcome/welcome_page.dart';

CustomTransitionPage<void> _fade(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 200),
    transitionsBuilder: (context, animation, secondary, child) => FadeTransition(opacity: animation, child: child),
  );
}

GoRouter createRouter({String? initialLocation}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) =>
            _fade(state, WelcomePage(invalidName: state.uri.queryParameters['invalid'] == '1')),
      ),
      GoRoute(
        path: '/:noteId',
        redirect: (context, state) {
          final id = state.pathParameters['noteId']!;
          final normalized = NoteName.normalize(id);
          if (!NoteName.isValid(normalized)) return '/?invalid=1';
          // One canonical URL per note.
          return normalized == id ? null : '/$normalized';
        },
        pageBuilder: (context, state) => _fade(state, NotePage(noteName: state.pathParameters['noteId']!)),
      ),
    ],
  );
}
