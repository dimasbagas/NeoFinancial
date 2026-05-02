import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(initSettings);

    // Request permission for Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  static Future<void> showBudgetWarning({
    required int id,
    required String categoryName,
    required double percentage,
    required String usedAmount,
    required String totalAmount,
  }) async {
    await initialize();

    final bool isExceeded = percentage >= 100;
    final String title = isExceeded
        ? '🚨 Budget $categoryName Habis!'
        : '⚠️ Budget $categoryName Hampir Habis!';
    final String body = isExceeded
        ? 'Pengeluaran ($usedAmount) sudah melebihi batas budget ($totalAmount).'
        : 'Sudah terpakai ${percentage.toStringAsFixed(0)}% dari $totalAmount. Sisa sedikit!';

    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'budget_alert_channel',
      'Budget Alert',
      channelDescription: 'Notifikasi peringatan budget keuangan',
      importance: Importance.high,
      priority: Priority.high,
      ticker: 'budget_alert',
    );

    const NotificationDetails notifDetails = NotificationDetails(
      android: androidDetails,
    );

    await _plugin.show(id, title, body, notifDetails);
  }
}
