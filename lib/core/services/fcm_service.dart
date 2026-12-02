import 'dart:io';

import 'package:debateseason_frontend_v1/core/routers/get_router_name.dart';
import 'package:debateseason_frontend_v1/core/services/shared_preferences_service.dart';
import 'package:debateseason_frontend_v1/features/chat/data/data_sources/room_data_source.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/entities/fcm_token_entity.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/repositories/fcm_token_repository.dart';
import 'package:debateseason_frontend_v1/utils/logger.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

// 백그라운드 메시지 핸들러 (top-level 함수 필수)
@pragma('vm:entry-point')
Future<void> firebaseBackgroundMessageHandler(RemoteMessage message) async {
  // 백그라운드에서는 시스템이 알림을 자동 표시하므로 별도 처리 불필요
  log.d('Background message received: ${message.data}');
}

class FcmService {
  static final FcmService _instance = FcmService._internal();

  late final FirebaseMessaging _messaging;
  late final SharedPreferencesService _prefs;
  late final FcmTokenRepository _repository;

  String? _currentToken;
  String? _currentDeviceId;

  factory FcmService() => _instance;

  FcmService._internal();

  Future<void> initialize() async {
    _messaging = FirebaseMessaging.instance;
    _prefs = SharedPreferencesService();
    _repository = Get.find<FcmTokenRepository>();

    await _requestPermission();
    await _initializeDeviceId();
    await _initLocalNotifications();
    await _setupTokenRefreshListener();
    _setupForegroundMessageHandler();
    _setupBackgroundTapHandler();
    await _handleInitialMessage();
  }

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );
    log.d('FCM Permission status: ${settings.authorizationStatus}');
  }

  Future<void> _initializeDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      _currentDeviceId = androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      _currentDeviceId = iosInfo.identifierForVendor;
    }
    log.d('Device ID: $_currentDeviceId');
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();

    await _localNotifications.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload != null) {
          _navigateToChat(payload);
        }
      },
    );
  }

  Future<void> _setupTokenRefreshListener() async {
    _messaging.onTokenRefresh.listen((newToken) async {
      log.d('FCM Token refreshed: $newToken');
      if (_currentToken != newToken) {
        final oldToken = _currentToken;
        _currentToken = newToken;
        if (oldToken != null) {
          await _updateFcmToken();
        }
      }
    });
  }

  void _setupForegroundMessageHandler() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log.d('Foreground message received: ${message.data}');

      final data = message.data;
      final type = data['type'];

      if (type != 'chat') return;

      final previewLevel = int.tryParse(data['previewLevel'] ?? '0') ?? 0;
      if (previewLevel == 0) return; // 알림 표시 안 함

      final title = data['topicTitle'] ?? '새 메시지';
      final body = previewLevel >= 2
          ? '${data['nickname'] ?? ''}: ${data['message'] ?? ''}'
          : '새 채팅 메시지가 있습니다.';
      final chatId = data['chatId'] ?? '';

      await _showLocalNotification(
        title: title,
        body: body,
        payload: chatId,
      );
    });
  }

  void _setupBackgroundTapHandler() {
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log.d('Notification tapped (background): ${message.data}');
      final chatId = message.data['chatId'];
      if (chatId != null) {
        _navigateToChat(chatId);
      }
    });
  }

  // 앱이 종료된 상태에서 알림 탭으로 실행된 경우
  Future<void> _handleInitialMessage() async {
    final message = await _messaging.getInitialMessage();
    if (message != null) {
      log.d('App opened from terminated state via notification: ${message.data}');
      final chatId = message.data['chatId'];
      if (chatId != null) {
        // 앱 초기화 후 이동해야 하므로 딜레이
        Future.delayed(const Duration(milliseconds: 500), () {
          _navigateToChat(chatId);
        });
      }
    }
  }

  Future<void> _showLocalNotification({
    required String title,
    required String body,
    required String payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'chat',
      '채팅 알림',
      channelDescription: '토론 채팅방 메시지 알림',
      importance: Importance.high,
      priority: Priority.high,
    );
    const iosDetails = DarwinNotificationDetails();

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      const NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: payload,
    );
  }

  Future<void> _navigateToChat(String chatId) async {
    final chatRoomId = int.tryParse(chatId);
    if (chatRoomId == null) return;

    try {
      final dataSource = Get.find<RoomDataSource>();
      final response = await dataSource.getRoom(chatroomId: chatRoomId);

      Get.toNamed(
        GetRouterName.chat,
        arguments: {'room': response.data},
      );
    } catch (e) {
      log.e('Failed to navigate to chat room $chatRoomId: $e');
    }
  }

  Future<void> registerFcmToken() async {
    try {
      _currentToken = await _messaging.getToken();

      if (_currentToken != null && _currentDeviceId != null) {
        if (!await _shouldUpdateToken()) {
          log.d('FCM Token already up to date');
          return;
        }

        log.d('Registering FCM Token: $_currentToken');

        final result = await _repository.postFcmToken(
          entity: FcmTokenEntity(
            fcmToken: _currentToken!,
            deviceId: _currentDeviceId!,
            deviceType: Platform.isAndroid ? 'android' : 'ios',
          ),
        );

        result.when(
          loading: () {},
          success: (_) async {
            await _saveTokenToLocal();
            log.d('FCM Token registered successfully');
          },
          failure: (message) {
            log.e('FCM Token registration failed: $message');
          },
        );
      }
    } catch (e) {
      log.e('FCM Token registration error: $e');
    }
  }

  Future<void> _updateFcmToken() async {
    try {
      if (_currentToken != null && _currentDeviceId != null) {
        log.d('Updating FCM Token: $_currentToken');

        final result = await _repository.putFcmToken(
          entity: FcmTokenEntity(
            fcmToken: _currentToken!,
            deviceId: _currentDeviceId!,
            deviceType: Platform.isAndroid ? 'android' : 'ios',
          ),
        );

        result.when(
          loading: () {},
          success: (_) async {
            await _saveTokenToLocal();
            log.d('FCM Token updated successfully');
          },
          failure: (message) {
            log.e('FCM Token update failed: $message');
          },
        );
      }
    } catch (e) {
      log.e('FCM Token update error: $e');
    }
  }

  Future<void> deleteFcmToken() async {
    try {
      if (_currentDeviceId == null) {
        await _initializeDeviceId();
      }

      if (_currentDeviceId != null) {
        final result = await _repository.deleteFcmToken(
          deviceId: _currentDeviceId!,
        );

        result.when(
          loading: () {},
          success: (_) async {
            await _prefs.setString('last_fcm_token', '');
            await _prefs.setString('last_device_id', '');
            log.d('FCM Token deleted successfully');
          },
          failure: (message) {
            log.e('FCM Token deletion failed: $message');
          },
        );
      }
    } catch (e) {
      log.e('FCM Token deletion error: $e');
    }
  }

  Future<void> _saveTokenToLocal() async {
    if (_currentToken != null && _currentDeviceId != null) {
      await _prefs.setString('last_fcm_token', _currentToken!);
      await _prefs.setString('last_device_id', _currentDeviceId!);
    }
  }

  Future<bool> _shouldUpdateToken() async {
    final lastToken = _prefs.getString('last_fcm_token');
    final lastDeviceId = _prefs.getString('last_device_id');
    return lastToken != _currentToken || lastDeviceId != _currentDeviceId;
  }
}
