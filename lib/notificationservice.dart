import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_core/firebase_core.dart';

class NotificationService {
  //messaging: FCM instance for handling remote notifications
  final FirebaseMessaging messaging = FirebaseMessaging.instance;
  // flutterLocalNotificationsPlugin: Plugin for displaying local notifications
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  //step2:
  // Purpose: Handles notifications when the app is in background or terminated state.
  // Key Points:
  // Must be a top-level or static function
  // Initializes Firebase before processing
  // Logs the message ID for debugging

  static Future<void> _firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
    await Firebase.initializeApp();
    debugPrint("Background Message Received: ${message.messageId}");
  }

//step 3
  //Purpose: Requests notification permissions from the user (iOS) or checks permissions (Android).
  // Permission Types:
  // alert: Show notification alerts
  // badge: Show badge on app icon
  // sound: Play notification sounds
  // criticalAlert: High-priority notifications (requires special entitlement)
  // provisional: Quiet notifications (iOS 12+)
  Future<void> registerPushNotificationHandler() async {
    // Request permissions
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted permission');
    } else {
      debugPrint('User declined or did not accept permission');
    }

    // Background Handler
    //Purpose: Registers the background message handler with FCM.
    // Important: This must be called before any other FCM operations.
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Local Notification Setup
    //Creates a notification channel for Android (required for Android 8.0+).
    // Channel Properties:
    // id: Unique identifier for the channel
    // name: User-visible channel name
    // description: Channel description shown in settings
    // importance: Determines notification behavior (sound, vibration, etc.)
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    // Register the channel with the platform
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

//Configures local notification settings for each platform.
// Components:
// Android: Uses app launcher icon as notification icon
// iOS: Default Darwin (iOS/macOS) settings
// Callback: Handles notification taps
    var initializationSettingsAndroid =
    const AndroidInitializationSettings('@mipmap/ic_launcher');
    var initializationSettingsIOS = const DarwinInitializationSettings();
    var initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        onSelectNotification(response.payload);
      },
    );

    // Foreground notifications
    //Displays notifications when app is in foreground.
    // Process:
    // Listens for incoming messages
    // Extracts notification content
    // Shows local notification with custom styling
    // Includes message data as JSON payload
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      debugPrint("Foreground Message: ${message.notification?.title}");

      RemoteNotification? notification = message.notification;

      if (notification != null) {
        flutterLocalNotificationsPlugin.show(
          id: notification.hashCode,
          title: notification.title,
          body: notification.body,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              color: Colors.blue,
              importance: Importance.max,
            ),
          ),
          payload: jsonEncode(message.data),
        );
      }
    });

    // Handle notification tap
    //Handles when user taps a notification to open the app.
    // Use Case: Navigate to specific screens or perform actions based on notification data.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint("Notification Clicked: ${message.data}");
    });

    debugPrint("Notification Service Registered");
  }


//Processes notification taps from local notifications.
// Features:
// Safe null checking
// JSON payload parsing
// Error handling for malformed data
  void onSelectNotification(String? data) {
    debugPrint("Local Notification Clicked: $data");
    if (data?.isNotEmpty ?? false) {
      try {
        Map<String, dynamic> payload = jsonDecode(data!);
        debugPrint("Notification Payload: $payload");
      } catch (e) {
        debugPrint("Error decoding notification payload: $e");
      }
    }
  }


  // Gets the unique FCM token for this device/app installation.
  // Usage: Send this token to your server to target specific devices with notifications.
  Future<String> getDeviceToken() async {
    String token = await messaging.getToken() ?? "";
    debugPrint('Firebase Token: $token');
    return token;
  }
}
