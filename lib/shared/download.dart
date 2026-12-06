// Browser file download; a no-op where `dart:js_interop` is unavailable (VM tests).
export 'package:open_note/shared/download_stub.dart'
    if (dart.library.js_interop) 'package:open_note/shared/download_web.dart';
