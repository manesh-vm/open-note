import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_note/features/notes/domain/note_name.dart';

void main() {
  group('NoteName', () {
    test('normalizes case and whitespace', () {
      expect(NoteName.normalize('  MyNote '), 'mynote');
    });

    test('accepts valid names', () {
      for (final n in ['abc', 'my-note_1', 'a' * 64]) {
        expect(NoteName.isValid(n), isTrue, reason: n);
      }
    });

    test('rejects invalid names', () {
      for (final n in ['', 'ab', 'a' * 65, 'has space', 'UPPER', 'a/b', 'a.b', '../x', 'é-note']) {
        expect(NoteName.isValid(n), isFalse, reason: n);
      }
    });

    test('generated names are valid and long', () {
      final name = NoteName.generate(Random(1));
      expect(name.length, NoteName.generatedLength);
      expect(NoteName.isValid(name), isTrue);
      expect(NoteName.generate(), isNot(NoteName.generate()));
    });
  });
}
