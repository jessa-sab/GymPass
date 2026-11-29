import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'ui/pages/setup_required_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final error = await _startFirebase();
  if (error != null) {
    // Firebase is not set up: show a clear setup screen instead of crashing.
    runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: SetupRequiredPage(details: error),
    ));
    return;
  }
  runApp(const GymPassApp());
}

/// Starts Firebase. Returns null on success, or the error text.
///
/// Works with either setup:
///  1. lib/firebase_options.dart made by `flutterfire configure`, or
///  2. android/app/google-services.json downloaded from the Firebase console.
Future<String?> _startFirebase() async {
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    return null;
  } on UnsupportedError {
    // firebase_options.dart is still the placeholder: try google-services.json.
  } catch (e) {
    debugPrint('Firebase init failed: $e');
    return e.toString();
  }
  try {
    await Firebase.initializeApp();
    return null;
  } catch (e) {
    debugPrint('Firebase init failed: $e');
    return 'Add android/app/google-services.json from the Firebase console '
        '(see SETUP.md), then rebuild the app.';
  }
}
