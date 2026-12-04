import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'auth.dart';
import 'firebase_options.dart';
import 'onboarding.dart';
import 'shell.dart';
import 'state.dart';
import 'ui.dart';

final app = AppState();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (DefaultFirebaseOptions.isConfigured) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    }
  } catch (e) {
    debugPrint('Firebase init skipped/failed: $e');
  }
  await app.load();
  runApp(const DanApp());
}

class DanApp extends StatelessWidget {
  const DanApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Delhi Angel Network',
        debugShowCheckedModeBanner: false,
        theme: danTheme(),
        home: ListenableBuilder(
          listenable: app,
          builder: (_, __) => app.role == null ? const AuthScreen() : (!app.onboarded ? const Questionnaire() : const Shell()),
        ),
      );
}
