import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/features/subscription/domain/weekly_subscription.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// `timezone` is already a transitive dependency of the
// approved flutter_local_notifications package; it is used
// only for its TZDateTime type, no new package is added.
// ignore: depend_on_referenced_packages
import 'package:timezone/timezone.dart' as tz;

/// Schedules the smart weekly-fruit reminder as a local
/// notification (flutter_local_notifications, already
/// approved/present). The reminder fires at 18:00 the day
/// before the subscription delivery — just before the
/// weekly fruit runs out — and repeats weekly. Without a
/// subscription it can be based on the last order date.
/// Every call is guarded: scheduling must never crash the
/// app, and the in-app toggle is the honest control.
class ReminderScheduler {
  ReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int reminderId = 7701;
  static const String channelId = 'fakahani_reminders';
  static const String channelName = 'Weekly fruit reminders';

  final FlutterLocalNotificationsPlugin _plugin;

  /// (Re)schedules from the subscription state. Paused,
  /// cancelled or reminder-off cancels any pending reminder.
  /// Returns the scheduled moment, or null when none.
  Future<DateTime?> scheduleForSubscription(
    WeeklySubscription? subscription, {
    required bool isArabic,
    DateTime? now,
  }) async {
    final moment = subscription?.nextReminderDate(now ?? DateTime.now());
    if (moment == null) {
      await cancel();
      return null;
    }
    final ok = await _schedule(
      moment,
      title: isArabic
          ? 'فاكهة الأسبوع قربت تخلص 🍓'
          : 'Weekly fruit running low',
      body: isArabic
          ? 'اشتراكك الأسبوعي هيوصل بكرة. عدّل سلتك لو محتاج.'
          : 'Your weekly subscription arrives tomorrow. '
                'Adjust your basket if needed.',
      weekly: true,
    );
    return ok ? moment : null;
  }

  /// One-off reminder six days after the last order, for
  /// shoppers without a subscription.
  Future<DateTime?> scheduleFromLastOrder({
    required DateTime? lastOrderAt,
    required bool isArabic,
    DateTime? now,
  }) async {
    final moment = reminderFromLastOrder(
      lastOrderAt: lastOrderAt,
      now: now ?? DateTime.now(),
    );
    if (moment == null) return null;
    final ok = await _schedule(
      moment,
      title: isArabic
          ? 'فاكهة الأسبوع قربت تخلص 🍓'
          : 'Weekly fruit running low',
      body: isArabic
          ? 'مر أسبوع تقريبًا على آخر طلب. اطلب فاكهة طازة لحد بابك.'
          : 'It has been almost a week since your last order. '
                'Fresh fruit, delivered to your door.',
      weekly: false,
    );
    return ok ? moment : null;
  }

  Future<void> cancel() async {
    if (kIsWeb) return;
    try {
      await _plugin.cancel(reminderId);
    } catch (error) {
      AppLogs.errorLog('Reminder cancel failed: $error');
    }
  }

  Future<bool> _schedule(
    DateTime moment, {
    required String title,
    required String body,
    required bool weekly,
  }) async {
    if (kIsWeb) return false;
    try {
      await _init();
      // Fixed-offset location matching the device offset at
      // the reminder moment; re-scheduled on every app open /
      // subscription change, so offset drift self-corrects.
      final location = tz.Location('device-local', const [0], const [0], [
        tz.TimeZone(
          moment.timeZoneOffset.inMilliseconds,
          isDst: false,
          abbreviation: 'LOCAL',
        ),
      ]);
      await _plugin.zonedSchedule(
        reminderId,
        title,
        body,
        tz.TZDateTime.from(moment, location),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: 'Reminder before your weekly fruit runs out',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: weekly
            ? DateTimeComponents.dayOfWeekAndTime
            : null,
      );
      return true;
    } catch (error) {
      AppLogs.errorLog('Reminder schedule failed: $error');
      return false;
    }
  }

  Future<void> _init() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        channelName,
        description: 'Reminder before your weekly fruit runs out',
        importance: Importance.high,
      ),
    );
  }
}
