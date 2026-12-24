import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// One phone alert to schedule.
@immutable
class PlannedAlert {
  const PlannedAlert({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    this.payload = 'reminders',
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;
  final String payload;

  @override
  String toString() => 'PlannedAlert($id, $at, $title, $body)';
}

/// Local notifications (brief §11): no server, inexact alarms (no
/// exact-alarm permission), permission asked at the first reminder.
/// Never throws: without the plugin (tests) or with a refusal, it just
/// does nothing.
class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    this.channelName = 'Reminders',
    this.channelDescription = '',
  }) : _given = plugin;

  final FlutterLocalNotificationsPlugin? _given;
  late final FlutterLocalNotificationsPlugin _plugin =
      _given ?? FlutterLocalNotificationsPlugin();
  String channelName;
  String channelDescription;

  bool _ready = false;

  /// Taps, buffered until the app listens (a tap can launch the app).
  final _taps = StreamController<String?>();
  Stream<String?> get taps => _taps.stream;

  List<PlannedAlert>? _pending;
  Future<void>? _running;

  Future<bool> _init() async {
    if (_ready) return true;
    try {
      tzdata.initializeTimeZones();
      try {
        final local = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(local.identifier));
      } on Object {
        // Unknown zone name: UTC offsets still give the right instant.
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          // One colour: a full-colour icon shows as a blank disc.
          android: AndroidInitializationSettings('@drawable/ic_notification'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (r) => _taps.add(r.payload),
      );
      _ready = true;
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        _taps.add(launch!.notificationResponse?.payload);
      }
    } on MissingPluginException {
      return false;
    } on PlatformException catch (e) {
      debugPrint('Galla: notifications: ${e.code}');
      return false;
    }
    return _ready;
  }

  /// Android 13+ / iOS permission dialog. False when refused.
  Future<bool> requestPermission() async {
    if (!await _init()) return false;
    try {
      if (Platform.isAndroid) {
        return await _plugin
                .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin
                >()
                ?.requestNotificationsPermission() ??
            false;
      }
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, sound: true) ??
          false;
    } on PlatformException {
      return false;
    }
  }

  /// Replaces every scheduled alert with [alerts]. Calls made while one
  /// is running collapse into the latest.
  Future<void> replaceAll(List<PlannedAlert> alerts) {
    _pending = alerts;
    return _running ??= _drain().whenComplete(() => _running = null);
  }

  Future<void> _drain() async {
    while (_pending != null) {
      final next = _pending!;
      _pending = null;
      await _apply(next);
    }
  }

  Future<void> _apply(List<PlannedAlert> alerts) async {
    if (!await _init()) return;
    try {
      await _plugin.cancelAll();
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          'reminders',
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      );
      for (final a in alerts) {
        await _plugin.zonedSchedule(
          id: a.id,
          scheduledDate: tz.TZDateTime.from(a.at, tz.local),
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: a.title,
          body: a.body,
          payload: a.payload,
        );
      }
    } on PlatformException catch (e) {
      debugPrint('Galla: scheduling alerts: ${e.code}');
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);
