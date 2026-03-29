import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import '../database/database_helper.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification click if needed
      },
    );
  }

  Future<void> scheduleOrderNotifications() async {
    // Cancel all existing notifications to avoid duplicates and outdated schedules
    await _notificationsPlugin.cancelAll();

    final prefs = await SharedPreferences.getInstance();
    final int offsetMinutes = prefs.getInt('notification_offset_minutes') ?? 60;

    if (offsetMinutes == -1) return; // Notifications disabled

    final dbHelper = DatabaseHelper();
    final now = DateTime.now();

    // For simplicity, we'll schedule for orders in the next 7 days
    for (int i = 0; i < 7; i++) {
      final date = now.add(Duration(days: i));
      final dateStr =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

      final orders = await dbHelper.getOrdersForDate(dateStr);

      for (var order in orders) {
        if (order['day_time'] == null) continue;

        final timeParts = order['day_time'].split(':');
        final hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);

        final orderDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          hour,
          minute,
        );
        final notificationTime = orderDateTime.subtract(
          Duration(minutes: offsetMinutes),
        );

        if (notificationTime.isAfter(now)) {
          await _scheduleNotification(
            order['id'] + i * 10000, // Unique ID per day per order
            'Sargyt ýatlatmasy',
            '${order['customer_name']} - ${order['day_address']} sargydyňyz başlamaly.',
            notificationTime,
          );
        }
      }
    }
  }

  Future<void> _scheduleNotification(
    int id,
    String title,
    String body,
    DateTime scheduledTime,
  ) async {
    final AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'order_reminders',
          'Sargyt Ýatlatmalary',
          channelDescription: 'Sargytlar başlamazdan öň bildirişler',
          importance: Importance.max,
          priority: Priority.high,
          sound: const RawResourceAndroidNotificationSound('notification'),
          playSound: true,
          additionalFlags: Int32List.fromList([4]), // FLAG_INSISTENT
        );

    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    // Note: The 'insistent' flag makes the sound loop until the user dismisses the notification.
  }

  Future<void> playNotificationSound() async {
    await _audioPlayer.play(AssetSource('audio/notification.mp3'));
  }
}
