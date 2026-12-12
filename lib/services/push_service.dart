import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/spectrum/weekly_questions_screen.dart';
import '../screens/chat/chat_screen.dart';

/// Background message handler — MUST be a top-level function annotated with
/// @pragma('vm:entry-point'). Notification messages are shown by the OS
/// automatically; this exists for any future data-message handling.
@pragma('vm:entry-point')
Future<void> psFirebaseBackgroundHandler(RemoteMessage message) async {
  // Keep this minimal — it runs in a separate isolate.
  debugPrint('PSPush background message: ${message.messageId}');
}

/// Client-side push notifications for Parlor Slide.
///
/// Handles the Flutter side: permission, FCM token storage, foreground display,
/// and routing a notification tap to the right screen. DELIVERY still needs
/// Apple/Firebase setup done outside this code:
///   1. APNs Auth Key uploaded in Firebase → Project Settings → Cloud Messaging.
///   2. "Push Notifications" capability on the Runner target in Xcode.
///   3. The sender (functions/index.js → sendWeeklyQuestionReminders) deployed.
class PSPushService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Global navigator key so a notification tap can navigate from outside the
  /// widget tree. Wired into MaterialApp(navigatorKey: PSPushService.navigatorKey).
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static Future<void> init() async {
    try {
      final settings = await _messaging.requestPermission(alert: true, badge: true, sound: true);
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;

      // Show banners even when the app is foregrounded (iOS default hides them).
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: true, badge: true, sound: true);

      // On iOS the APNs token must resolve before the FCM token. If push isn't
      // configured on the Apple side yet, skip token storage but still wire taps.
      final apnsToken = await _messaging.getAPNSToken();
      if (apnsToken == null && defaultTargetPlatform == TargetPlatform.iOS) {
        debugPrint('PSPushService: APNs token not available yet; skipping token save.');
      } else {
        final token = await _messaging.getToken();
        if (token != null) await _saveToken(token);
        _messaging.onTokenRefresh.listen(_saveToken);
      }

      // Tap while the app was backgrounded.
      FirebaseMessaging.onMessageOpenedApp.listen(_handleTap);

      // Tap that launched the app from a terminated state — defer until the
      // navigator exists.
      final initial = await _messaging.getInitialMessage();
      if (initial != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _handleTap(initial));
      }
    } catch (e) {
      debugPrint('PSPushService.init error: $e');
    }
  }

  static void _handleTap(RemoteMessage message) {
    final type = message.data['type'];
    if (type == 'chat') {
      final convId = message.data['convId'];
      final otherName = (message.data['otherName'] ?? '').toString();
      final nav = navigatorKey.currentState;
      if (nav != null && convId != null && FirebaseAuth.instance.currentUser != null) {
        nav.push(MaterialPageRoute(builder: (_) => ChatScreen(conversationId: convId, otherName: otherName)));
      }
      return;
    }
    if (type == 'weekly_questions') {
      final nav = navigatorKey.currentState;
      if (nav != null && FirebaseAuth.instance.currentUser != null) {
        nav.push(MaterialPageRoute(builder: (_) => const WeeklyQuestionsScreen()));
      }
    }
  }

  static Future<void> _saveToken(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('PSPushService._saveToken error: $e');
    }
  }
}
