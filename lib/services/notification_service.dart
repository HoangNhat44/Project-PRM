import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/subscription.dart';
import '../models/credit_card.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Chỉ thực hiện các bước khởi tạo thông báo nếu không phải là Web
    if (kIsWeb) return;

    try {
      tz_data.initializeTimeZones();
      
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
      );

      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          debugPrint("Notification clicked: ${details.payload}");
        },
      );

      // --- Xử lý Firebase Messaging (Chỉ dành cho Mobile) ---
      FirebaseMessaging messaging = FirebaseMessaging.instance;

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (message.notification != null) {
          _showImmediateNotification(
            message.notification!.title ?? '',
            message.notification!.body ?? '',
          );
        }
      });

      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        debugPrint('A new onMessageOpenedApp event was published!');
      });

      RemoteMessage? initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('App launched from terminated state via notification');
      }

      // Xin quyền thông báo cho Android 13+
      final androidImplementation = _notificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidImplementation != null) {
        androidImplementation.requestNotificationsPermission();
        androidImplementation.requestExactAlarmsPermission();
      }
    } catch (e) {
      debugPrint("Notification Init Error: $e");
    }
  }

  Future<void> scheduleSubscriptionReminder(Subscription sub, int daysBefore) async {
    if (kIsWeb) return;

    // DÀNH CHO TEST: Nhắc sau 10 giây kể từ lúc bấm lưu
    DateTime reminderDate = DateTime.now().add(const Duration(seconds: 10));
    
    // Code thực tế (Tạm thời comment lại để test):
    // DateTime reminderDate = sub.nextBillingDate.subtract(Duration(days: daysBefore));
    // reminderDate = DateTime(reminderDate.year, reminderDate.month, reminderDate.day, 9, 0);

    await _notificationsPlugin.zonedSchedule(
      sub.id.hashCode,
      'Sắp đến hạn thanh toán: ${sub.name}',
      'Ngày mai dịch vụ ${sub.name} sẽ trừ tiền (${sub.amount}đ). Hãy kiểm tra lại nhé!',
      tz.TZDateTime.from(reminderDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'sub_reminders',
          'Subscription Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> scheduleCardReminders(CreditCard card) async {
    if (kIsWeb) return;

    final now = DateTime.now();
    DateTime billingDate = DateTime(now.year, now.month, card.billingDay, 9, 0);
    if (billingDate.isBefore(now)) {
      billingDate = DateTime(now.year, now.month + 1, card.billingDay, 9, 0);
    }

    await _notificationsPlugin.zonedSchedule(
      card.id.hashCode + 1,
      'Ngày chốt sao kê: ${card.bankName}',
      'Hôm nay là ngày chốt sao kê thẻ ${card.bankName}. Hãy kiểm tra lại các giao dịch trong tháng nhé!',
      tz.TZDateTime.from(billingDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'card_billing',
          'Card Billing Reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
    );

    final dueDate = card.dueDate;
    final reminderDueDate = dueDate.subtract(const Duration(days: 3));
    final reminderDueDateFinal = DateTime(reminderDueDate.year, reminderDueDate.month, reminderDueDate.day, 9, 0);

    if (reminderDueDateFinal.isAfter(now)) {
      await _notificationsPlugin.zonedSchedule(
        card.id.hashCode + 2,
        'Sắp đến hạn thanh toán thẻ: ${card.bankName}',
        'Còn 3 ngày nữa là đến hạn thanh toán thẻ ${card.bankName}. Đừng quên nạp tiền để tránh bị phạt lãi nhé!',
        tz.TZDateTime.from(reminderDueDateFinal, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'card_due',
            'Card Due Reminders',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> cancelCardReminders(String cardId) async {
    if (kIsWeb) return;
    await _notificationsPlugin.cancel(cardId.hashCode + 1);
    await _notificationsPlugin.cancel(cardId.hashCode + 2);
  }

  Future<void> cancelReminder(String subId) async {
    if (kIsWeb) return;
    await _notificationsPlugin.cancel(subId.hashCode);
  }

  Future<void> _showImmediateNotification(String title, String body) async {
    if (kIsWeb) return;
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'instant_notif',
      'Instant Notifications',
      importance: Importance.max,
      priority: Priority.high,
    );
    const NotificationDetails details = NotificationDetails(android: androidDetails);
    await _notificationsPlugin.show(0, title, body, details);
  }
}
