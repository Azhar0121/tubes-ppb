import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class WebSocketService {
  static final PusherChannelsFlutter _pusher =
      PusherChannelsFlutter.getInstance();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      await _pusher.init(
        apiKey:  AppConfig.reverbKey,
        cluster: 'mt1',
        useTLS:  false,
        authEndpoint: '${AppConfig.baseUrl.replaceAll('/api', '')}/broadcasting/auth',

        // Auth untuk private channel Laravel Reverb
        onAuthorizer: (channelName, socketId, options) async {
          return await _auth(channelName, socketId);
        },

        onConnectionStateChange: (curr, prev) {
          debugPrint('WebSocket: $prev → $curr');
        },
        onError: (message, code, error) {
          debugPrint('WebSocket Error: $message');
        },
      );

      await _pusher.connect();
      _initialized = true;
      debugPrint('WebSocket init berhasil');
    } catch (e) {
      debugPrint('WebSocket init gagal: $e');
    }
  }

  static Future<dynamic> _auth(
    String channelName,
    String socketId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token') ?? '';
      final base  = AppConfig.baseUrl.replaceAll('/api', '');

      final response = await http.post(
        Uri.parse('$base/broadcasting/auth'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type':  'application/json',
          'Accept':        'application/json',
        },
        body: json.encode({
          'socket_id':    socketId,
          'channel_name': channelName,
        }),
      );

      debugPrint('WS Auth ${response.statusCode}: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      debugPrint('WS Auth error: $e');
      return null;
    }
  }

  static Future<void> subscribePengguna({
    required int    idPengguna,
    required String token,
    required Function(Map<String, dynamic>) onEvent,
  }) async {
    try {
      await _pusher.subscribe(
        channelName: 'private-pengguna.$idPengguna',
        // Hapus onSubscriptionSucceeded — penyebab error tipe
        onEvent: (dynamic event) {
          try {
            String?  eventName;
            dynamic  eventData;

            if (event is PusherEvent) {
              eventName = event.eventName;
              eventData = event.data;
            } else if (event is Map) {
              eventName = event['event']?.toString();
              eventData = event['data'];
            } else {
              debugPrint('Unknown event type: ${event.runtimeType}');
              return;
            }

            debugPrint('WS Event: $eventName | Data: $eventData');
            if (eventName == null) return;

            final isStatus =
                eventName.contains('status') ||
                eventName.contains('StatusPesanan') ||
                eventName == 'status.diperbarui';

            if (isStatus) {
              Map<String, dynamic> data;
              if (eventData is String) {
                data = json.decode(eventData) as Map<String, dynamic>;
              } else if (eventData is Map) {
                data = Map<String, dynamic>.from(eventData);
              } else {
                data = {};
              }
              onEvent(data);
            }
          } catch (e) {
            debugPrint('Parse event error: $e');
          }
        },
      );
      debugPrint('Subscribe ke private-pengguna.$idPengguna berhasil');
    } catch (e) {
      debugPrint('Subscribe error: $e');
    }
  }

  static Future<void> disconnect() async {
    try {
      if (_initialized) {
        await _pusher.disconnect();
        _initialized = false;
        debugPrint('WebSocket terputus');
      }
    } catch (e) {
      debugPrint('Disconnect error: $e');
    }
  }
}