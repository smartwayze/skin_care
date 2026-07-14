import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skin_care/services/notification_service.dart';

class MessagingService {
  MessagingService._();
  static final MessagingService instance = MessagingService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  Future<void> initialize() async {
    // Permission maango
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // ✅ KEY FIX: Jab bhi user login/logout ho, token sync karo
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user != null) {
        // User logged in — ab token save karo
        await syncTokenToDatabase();
      }
    });

    // Jab token refresh ho toh dobara save karo
    _messaging.onTokenRefresh.listen((_) async {
      await syncTokenToDatabase();
    });

    // Foreground notification
    FirebaseMessaging.onMessage.listen((message) async {
      final title = message.notification?.title ?? 'Skin Care Alert';
      final body =
          message.notification?.body ?? 'You received a new notification';
      await NotificationService.instance.showInstant(title: title, body: body);
    });
  }

  // Token lao
  Future<String?> getToken() async {
    return _messaging.getToken();
  }

  // Device ID banao ya lo
  Future<String> _deviceId() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString('deviceId');
    if (existing != null && existing.isNotEmpty) return existing;
    final created = 'device_${DateTime.now().millisecondsSinceEpoch}';
    await prefs.setString('deviceId', created);
    return created;
  }

  // Token Realtime Database mein save karo
  Future<void> syncTokenToDatabase() async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        print('TOKEN: null — skip');
        return;
      }

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print('USER: null — skip');
        return;
      }

      final deviceId = await _deviceId();

      await _db.ref('device_tokens/$deviceId').set({
        'uid': user.uid,
        'token': token,
        'platform': 'android',
        'updatedAt': ServerValue.timestamp,
      });

      print('✅ Token saved to Realtime Database');
    } catch (e) {
      print('❌ syncTokenToDatabase error: $e');
    }
  }

  // Purana method — same kaam karta hai
  Future<void> syncTokenToFirestore() async {
    await syncTokenToDatabase();
  }

  // Test notification request Realtime Database mein save karo
  Future<void> createTestPushRequest() async {
    try {
      final token = await getToken();
      if (token == null || token.isEmpty) {
        throw Exception('Token unavailable');
      }

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('Login required for push queue');
      }

      final ref = _db.ref('notification_test_queue').push();
      await ref.set({
        'uid': user.uid,
        'targetToken': token,
        'title': 'Skin Care Test Notification',
        'body': 'This is a remote push test request.',
        'createdAt': ServerValue.timestamp,
        'status': 'pending',
      });

      print('✅ Test push request saved to Realtime Database');
    } catch (e) {
      print('❌ createTestPushRequest error: $e');
      rethrow;
    }
  }
}