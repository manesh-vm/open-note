import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'firebase_options.dart';
import 'src/theme.dart';
import 'src/utils/note_name.dart';
import 'src/pages/welcome_page.dart';
import 'src/pages/note_page.dart';

/// Local testing only: `--dart-define=USE_EMULATOR=true` uses the Firebase emulators.
const bool _useEmulator = bool.fromEnvironment('USE_EMULATOR');

const String _captchaKey = String.fromEnvironment('RECAPTCHA_SITE_KEY_OPEN_NOTE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Remove the hash (#) from the URL.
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

  // Silent sign-in so security rules can require an authenticated client.
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }

  runApp(const MyApp());
}

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const WelcomePage()),
    GoRoute(
      path: '/:noteId',
      redirect: (context, state) {
        final id = state.pathParameters['noteId']!;
        final normalized = NoteName.normalize(id);
        if (!NoteName.isValid(normalized)) return '/';
        // Canonicalize so the same note always has one URL.
        return normalized == id ? null : '/$normalized';
      },
      builder: (context, state) => NotePage(noteName: state.pathParameters['noteId']!),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Open Note',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
