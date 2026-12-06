import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:open_note/firebase_options.dart';

/// Local testing only: `--dart-define=USE_EMULATOR=true` uses the Firebase emulators.
const bool _useEmulator = bool.fromEnvironment('USE_EMULATOR');

const String _captchaKey = String.fromEnvironment('RECAPTCHA_SITE_KEY_OPEN_NOTE');

/// Initializes URL handling, Firebase, App Check and anonymous sign-in.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Clean URLs without the hash (#).
  usePathUrlStrategy();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (_useEmulator && !kReleaseMode) {
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
  } else {
    if (_captchaKey.isEmpty && kReleaseMode) {
      throw StateError('RECAPTCHA_SITE_KEY_OPEN_NOTE was not provided at build time.');
    }
    await FirebaseAppCheck.instance.activate(
      providerWeb: ReCaptchaV3Provider(_captchaKey),
      providerAndroid: kReleaseMode ? AndroidPlayIntegrityProvider() : AndroidDebugProvider(),
      providerApple: kReleaseMode ? AppleDeviceCheckProvider() : AppleDebugProvider(),
    );
  }

  // Silent sign-in so the security rules can require an authenticated client.
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }
}
