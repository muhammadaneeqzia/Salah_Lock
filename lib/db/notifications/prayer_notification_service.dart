import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nimazapp/db/adhan/adhan_tone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Local notifications for adhan and pre-prayer reminders.
class PrayerNotificationService {
  PrayerNotificationService._();
  static final PrayerNotificationService instance = PrayerNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const adhanChannelId = 'salahlock_adhan';
  static const reminderChannelId = 'salahlock_reminder';

  Future<void> initialize() async {
    if (kIsWeb || _initialized) return;

    tz_data.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.local);
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    const reminderChannel = AndroidNotificationChannel(
      reminderChannelId,
      'Prayer reminders',
      description: 'Alerts before each prayer',
      importance: Importance.high,
      playSound: true,
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    for (final tone in AdhanTone.values) {
      final raw = tone.androidRawName;
      await androidPlugin?.createNotificationChannel(
        AndroidNotificationChannel(
          '${adhanChannelId}_${tone.id}',
          'Adhan (${tone.label})',
          description: 'Prayer time alerts',
          importance: Importance.max,
          playSound: tone != AdhanTone.silent,
          sound: raw != null
              ? RawResourceAndroidNotificationSound(raw)
              : null,
          enableVibration: true,
        ),
      );
    }
    await androidPlugin?.createNotificationChannel(reminderChannel);

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }

  Future<void> scheduleAdhan({
    required int id,
    required String prayerName,
    required DateTime at,
    required String locationLabel,
    required bool playAdhanSound,
    AdhanTone tone = AdhanTone.system,
  }) async {
    if (kIsWeb || !_initialized) return;
    if (at.isBefore(DateTime.now())) return;

    final details = _adhanDetails(playSound: playAdhanSound, tone: tone);
    await _plugin.zonedSchedule(
      id,
      '🕌 Adhan — $prayerName',
      'It is $prayerName time${locationLabel.isNotEmpty ? ' · $locationLabel' : ''}. Open SalahLock.',
      tz.TZDateTime.from(at, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> scheduleReminder({
    required int id,
    required String prayerName,
    required DateTime at,
    required int minutesBefore,
    required String locationLabel,
  }) async {
    if (kIsWeb || !_initialized) return;
    if (at.isBefore(DateTime.now())) return;

    await _plugin.zonedSchedule(
      id,
      'Prayer in $minutesBefore min',
      '$prayerName starts soon${locationLabel.isNotEmpty ? ' · $locationLabel' : ''}. Prepare for salah.',
      tz.TZDateTime.from(at, tz.local),
      _reminderDetails(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  NotificationDetails _adhanDetails({
    required bool playSound,
    AdhanTone tone = AdhanTone.system,
  }) {
    final raw = tone.androidRawName;
    final androidSound = playSound && raw != null
        ? RawResourceAndroidNotificationSound(raw)
        : null;

    return NotificationDetails(
      android: AndroidNotificationDetails(
        '${adhanChannelId}_${tone.id}',
        'Adhan — prayer time',
        channelDescription: 'Prayer time at your GPS location',
        importance: Importance.max,
        priority: Priority.high,
        playSound: playSound && tone != AdhanTone.silent,
        sound: androidSound,
        enableVibration: true,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
      ),
      iOS: DarwinNotificationDetails(
        presentSound: playSound,
        presentAlert: true,
        presentBadge: true,
      ),
    );
  }

  NotificationDetails _reminderDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        reminderChannelId,
        'Prayer reminders',
        channelDescription: 'Before prayer alerts',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
      ),
      iOS: DarwinNotificationDetails(
        presentSound: true,
        presentAlert: true,
      ),
    );
  }
}
