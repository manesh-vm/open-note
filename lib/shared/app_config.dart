/// Public identity of the deployed app.
class AppConfig {
  const AppConfig._();

  static const String publicHost = 'note.weyem.in';
  static const String repositoryUrl = 'https://github.com/manesh-vm/open-note';

  /// Host shown in the UI: the current authority on http(s), otherwise [publicHost].
  static String get displayHost {
    final base = Uri.base;
    final isWeb = base.scheme == 'http' || base.scheme == 'https';
    return isWeb ? base.authority : publicHost;
  }

  /// Shareable URL of a note, using the current origin when running on http(s).
  static String noteUrl(String noteName) {
    final base = Uri.base;
    final isWeb = base.scheme == 'http' || base.scheme == 'https';
    final origin = isWeb ? base.origin : 'https://$publicHost';
    return '$origin/$noteName';
  }
}
