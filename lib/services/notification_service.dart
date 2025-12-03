// lib/services/notification_service.dart

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'dart:io';

class NotificationService {
  // Singleton instance
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  // Notification callback
  Function(Map<String, dynamic>)? onNotificationTap;

  // ==================== INITIALIZATION ====================

  /// Initialize notification service
  Future<void> initialize() async {
    // Request permission
    await _requestPermission();

    // Configure FCM
    await _configureFCM();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Get FCM token
    final token = await getToken();
    print('FCM Token: $token');
  }

  /// Request notification permission
  Future<void> _requestPermission() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    print('Notification permission: ${settings.authorizationStatus}');
  }

  /// Configure Firebase Cloud Messaging
  Future<void> _configureFCM() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle notification taps when app is in background/terminated
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Check if app was opened from notification
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      _handleNotificationTap(initialMessage);
    }
  }

  /// Initialize local notifications
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onLocalNotificationTap,
    );
  }

  // ==================== MESSAGE HANDLERS ====================

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('Foreground message: ${message.messageId}');

    if (message.notification != null) {
      _showLocalNotification(
        title: message.notification!.title ?? 'Notification',
        body: message.notification!.body ?? '',
        payload: message.data,
      );
    }
  }

  /// Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    print('Notification tapped: ${message.messageId}');

    if (onNotificationTap != null) {
      onNotificationTap!(message.data);
    }
  }

  /// Handle local notification tap
  void _onLocalNotificationTap(NotificationResponse response) {
    print('Local notification tapped: ${response.payload}');

    if (response.payload != null && onNotificationTap != null) {
      // Parse payload if needed
      onNotificationTap!({'payload': response.payload});
    }
  }

  // ==================== LOCAL NOTIFICATIONS ====================

  /// Show local notification
  Future<void> _showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'ride_channel',
      'Ride Notifications',
      channelDescription: 'Notifications for ride requests and updates',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      sound: RawResourceAndroidNotificationSound('notification_sound'),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecond,
      title,
      body,
      notificationDetails,
      payload: payload?.toString(),
    );
  }

  /// Show ride request notification
  Future<void> showRideRequestNotification({
    required String passengerName,
    required String pickupLocation,
    required double fare,
  }) async {
    await _showLocalNotification(
      title: '🚗 New Ride Request',
      body: '$passengerName is requesting a ride from $pickupLocation. Fare: ₹${fare.toStringAsFixed(0)}',
      payload: {'type': 'ride_request'},
    );
  }

  /// Show ride accepted notification
  Future<void> showRideAcceptedNotification({
    required String passengerName,
  }) async {
    await _showLocalNotification(
      title: '✅ Ride Accepted',
      body: 'You accepted the ride request from $passengerName',
      payload: {'type': 'ride_accepted'},
    );
  }

  /// Show ride started notification
  Future<void> showRideStartedNotification({
    required String passengerName,
  }) async {
    await _showLocalNotification(
      title: '🚀 Ride Started',
      body: 'Your ride with $passengerName has started',
      payload: {'type': 'ride_started'},
    );
  }

  /// Show ride completed notification
  Future<void> showRideCompletedNotification({
    required double earnings,
  }) async {
    await _showLocalNotification(
      title: '🎉 Ride Completed',
      body: 'You earned ₹${earnings.toStringAsFixed(0)} from this ride',
      payload: {'type': 'ride_completed'},
    );
  }

  /// Show earnings notification
  Future<void> showEarningsNotification({
    required double amount,
    required String message,
  }) async {
    await _showLocalNotification(
      title: '💰 Earnings Update',
      body: message,
      payload: {'type': 'earnings', 'amount': amount.toString()},
    );
  }

  /// Show verification status notification
  Future<void> showVerificationNotification({
    required bool isApproved,
    String? message,
  }) async {
    await _showLocalNotification(
      title: isApproved ? '✅ Account Verified' : '❌ Verification Failed',
      body: message ?? (isApproved 
          ? 'Your account has been verified. You can now start accepting rides.'
          : 'Your verification failed. Please check your documents.'),
      payload: {'type': 'verification', 'approved': isApproved.toString()},
    );
  }

  /// Show custom notification
  Future<void> showCustomNotification({
    required String title,
    required String body,
    Map<String, dynamic>? payload,
  }) async {
    await _showLocalNotification(
      title: title,
      body: body,
      payload: payload,
    );
  }

  // ==================== FCM TOKEN ====================

  /// Get FCM token
  Future<String?> getToken() async {
    try {
      return await _fcm.getToken();
    } catch (e) {
      print('Error getting FCM token: $e');
      return null;
    }
  }

  /// Delete FCM token
  Future<void> deleteToken() async {
    try {
      await _fcm.deleteToken();
    } catch (e) {
      print('Error deleting FCM token: $e');
    }
  }

  /// Listen to token refresh
  Stream<String> onTokenRefresh() {
    return _fcm.onTokenRefresh;
  }

  // ==================== TOPICS ====================

  /// Subscribe to topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _fcm.subscribeToTopic(topic);
      print('Subscribed to topic: $topic');
    } catch (e) {
      print('Error subscribing to topic: $e');
    }
  }

  /// Unsubscribe from topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _fcm.unsubscribeFromTopic(topic);
      print('Unsubscribed from topic: $topic');
    } catch (e) {
      print('Error unsubscribing from topic: $e');
    }
  }

  /// Subscribe driver to relevant topics
  Future<void> subscribeDriverTopics(String driverId, String city) async {
    await subscribeToTopic('drivers');
    await subscribeToTopic('driver_$driverId');
    await subscribeToTopic('city_$city');
  }

  /// Unsubscribe driver from topics
  Future<void> unsubscribeDriverTopics(String driverId, String city) async {
    await unsubscribeFromTopic('drivers');
    await unsubscribeFromTopic('driver_$driverId');
    await unsubscribeFromTopic('city_$city');
  }

  // ==================== NOTIFICATION CHANNELS ====================

  /// Create notification channels (Android)
  Future<void> createNotificationChannels() async {
    if (Platform.isAndroid) {
      const rideChannel = AndroidNotificationChannel(
        'ride_channel',
        'Ride Notifications',
        description: 'Notifications for ride requests and updates',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );

      const earningsChannel = AndroidNotificationChannel(
        'earnings_channel',
        'Earnings Notifications',
        description: 'Notifications for earnings updates',
        importance: Importance.defaultImportance,
      );

      const systemChannel = AndroidNotificationChannel(
        'system_channel',
        'System Notifications',
        description: 'System and account notifications',
        importance: Importance.defaultImportance,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(rideChannel);

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(earningsChannel);

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(systemChannel);
    }
  }

  // ==================== BADGE ====================

  /// Update notification badge count
  Future<void> updateBadgeCount(int count) async {
    // iOS only
    if (Platform.isIOS) {
      await _fcm.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  /// Clear specific notification
  Future<void> clearNotification(int id) async {
    await _localNotifications.cancel(id);
  }
}

// Top-level function for background messages
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Background message: ${message.messageId}');
}