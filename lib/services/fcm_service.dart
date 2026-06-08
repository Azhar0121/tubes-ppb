import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'api_service.dart';

class FcmService {
  static final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // 1. Minta izin notifikasi
    await _messaging.requestPermission(alert: true, badge: true, sound: true);

    // 2. Init local notifications DULU
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    await _localNotif.initialize(
      const InitializationSettings(android: androidSettings),
    );

    // 3. Buat channel SETELAH initialize
    const channel = AndroidNotificationChannel(
      'high_importance_channel',
      'Notifikasi AC Ku',
      description: 'Notifikasi pesanan servis AC',
      importance: Importance.max,
    );

    await _localNotif
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    // 4. Dengarkan notifikasi saat app foreground
    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('FCM Foreground: ${message.notification?.title}');
      if (message.notification != null) {
        _tampilkanNotifikasiLokal(
          title: message.notification!.title ?? 'AC Ku',
          body: message.notification!.body ?? '',
        );
      }
    });
  }

  static Future<void> _tampilkanNotifikasiLokal({
    required String title,
    required String body,
  }) async {
    await _localNotif.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'high_importance_channel',
          'Notifikasi AC Ku',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
        ),
      ),
    );
  }

  // Ambil FCM token dan kirim ke backend
  static Future<void> daftarkanToken() async {
    try {
      final token = await _messaging.getToken();
      debugPrint('FCM Token: $token');

      if (token != null) {
        await ApiService.put('/auth/fcm-token', {'fcm_token': token});
        debugPrint('FCM token berhasil didaftarkan');
      }

      // Refresh token otomatis jika berubah
      _messaging.onTokenRefresh.listen((newToken) async {
        try {
          await ApiService.put('/auth/fcm-token', {'fcm_token': newToken});
          debugPrint('FCM token diperbarui');
        } catch (e) {
          debugPrint('Gagal refresh FCM token: $e');
        }
      });
    } catch (e) {
      debugPrint('Gagal daftarkan FCM token: $e');
    }
  }
}
