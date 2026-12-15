import 'dart:async';

import 'package:barber_flow/core/constants/app_constants.dart';
import 'package:barber_flow/features/barber/domain/entities/appointment_entity.dart';
import 'package:barber_flow/features/booking/domain/entities/booking_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handled by system notification tray when notification payload is present.
}

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const String _channelId = 'barber_flow_appointments';
  static const String _channelName = 'Agendamentos e Lembretes';
  static const String _channelDescription =
      'Avisos de confirmação, alterações e lembretes de agendamentos.';

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final ValueNotifier<bool> notificationsEnabled = ValueNotifier<bool>(true);

  bool _initialized = false;
  String? _activeUid;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<String>? _tokenRefreshSub;
  final Set<String> _notifiedOverdueIds = <String>{};

  static int notificationIdForAppointment(String appointmentId) =>
      appointmentId.hashCode & 0x7FFFFFFF;

  static int barberPendingReminderId(String appointmentId) =>
      ('barber_pending_pre_$appointmentId').hashCode & 0x7FFFFFFF;

  static int barberPendingOverdueId(String appointmentId) =>
      ('barber_pending_due_$appointmentId').hashCode & 0x7FFFFFFF;

  static DateTime? computeReminderTime({
    required DateTime scheduledDate,
    required String scheduledTime,
    Duration leadTime = const Duration(hours: 1),
    DateTime? now,
  }) {
    final parts = scheduledTime.trim().split(':');
    if (parts.length != 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;

    final appointmentDateTime = DateTime(
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      hour,
      minute,
    );
    final reminderTime = appointmentDateTime.subtract(leadTime);
    final currentNow = now ?? DateTime.now();
    if (!reminderTime.isAfter(currentNow)) return null;
    return reminderTime;
  }

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

    try {
      tz.initializeTimeZones();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );

      await _localNotifications.initialize(settings: initSettings);

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      _foregroundSub?.cancel();
      _foregroundSub = FirebaseMessaging.onMessage.listen(_onForegroundMessage);

      _tokenRefreshSub?.cancel();
      _tokenRefreshSub = messaging.onTokenRefresh.listen((token) {
        final uid = _activeUid;
        if (uid != null && notificationsEnabled.value) {
          _saveTokenToFirestore(uid, token);
        }
      });

      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService.initialize skipped: $e');
    }
  }

  Future<void> syncUserSession(String uid) async {
    _activeUid = uid;
    if (kIsWeb) return;

    try {
      final doc = await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .get();
      final savedPref = doc.data()?['notificationsEnabled'] as bool?;
      if (savedPref != null) {
        notificationsEnabled.value = savedPref;
      }

      if (notificationsEnabled.value) {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null && token.isNotEmpty) {
          await _saveTokenToFirestore(uid, token);
        }
      }
    } catch (e) {
      debugPrint('NotificationService.syncUserSession error: $e');
    }
  }

  Future<void> setNotificationsEnabled({
    required String uid,
    required bool enabled,
  }) async {
    notificationsEnabled.value = enabled;
    if (kIsWeb) return;

    try {
      String? token;
      if (enabled) {
        await FirebaseMessaging.instance.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        token = await FirebaseMessaging.instance.getToken();
      } else {
        await cancelAllReminders();
      }

      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .set({
            'notificationsEnabled': enabled,
            'fcmToken': enabled ? token : FieldValue.delete(),
            'fcmUpdatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('NotificationService.setNotificationsEnabled error: $e');
    }
  }

  Future<void> clearUserSession() async {
    final uid = _activeUid;
    _activeUid = null;
    await cancelAllReminders();
    if (uid == null || kIsWeb) return;

    try {
      await FirebaseFirestore.instance
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .set({
            'fcmToken': FieldValue.delete(),
          }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> scheduleAppointmentReminder({
    required String appointmentId,
    required String barberShopName,
    required DateTime scheduledDate,
    required String scheduledTime,
  }) async {
    if (!_initialized || !notificationsEnabled.value || kIsWeb) return;

    final reminderTime = computeReminderTime(
      scheduledDate: scheduledDate,
      scheduledTime: scheduledTime,
    );
    if (reminderTime == null) return;

    try {
      final tzDateTime = tz.TZDateTime.from(reminderTime, tz.local);
      await _localNotifications.zonedSchedule(
        id: notificationIdForAppointment(appointmentId),
        title: 'Lembrete de agendamento',
        body: 'Seu horário na $barberShopName é em 1 hora ($scheduledTime).',
        scheduledDate: tzDateTime,
        notificationDetails: _defaultNotificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('NotificationService.scheduleAppointmentReminder error: $e');
    }
  }

  Future<void> cancelAppointmentReminder(String appointmentId) async {
    if (!_initialized || kIsWeb) return;
    try {
      await _localNotifications.cancel(
        id: notificationIdForAppointment(appointmentId),
      );
    } catch (_) {}
  }

  /// Schedules/cancels barber-side local notifications for unconfirmed
  /// (pending) appointments: a 30-min pre-reminder, an on-time alert if still
  /// unconfirmed, and a one-time immediate notice for already-overdue items.
  Future<void> syncBarberPendingNotifications(
    List<AppointmentEntity> appointments, {
    DateTime? now,
  }) async {
    if (!_initialized || !notificationsEnabled.value || kIsWeb) return;

    final currentNow = now ?? DateTime.now();

    for (final apt in appointments) {
      final preId = barberPendingReminderId(apt.id);
      final dueId = barberPendingOverdueId(apt.id);

      if (apt.status != BookingStatus.pending) {
        try {
          await _localNotifications.cancel(id: preId);
          await _localNotifications.cancel(id: dueId);
        } catch (_) {}
        continue;
      }

      if (apt.isOverduePending(currentNow)) {
        try {
          await _localNotifications.cancel(id: preId);
        } catch (_) {}
        if (_notifiedOverdueIds.add(apt.id)) {
          try {
            await _localNotifications.show(
              id: dueId,
              title: 'Agendamento passou sem confirmação',
              body:
                  '${apt.clientName} (${apt.formattedDate} às ${apt.scheduledTime}) ainda não foi confirmado.',
              notificationDetails: _defaultNotificationDetails,
            );
          } catch (e) {
            debugPrint('NotificationService overdue show error: $e');
          }
        }
        continue;
      }

      final preTime = computeReminderTime(
        scheduledDate: apt.scheduledDate,
        scheduledTime: apt.scheduledTime,
        leadTime: const Duration(minutes: 30),
        now: currentNow,
      );
      if (preTime != null) {
        try {
          await _localNotifications.zonedSchedule(
            id: preId,
            title: 'Confirmação pendente',
            body:
                '${apt.clientName} agendou para ${apt.scheduledTime}. Confirme antes do horário!',
            scheduledDate: tz.TZDateTime.from(preTime, tz.local),
            notificationDetails: _defaultNotificationDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        } catch (e) {
          debugPrint('NotificationService barber pre-reminder error: $e');
        }
      }

      final dueTime = computeReminderTime(
        scheduledDate: apt.scheduledDate,
        scheduledTime: apt.scheduledTime,
        leadTime: Duration.zero,
        now: currentNow,
      );
      if (dueTime != null) {
        try {
          await _localNotifications.zonedSchedule(
            id: dueId,
            title: 'Horário chegou sem confirmação',
            body:
                'O agendamento de ${apt.clientName} (${apt.scheduledTime}) não foi confirmado.',
            scheduledDate: tz.TZDateTime.from(dueTime, tz.local),
            notificationDetails: _defaultNotificationDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        } catch (e) {
          debugPrint('NotificationService barber due-alert error: $e');
        }
      }
    }
  }

  Future<void> cancelAllReminders() async {
    if (!_initialized || kIsWeb) return;
    try {
      await _localNotifications.cancelAll();
    } catch (_) {}
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    if (!notificationsEnabled.value) return;
    final notification = message.notification;
    if (notification == null) return;

    try {
      await _localNotifications.show(
        id: message.hashCode & 0x7FFFFFFF,
        title: notification.title ?? AppConstants.appName,
        body: notification.body ?? '',
        notificationDetails: _defaultNotificationDetails,
      );
    } catch (_) {}
  }

  Future<void> _saveTokenToFirestore(String uid, String token) async {
    await FirebaseFirestore.instance
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .set({
          'fcmToken': token,
          'notificationsEnabled': notificationsEnabled.value,
          'fcmUpdatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
  }

  NotificationDetails get _defaultNotificationDetails =>
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );
}
