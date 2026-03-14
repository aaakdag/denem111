import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:adhan/adhan.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _androidDetails = AndroidNotificationDetails(
    'ezan_channel',
    'Ezan Bildirimleri',
    channelDescription: 'Namaz vakti bildirimleri',
    importance: Importance.high,
    priority: Priority.high,
    icon: '@mipmap/ic_launcher',
    playSound: true,
  );
  static const _details = NotificationDetails(android: _androidDetails);

  Future<void> initialize() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<void> izinIste() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
  }

  tz.TZDateTime _toTZ(DateTime dt) {
    final utc = dt.toUtc();
    return tz.TZDateTime.utc(
        utc.year, utc.month, utc.day, utc.hour, utc.minute);
  }

  Future<void> ezanBildirimleriniKur(
      PrayerTimes vakitler, Map<String, bool> enabled) async {
    await _plugin.cancelAll();

    final prayers = <String, Map<String, dynamic>>{
      'fajr': {'time': vakitler.fajr, 'isim': 'İmsak (Fecr)', 'id': 1},
      'dhuhr': {'time': vakitler.dhuhr, 'isim': 'Öğle', 'id': 2},
      'asr': {'time': vakitler.asr, 'isim': 'İkindi', 'id': 3},
      'maghrib': {'time': vakitler.maghrib, 'isim': 'Akşam', 'id': 4},
      'isha': {'time': vakitler.isha, 'isim': 'Yatsı', 'id': 5},
    };

    final now = DateTime.now();
    for (final entry in prayers.entries) {
      if (enabled[entry.key] != true) continue;
      final time = entry.value['time'] as DateTime?;
      if (time == null || time.isBefore(now)) continue;

      try {
        await _plugin.zonedSchedule(
          entry.value['id'] as int,
          '🕌 ${entry.value['isim']} Vakti',
          'Namaz vakti girdi. Allah kabul etsin.',
          _toTZ(time),
          _details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (_) {}
    }
  }

  Future<void> hepsiniIptalEt() async {
    await _plugin.cancelAll();
  }
}
