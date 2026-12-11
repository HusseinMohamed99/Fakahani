import 'dart:async';

import 'package:fakahani/core/helpers/constants/firebase_endpoints.dart';
import 'package:fakahani/core/helpers/constants/keys.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/networking/cache/caching_helper.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/networking/firebase/firebase_startup.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Background/terminated push handler. Must be a top-level
/// function. Data-only messages are shown as local
/// notifications; notification messages are displayed by the
/// system itself. Fully guarded: a push must never crash the
/// app, including when Firebase is not configured yet.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await ensureDefaultFirebaseApp();
    final title = message.notification?.title ?? message.data['title'];
    final body = message.notification?.body ?? message.data['body'];
    if (message.notification == null && title != null) {
      await PushNotificationService.showLocalNotification(
        title: title.toString(),
        body: body?.toString() ?? '',
      );
    }
  } catch (error) {
    AppLogs.errorLog('Background push handler failed: $error');
  }
}

/// Receive-side push plumbing: FCM foreground messages become
/// local notifications, the FCM token is stored on the user
/// document (`fcmToken`, additive) for a future trusted server
/// to send to. Sending pushes needs that server (Cloud
/// Functions / backend with FCM credentials) — the app itself
/// never sends. Every Firebase call is guarded so the app and
/// tests run without Firebase.
class PushNotificationService {
  PushNotificationService({
    DatabaseServices? databaseServices,
    String? Function()? userIdProvider,
  }) : _databaseServices = databaseServices,
       _userIdProvider = userIdProvider;

  final DatabaseServices? _databaseServices;
  final String? Function()? _userIdProvider;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const String channelId = 'fakahani_orders';
  static const String channelName = 'Order updates';

  bool _initialized = false;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<String>? _tokenSubscription;

  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  /// Whether the user turned push on (settings toggle /
  /// first-visit prompt). Defaults to off: permission is only
  /// requested after an explicit opt-in.
  bool get isEnabled =>
      CachingHelper.isInitialized &&
      CachingHelper.getData<dynamic>(SharedPrefKeys.pushNotificationsEnabled) ==
          true;

  Future<void> setEnabled(bool enabled) async {
    await CachingHelper.setData(
      SharedPrefKeys.pushNotificationsEnabled,
      enabled,
    );
    await CachingHelper.setData(SharedPrefKeys.pushPromptDismissed, true);
  }

  bool get promptDismissed =>
      CachingHelper.isInitialized &&
      CachingHelper.getData<dynamic>(SharedPrefKeys.pushPromptDismissed) ==
          true;

  /// Initializes local notifications and the foreground/token
  /// listeners. Does not request permission. Safe to call when
  /// Firebase is absent (becomes a no-op) and safe to repeat.
  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;
    try {
      await _initLocalNotifications();
      if (!_firebaseReady) return;
      _foregroundSubscription = FirebaseMessaging.onMessage.listen(
        _onForegroundMessage,
      );
      _tokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen((
        token,
      ) {
        unawaited(_storeToken(token));
      });
      if (isEnabled) {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) await _storeToken(token);
      }
    } catch (error) {
      AppLogs.errorLog('Push initialize failed: $error');
    }
  }

  /// Requests notification permission (system prompt on
  /// Android 13+ / iOS) and, when granted, registers the FCM
  /// token on the user document. Returns whether permission
  /// was granted. Never throws.
  Future<bool> requestPermissionAndRegister() async {
    if (kIsWeb) return false;
    try {
      await _initLocalNotifications();
      var granted = false;
      if (_firebaseReady) {
        final settings = await FirebaseMessaging.instance.requestPermission();
        granted =
            settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
      }
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final androidGranted = await androidPlugin
          ?.requestNotificationsPermission();
      granted = granted || (androidGranted ?? false);
      if (granted && _firebaseReady) {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) await _storeToken(token);
      }
      return granted;
    } catch (error) {
      AppLogs.errorLog('Push permission request failed: $error');
      return false;
    }
  }

  /// Turning push off: forget the token locally and on the
  /// user document so a future server stops targeting it.
  Future<void> unregister() async {
    try {
      if (_firebaseReady) {
        await FirebaseMessaging.instance.deleteToken();
      }
      final userId = _userIdProvider?.call();
      if (userId != null && userId.isNotEmpty) {
        await _databaseServices?.updateData(
          path: FirebaseEndpoints.usersCollection,
          documentID: userId,
          data: {'fcmToken': null},
        );
      }
    } catch (error) {
      AppLogs.errorLog('Push unregister failed: $error');
    }
  }

  Future<void> dispose() async {
    await _foregroundSubscription?.cancel();
    await _tokenSubscription?.cancel();
    _initialized = false;
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    if (!isEnabled) return;
    final title = message.notification?.title ?? message.data['title'];
    final body = message.notification?.body ?? message.data['body'];
    if (title == null) return;
    await showLocalNotification(
      title: title.toString(),
      body: body?.toString() ?? '',
    );
  }

  Future<void> _storeToken(String token) async {
    try {
      final userId = _userIdProvider?.call();
      if (userId == null || userId.isEmpty) return;
      // Additive fields on the existing user document; failure
      // (offline, missing doc, rules) is logged, never fatal.
      await _databaseServices?.updateData(
        path: FirebaseEndpoints.usersCollection,
        documentID: userId,
        data: {
          'fcmToken': token,
          'fcmTokenUpdatedAt': DateTime.now().toIso8601String(),
        },
      );
    } catch (error) {
      AppLogs.errorLog('Storing FCM token failed: $error');
    }
  }

  static Future<void> _initLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _localNotifications.initialize(
      const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        channelName,
        description: 'Updates about your Fakahani orders',
        importance: Importance.high,
      ),
    );
  }

  static Future<void> showLocalNotification({
    required String title,
    required String body,
  }) async {
    try {
      await _initLocalNotifications();
      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: 'Updates about your Fakahani orders',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (error) {
      AppLogs.errorLog('Local notification failed: $error');
    }
  }
}
