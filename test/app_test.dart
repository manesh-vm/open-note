import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_note/app.dart';

import 'support/fake_notes_repository.dart';

Future<void> pumpApp(WidgetTester tester, FakeNotesRepository repo, {String? location}) async {
  await tester.binding.setSurfaceSize(const Size(1000, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(OpenNoteApp(repository: repo, initialLocation: location));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  testWidgets('welcome page shows the title and rejects an invalid name', (tester) async {
    await pumpApp(tester, FakeNotesRepository());

    expect(find.text('Open Note'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'ab');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pump();

    expect(find.textContaining('Use 3-64 letters'), findsOneWidget);
    expect(find.text('Start typing...'), findsNothing);
  });

  testWidgets('a valid name opens the note, and typing saves it', (tester) async {
    final repo = FakeNotesRepository();
    await pumpApp(tester, repo);

    await tester.enterText(find.byType(TextField), 'MyNote');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pump(const Duration(milliseconds: 400));

    repo.emit('mynote', null);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Start typing...'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump(const Duration(seconds: 4));

    expect(repo.saved, [('mynote', 'hello')]);
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('an existing note is shown in the editor', (tester) async {
    final repo = FakeNotesRepository();
    await pumpApp(tester, repo, location: '/shared');

    repo.emit('shared', 'text from another device');
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('text from another device'), findsOneWidget);
  });

  testWidgets('an invalid note address returns home with a message', (tester) async {
    await pumpApp(tester, FakeNotesRepository(), location: '/a');

    expect(find.textContaining('not valid'), findsOneWidget);
  });

  testWidgets('a failed save is shown and can be retried', (tester) async {
    final repo = FakeNotesRepository();
    await pumpApp(tester, repo, location: '/shared');
    repo.emit('shared', null);
    await tester.pump(const Duration(milliseconds: 400));

    repo.saveError = Exception('denied');
    await tester.enterText(find.byType(TextField), 'draft');
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Not saved. Retry'), findsOneWidget);

    repo.saveError = null;
    await tester.tap(find.text('Not saved. Retry'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(repo.saved, [('shared', 'draft')]);
    expect(find.text('Saved'), findsOneWidget);
  });
}
