import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/database_models.dart';

// import 'package:flutter_timezone/flutter_timezone.dart'; // Removed due to build errors

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    } catch (e) {
      print('Timezone error: $e');
    }

    // Android initialization
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS/macOS initialization
    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const LinuxInitializationSettings initializationSettingsLinux =
        LinuxInitializationSettings(defaultActionName: 'Open notification');

    final InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsDarwin,
          macOS: initializationSettingsDarwin,
          linux: initializationSettingsLinux,
          windows: const WindowsInitializationSettings(
            appName: 'HealthApp',
            appUserModelId: 'com.example.healtapp',
            guid: '81a95e26-2678-4384-9333-294b067f9754',
          ),
        );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    // Android 13+ requires explicit permission
    final androidImplementation = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  Future<void> scheduleAppointmentNotification(
    int id,
    String title,
    DateTime date,
  ) async {
    // 1 day before
    final oneDayBefore = date.subtract(const Duration(days: 1));
    if (oneDayBefore.isAfter(DateTime.now())) {
      await _scheduleNotification(
        id: id * 10 + 1, // Unique ID generation strategy
        title: 'Randevu Hatırlatıcı',
        body: 'Yarın $title için randevunuz var.',
        scheduledDate: oneDayBefore,
      );
    }

    // 6 hours before
    final sixHoursBefore = date.subtract(const Duration(hours: 6));
    if (sixHoursBefore.isAfter(DateTime.now())) {
      await _scheduleNotification(
        id: id * 10 + 2,
        title: 'Randevu Hatırlatıcı',
        body: '6 saat sonra $title için randevunuz var.',
        scheduledDate: sixHoursBefore,
      );
    }
  }

  Future<void> scheduleMedicineNotification(Medicine medicine) async {
    // Determine times based on hungry/full status
    // Morning: 09:00 (Hungry) / 11:00 (Full)
    // Noon: 13:00 (Hungry) / 15:00 (Full)
    // Evening: 17:00 (Hungry) / 19:00 (Full)

    // Morning
    if (medicine.morning) {
      await _scheduleDailyMedicine(medicine, medicine.hungry ? 9 : 11, 1);
    }

    // Noon
    if (medicine.noon) {
      await _scheduleDailyMedicine(medicine, medicine.hungry ? 13 : 15, 2);
    }

    // Evening
    if (medicine.evening) {
      await _scheduleDailyMedicine(medicine, medicine.hungry ? 17 : 19, 3);
    }
  }

  Future<void> _scheduleDailyMedicine(
    Medicine medicine,
    int hour,
    int idSuffix,
  ) async {
    // Create base ID from medId * 100 + suffix
    final notificationId = medicine.medId * 100 + idSuffix;

    // Check end date
    if (medicine.endDate != null) {
      final end = DateTime.parse(medicine.endDate!);
      if (end.isBefore(DateTime.now())) return; // Expired
    }

    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, 0);

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await flutterLocalNotificationsPlugin.zonedSchedule(
      notificationId,
      'İlaç Hatırlatıcı',
      '${medicine.name} ilacınızı alma zamanı.',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'medicine_channel',
          'İlaç Hatırlatmaları',
          channelDescription: 'İlaç alma zamanı için bildirimler',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,

      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> testNotification() async {
    await _requestPermissions();

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'test_channel',
          'Test Bildirimleri',
          channelDescription: 'Test amaçlı anlık bildirimler',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'ticker',
        );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await flutterLocalNotificationsPlugin.show(
      8888,
      'Test Bildirimi',
      'Bildirim sistemi çalışıyor! (Anlık)',
      platformChannelSpecifics,
    );
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'appointment_channel',
          'Randevu Hatırlatmaları',
          channelDescription: 'Hastane ve tahlil randevuları için bildirimler',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}
