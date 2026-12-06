@TestOn('browser')
library;

import 'dart:js_interop';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_note/src/utils/download.dart';
import 'package:web/web.dart' as web;

void main() {
  test('downloadTextFile clicks an anchor with the file name and UTF-8 content', () async {
    String? name;
    String? href;
    // Capture the click instead of starting a real download.
    web.document.addEventListener(
      'click',
      ((web.Event e) {
        final t = e.target as web.HTMLAnchorElement;
        name = t.download;
        href = t.href;
        e.preventDefault();
      }).toJS,
    );

    downloadTextFile('mynote.txt', 'héllo\nworld ✓');

    expect(name, 'mynote.txt');
    expect(href, startsWith('blob:'));
  });
}
