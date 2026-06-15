import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fynger/app/app.dart';
import 'package:fynger/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = true;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    if (kDebugMode) {
      debugPrint('Firebase initialized successfully');
    }
  } catch (e) {
    firebaseReady = false;
    if (kDebugMode) {
      debugPrint('Error initializing Firebase: $e');
    }
  }

  runApp(MyApp(firebaseReady: firebaseReady));
}
