// notification_service.dart
import 'dart:async';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class InAppNotification {
  final String title;
  final String body;
  final DateTime time;
  final String type; // 'reminder', 'scan', 'tip' etc.

  InAppNotification({
    required this.title,
    required this.body,
    required this.type,
  }) : time = DateTime.now();
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  // In-app stream for live updates
  final _inAppController = StreamController<InAppNotification>.broadcast();
  Stream<InAppNotification> get inAppStream => _inAppController.stream;

  // Enabled flag (system popups)
  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    if (!value) cancelAll();
  }

  // ---------- Notification History ----------
  final List<InAppNotification> _history = [];
  List<InAppNotification> get notificationHistory =>
      List.unmodifiable(_history);

  void clearAllNotifications() {
    _history.clear();
  }

  void removeNotificationAt(int index) {
    if (index >= 0 && index < _history.length) {
      _history.removeAt(index);
    }
  }

  // Internal method – adds to history AND stream
  void _addInApp(InAppNotification notif) {
    _history.insert(0, notif); // newest first
    if (_history.length > 50) _history.removeLast(); // keep history size in check
    _inAppController.add(notif);
  }

  // ---------- Disease Tips (English) ----------
  static const Map<String, List<String>> _diseaseTips = {
    'acne': [
      'Today, wash your face twice with a gentle cleanser.',
      'Today, avoid oily and spicy food — it can worsen acne.',
      'Today, change your pillowcase — bacteria can cause acne.',
      'Today, use a non-comedogenic moisturizer.',
      'Today, clean your phone screen — bacteria transfer.',
      'Today, drink more water — keep skin hydrated.',
      'Today, clean your makeup brushes.',
    ],
    'psoriasis': [
      'Today, apply fragrance-free moisturizer.',
      'Today, manage stress — stress triggers psoriasis.',
      'Today, avoid synthetic clothes — cotton is better.',
      'Today, sit in the sun for a while.',
      'Today, avoid scratching.',
      'Today, use lukewarm water while bathing.',
      "Today, don't forget to apply your doctor's prescribed cream.",
    ],
    'eczema': [
      "Today, don't forget to moisturize your skin.",
      'Today, avoid products with fragrance.',
      'Today, wear loose cotton clothes.',
      'Today, trim your nails — scratching can cause infection.',
      'Today, try a cold compress for itching.',
      'Today, use fragrance-free detergent.',
      'Today, drink 8 glasses of water.',
    ],
    'rosacea': [
      'Today, apply sunscreen SPF 30+.',
      'Today, avoid spicy food and alcohol.',
      'Today, use a gentle cleanser.',
      'Today, use cool water to wash your face.',
      'Today, reduce stress — try yoga.',
      'Today, avoid heavy exercise.',
      'Today, only use fragrance-free products.',
    ],
    'dry': [
      'Today, apply moisturizer immediately after bathing.',
      'Today, use lukewarm water instead of hot showers.',
      'Today, drink 8 glasses of water.',
      'Today, use a humidifier at home.',
      'Today, try coconut oil or shea butter.',
      'Today, use a gentle soap.',
      'Today, eat omega-3 rich foods.',
    ],
    'fungal': [
      'Today, keep clothes and towels clean.',
      'Today, keep skin dry.',
      'Today, use antifungal powder.',
      "Today, don't share towels.",
      'Today, wear breathable cotton clothes.',
      "Today, don't walk barefoot in public areas.",
      'Today, change shoes and socks regularly.',
    ],
    'melasma': [
      'Today, apply sunscreen SPF 50.',
      'Today, apply vitamin C serum.',
      'Today, wear a cap or hat when going out in the sun.',
      'Today, try a niacinamide moisturizer.',
      'Today, consult your doctor.',
      'Today, do gentle exfoliation.',
      'Today, follow a healthy diet.',
    ],
    'general': [
      'Today, apply sunscreen SPF 30+.',
      'Today, drink 8 glasses of water.',
      'Today, avoid touching your face.',
      'Today, eat fruits and vegetables.',
      'Today, get 7-8 hours of sleep.',
      'Today, reduce stress — do yoga or take a walk.',
      'Today, follow your skincare routine.',
    ],
  };

  static List<String> getTipsForLabel(String label) {
    final lower = label.toLowerCase();
    if (lower.contains('acne')) return _diseaseTips['acne']!;
    if (lower.contains('psoriasis') || lower.contains('lichen'))
      return _diseaseTips['psoriasis']!;
    if (lower.contains('eczema')) return _diseaseTips['eczema']!;
    if (lower.contains('rosacea')) return _diseaseTips['rosacea']!;
    if (lower.contains('dry') || lower.contains('xerosis'))
      return _diseaseTips['dry']!;
    if (lower.contains('fungal') || lower.contains('ringworm'))
      return _diseaseTips['fungal']!;
    if (lower.contains('melasma') ||
        lower.contains('pigment') ||
        lower.contains('dark')) return _diseaseTips['melasma']!;
    return _diseaseTips['general']!;
  }

  static String getTodayTip(String label) {
    final tips = getTipsForLabel(label);
    final dayIndex = DateTime.now().day % tips.length;
    return tips[dayIndex];
  }

  // ---------- Initialization ----------
  Future<void> initialize() async {
    tz.initializeTimeZones();
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  }

  // ---------- Show instant notification (popup + in‑app) ----------
  Future<void> showInstant({
    required String title,
    required String body,
  }) async {
    _addInApp(InAppNotification(title: title, body: body, type: 'reminder'));
    if (!_notificationsEnabled) return;

    await _plugin.show(
      1002,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'fcm_foreground',
          'Foreground Messages',
          channelDescription: 'Shows messages received while app is open',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  // ---------- Show tip after scan ----------
  Future<void> showScanResultTip({required String diseaseLabel}) async {
    final tip = getTodayTip(diseaseLabel);
    _addInApp(InAppNotification(
      title: 'Tip for Your Skin',
      body: tip,
      type: 'scan',
    ));
    if (!_notificationsEnabled) return;

    await _plugin.show(
      1003,
      'Tip for Your Skin',
      tip,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'scan_result_tip',
          'Scan Result Tips',
          channelDescription: 'Skin care tip after scan',
          importance: Importance.max,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(''),
        ),
      ),
    );
  }

  // ---------- Schedule daily tip (repeats every day) ----------
  Future<void> scheduleDailyTip({
    required String diseaseLabel,
    int hour = 9,
    int minute = 0,
  }) async {
    if (!_notificationsEnabled) return;

    final tip = getTodayTip(diseaseLabel);
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      1001,
      "Today's Skincare Tip",
      tip,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_skin_care',
          'Daily Skin Care Tips',
          channelDescription: 'Daily tips based on your skin condition',
          importance: Importance.max,
          priority: Priority.high,
          styleInformation: BigTextStyleInformation(''),
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ---------- Schedule a custom daily reminder ----------
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    String title = 'Skincare Reminder',
    String body = 'Time for your skincare routine.',
  }) async {
    if (!_notificationsEnabled) return;

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      1001,  // Same ID as daily tip – they will overwrite each other.
      // Use different IDs if you need both simultaneously.
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_skin_care',
          'Daily Skin Care',
          channelDescription: 'Daily reminders for skin care routine',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Cancel only the daily reminder/tip (ID 1001)
  Future<void> cancelDailyReminder() async => await _plugin.cancel(1001);

  // Cancel all scheduled and pending notifications
  Future<void> cancelAll() async => await _plugin.cancelAll();

  // Clean up stream controller
  void dispose() => _inAppController.close();
}