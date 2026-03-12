import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:travel_buddies_apps/firebase_options.dart';
import 'package:travel_buddies_apps/pages/detail_trip.dart';
import 'package:travel_buddies_apps/services/api_service.dart';

// Background Handler
// Must be a top-level function (outside any class)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('📩 Background message: ${message.messageId}');
  debugPrint('   Title : ${message.notification?.title}');
  debugPrint('   Body  : ${message.notification?.body}');
  debugPrint('   Data  : ${message.data}');
}

class NotificationService {
  // Singleton pattern — use NotificationService.instance everywhere
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  // Dependencies
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Navigator key reference
  GlobalKey<NavigatorState>? _navigatorKey;

  void setNavigatorKey(GlobalKey<NavigatorState> key) {
    _navigatorKey = key;
  }

  // Android notification channel
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  // Initialise everything — call once in main()
  Future<void> initialize() async {
    await _initLocalNotifications();
    await _initFCM();
  }

  // Local Notifications
  Future<void> _initLocalNotifications() async {
    // Create Android channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_channel);

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(android: androidSettings, iOS: iosSettings),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('🔔 Local notification tapped: ${response.payload}');
        if (response.payload != null) {
          _handlePayload(response.payload!);
        }
      },
    );
  }

  //* FCM
  Future<void> _initFCM() async {
    // 1. Request permissions
    final NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    debugPrint('🔔 Permission: ${settings.authorizationStatus}');

    // 2. iOS foreground presentation
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // 3. Get FCM token (with APNs retry on iOS)
    await _getFCMToken();

    // 4. Token refresh listener
    _messaging.onTokenRefresh.listen((newToken) async {
      debugPrint('🔄 FCM Token refreshed: $newToken');
      await ApiService.saveFcmToken(newToken);
    });

    // 5. Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('📬 Foreground message: ${message.messageId}');
      _showLocalNotification(message);
    });

    // 6. Background tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('📲 Tapped from background: ${message.messageId}');
      _handleNavigation(message);
    });

    // 7. Terminated tap
    final RemoteMessage? initialMessage =
        await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('🚀 Opened from terminated state');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleNavigation(initialMessage);
      });
    }
  }

  //* Get FCM Token — waits for APNs on iOS
  Future<void> _getFCMToken() async {
    const int maxAttempts = 10;
    const Duration delay = Duration(seconds: 2);

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        if (Platform.isIOS) {
          final String? apnsToken = await _messaging.getAPNSToken();
          if (apnsToken == null) {
            debugPrint(
                '⏳ APNs not ready, attempt $attempt/$maxAttempts — retrying in ${delay.inSeconds}s...');
            await Future.delayed(delay);
            continue;
          }
          debugPrint('✅ APNs token ready');
        }

        final String? token = await _messaging.getToken();
        if (token != null) {
          debugPrint('✅ FCM Token: $token');
          await ApiService.saveFcmToken(token);
          return;
        } else {
          debugPrint('⚠️ FCM token was null on attempt $attempt');
        }
      } catch (e) {
        debugPrint('⚠️ FCM token attempt $attempt/$maxAttempts failed: $e');
      }

      if (attempt < maxAttempts) await Future.delayed(delay);
    }

    debugPrint('❌ Could not retrieve FCM token after $maxAttempts attempts');
  }

  //* Show Local Notification (foreground only)
  void _showLocalNotification(RemoteMessage message) {
    final RemoteNotification? notification = message.notification;
    if (notification == null) return;

    _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          icon: '@mipmap/ic_launcher',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: _encodePayload(message.data),
    );
  }

  //* Navigation — from FCM message
  void _handleNavigation(RemoteMessage message) {
    final data = message.data;
    debugPrint('🗺️ Notification navigation data: $data');
    final String? route = data['route'];
    final String? id = data['id'];
    _route(route, id);
  }

  //* Navigation — from local notification tap
  void _handlePayload(String payload) {
    debugPrint('🗺️ Local notification payload: $payload');
    final params = Uri.splitQueryString(payload);
    _route(params['route'], params['id']);
  }

  //* Central router — add new routes here
  void _route(String? route, String? id) {
    switch (route) {
      case 'trip':
        if (id != null) _navigateToTrip(id);
        break;
      case 'historyOrder':
        _navigatorKey?.currentState?.pushNamed('historyOrder');
        break;
      // Add more cases as your app grows:
      // case 'chat':
      //   _navigatorKey?.currentState?.pushNamed('chat', arguments: id);
      //   break;
      default:
        debugPrint('⚠️ Unknown notification route: $route');
    }
  }

  void _navigateToTrip(String identifier) {
    if (_navigatorKey?.currentState != null &&
        _navigatorKey!.currentState!.mounted) {
      _navigatorKey!.currentState!.push(
        MaterialPageRoute(
          builder: (_) => DetailTrip(identifier: identifier),
        ),
      );
    }
  }

  //* Helpers
  String _encodePayload(Map<String, dynamic> data) {
    return data.entries.map((e) => '${e.key}=${e.value}').join('&');
  }
}