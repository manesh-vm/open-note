import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_note/features/notes/domain/text_merger.dart';

MergeResult merge(String base, String remote, String local, int caret) => TextMerger.merge(
  base: base,
  remote: remote,
  local: local,
  selection: TextSelection.collapsed(offset: caret),
);

void main() {
  group('TextMerger', () {
    test('applies a remote edit to unchanged local text', () {
      final r = merge('hello world', 'hello brave world', 'hello world', 11);
      expect(r.text, 'hello brave world');
      expect(r.selection.baseOffset, 17); // caret at the end stays at the end
    });

    test('keeps both a remote edit and a local edit', () {
      final r = merge('one two', 'one two three', 'zero one two', 0);
      expect(r.text, 'zero one two three');
    });

    test('remote insert before the caret shifts the caret', () {
      final r = merge('abcdef', 'XXabcdef', 'abcdef', 3);
      expect(r.text, 'XXabcdef');
      expect(r.selection.baseOffset, 5);
    });

    test('remote insert after the caret leaves the caret in place', () {
      final r = merge('abcdef', 'abcdefXX', 'abcdef', 2);
      expect(r.text, 'abcdefXX');
      expect(r.selection.baseOffset, 2);
    });

    test('caret inside deleted text moves to the deletion point', () {
      final r = merge('abcdef', 'af', 'abcdef', 3);
      expect(r.text, 'af');
      expect(r.selection.baseOffset, 1);
    });

    test('maps both ends of a range selection', () {
      final r = TextMerger.merge(
        base: 'abcdef',
        remote: 'XXabcdef',
        local: 'abcdef',
        selection: const TextSelection(baseOffset: 1, extentOffset: 4),
      );
      expect(r.selection.baseOffset, 3);
      expect(r.selection.extentOffset, 6);
    });

    test('leaves an invalid selection alone', () {
      final r = TextMerger.merge(
        base: 'a',
        remote: 'ab',
        local: 'a',
        selection: const TextSelection.collapsed(offset: -1),
      );
      expect(r.text, 'ab');
      expect(r.selection.isValid, isFalse);
    });

    test('never returns an offset outside the text', () {
      final r = merge('a long line of text', 'a', 'a long line of text', 19);
      expect(r.selection.baseOffset, inInclusiveRange(0, r.text.length));
    });
  });
}
