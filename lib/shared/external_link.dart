// Opens links in a new browser tab; a no-op where `dart:js_interop` is unavailable (VM tests).
export 'package:open_note/shared/external_link_stub.dart'
    if (dart.library.js_interop) 'package:open_note/shared/external_link_web.dart';
