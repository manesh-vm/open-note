import 'dart:math';

/// Rules for note names. Must match the regex in `firestore.rules`.
class NoteName {
  const NoteName._();

  static const int minLength = 3;
  static const int maxLength = 64;
  static const int generatedLength = 12;
  static final RegExp _valid = RegExp(r'^[a-z0-9_-]{3,64}$');
  static const String _chars = 'abcdefghijklmnopqrstuvwxyz0123456789';

  /// Lowercases and trims user input.
  static String normalize(String input) => input.trim().toLowerCase();

  static bool isValid(String name) => _valid.hasMatch(name);

  /// Cryptographically secure random name.
  static String generate([Random? random]) {
    final rnd = random ?? Random.secure();
    return String.fromCharCodes(
      Iterable.generate(generatedLength, (_) => _chars.codeUnitAt(rnd.nextInt(_chars.length))),
    );
  }
}
