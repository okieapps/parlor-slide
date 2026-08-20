import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'services/push_service.dart';
import 'screens/auth/auth_gate.dart';
import 'theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  
  FirebaseMessaging.onBackgroundMessage(psFirebaseBackgroundHandler);

  runApp(const ParlorSlideApp());
}

class ParlorSlideApp extends StatelessWidget {
  const ParlorSlideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parlor Slide',
      navigatorKey: PSPushService.navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: psTheme,
      home: const AuthGate(),
    );
  }
}
