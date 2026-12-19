import 'dart:io';

import 'package:debateseason_frontend_v1/common/enums/opinion_type.dart';
import 'package:debateseason_frontend_v1/core/constants/de_colors.dart';
import 'package:debateseason_frontend_v1/core/network/dio_client.dart';
import 'package:debateseason_frontend_v1/core/routers/get_router_name.dart';
import 'package:debateseason_frontend_v1/core/services/shared_preferences_service.dart';
import 'package:debateseason_frontend_v1/features/chat/data/data_sources/room_data_source.dart';
import 'package:debateseason_frontend_v1/features/chat/presentation/view_models/chat_room_view_model.dart';
import 'package:debateseason_frontend_v1/features/chat/presentation/view_models/debate_room_view_model.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/entities/fcm_token_entity.dart';
import 'package:debateseason_frontend_v1/features/notification/domain/repositories/fcm_token_repository.dart';
import 'package:debateseason_frontend_v1/utils/logger.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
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

  // 앱 종료 상태에서 알림 탭으로 실행된 경우, 메인 화면 진입 후 이동할 채팅방 ID
  String? _pendingChatId;

  // 현재 화면에 열려 있는 채팅방 ID (이 방의 메시지는 포그라운드 알림을 띄우지 않음)
  int? _activeChatRoomId;

  // initialize()가 한 번만 실행되도록 보장 (재로그인 시 리스너 중복 등록 및 late final 재할당 방지)
  Future<void>? _initFuture;

  factory FcmService() => _instance;

  FcmService._internal();

  Future<void> initialize() => _initFuture ??= _initialize();

  /// 채팅방 화면 진입 시 호출
  void enterChatRoom(int chatRoomId) => _activeChatRoomId = chatRoomId;

  /// 채팅방 화면 종료 시 호출 (다른 방이 이미 열렸으면 유지)
  void leaveChatRoom(int chatRoomId) {
    if (_activeChatRoomId == chatRoomId) _activeChatRoomId = null;
  }

  /// 기기(OS) 설정에서 이 앱의 알림이 허용되어 있는지
  Future<bool> isSystemNotificationEnabled() async {
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    final status = settings.authorizationStatus;
    return status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional;
  }

  Future<void> _initialize() async {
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

    if (kDebugMode) {
      // Firebase 콘솔 테스트 메시지 발송용
      log.d('[DEBUG] FCM Token: ${await _messaging.getToken()}');
    }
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
      // androidInfo.id는 기기 고유값이 아닌 OS 빌드 번호(예: AP31.240617.003)이므로
      // 설치 시 UUID를 생성해 저장하고 재사용한다.
      _currentDeviceId = _prefs.getOrCreateDeviceId();
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      _currentDeviceId = iosInfo.identifierForVendor;
    }
    log.d('Device ID: $_currentDeviceId');
  }

  Future<void> _initLocalNotifications() async {
    const androidSettings =
        AndroidInitializationSettings('@drawable/ic_notification');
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

    // Android 8.0+ 알림 채널 생성 (서버 푸시의 channel_id 'chat'과 일치해야 함)
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'chat',
            '채팅 알림',
            description: '토론 채팅방 메시지 알림',
            importance: Importance.high,
          ),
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

      // 설정에서 '앱 실행 중 알림'을 끈 경우
      if (!_prefs.getForegroundNotificationEnabled()) return;

      final previewLevel = int.tryParse(data['previewLevel'] ?? '0') ?? 0;
      if (previewLevel == 0) return; // 알림 표시 안 함

      final chatId = data['chatId'] ?? '';
      // 지금 보고 있는 채팅방의 메시지면 알림을 띄우지 않음
      if (_activeChatRoomId != null &&
          int.tryParse(chatId) == _activeChatRoomId) {
        return;
      }

      // 서버와 동일하게 토론 주제 제목이 없으면 '토론철'
      final topicTitle = data['topicTitle'];
      final title =
          (topicTitle == null || topicTitle.isEmpty) ? '토론철' : topicTitle;
      final body = previewLevel >= 2
          ? '${data['nickname'] ?? ''}: ${data['message'] ?? ''}'
          : '새 채팅 메시지가 있습니다.';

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
      // 스플래시 → 메인 화면 이동(offAllNamed) 시 스택이 초기화되므로,
      // 메인 진입 후 consumePendingNavigation()에서 이동한다.
      _pendingChatId = message.data['chatId'];
    }
  }

  /// 메인 화면 진입 직후 호출: 앱 실행을 유발한 알림이 있으면 해당 채팅방으로 이동
  void consumePendingNavigation() {
    final chatId = _pendingChatId;
    _pendingChatId = null;
    if (chatId != null) {
      _navigateToChat(chatId);
    }
  }

  Future<void> _showLocalNotification({
    required String title,
    required String body,
    required String payload,
  }) async {
    // 서버 푸시와 같은 기준으로 채팅방별 알림 1개만 유지
    // (서버: android tag / apns thread-id = 'chat-{chatId}', 시스템 알림 id는 0)
    final chatTag = 'chat-$payload';

    final androidDetails = AndroidNotificationDetails(
      'chat',
      '채팅 알림',
      channelDescription: '토론 채팅방 메시지 알림',
      importance: Importance.high,
      priority: Priority.high,
      tag: chatTag,
      color: DeColors.brand,
    );
    final iosDetails = DarwinNotificationDetails(threadIdentifier: chatTag);

    await _localNotifications.show(
      // Android는 (tag, id)로 알림을 구분 → 서버 푸시(id 0)와 같은 알림을 교체
      Platform.isAndroid ? 0 : (int.tryParse(payload) ?? 0),
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iosDetails),
      payload: payload,
    );
  }

  Future<void> _navigateToChat(String chatId) async {
    final chatRoomId = int.tryParse(chatId);
    if (chatRoomId == null) return;

    // 이미 그 채팅방을 보고 있으면 그대로 둠
    if (Get.currentRoute == GetRouterName.chat &&
        _activeChatRoomId == chatRoomId) {
      return;
    }

    try {
      // RoomDataSource는 DebateBinding에서만 등록되므로 미등록 상태일 수 있음
      final dataSource = Get.isRegistered<RoomDataSource>()
          ? Get.find<RoomDataSource>()
          : RoomDataSource(DioClient().dio);
      final response = await dataSource.getRoom(chatroomId: chatRoomId);

      await _closeRoomScreens();

      // 입장(찬반)을 선택하지 않은 방이면 채팅방 대신 입장 선택 화면으로 보냄
      if (response.data.opinion == OpinionType.neutral) {
        Get.toNamed(
          GetRouterName.debate,
          arguments: {'chatroom_id': chatRoomId, 'issue_title': ''},
        );
        return;
      }

      Get.toNamed(
        GetRouterName.chat,
        arguments: {'room': response.data},
      );
    } catch (e) {
      log.e('Failed to navigate to chat room $chatRoomId: $e');
    }
  }

  /// 채팅방/입장 선택 화면이 열려 있으면 메인까지 닫고, 이전 화면이 정리될 때까지 기다린다.
  ///
  /// 두 화면의 ViewModel이 태그 없이 등록돼 있어서, 열려 있는 상태로 같은 화면을 또 열면
  /// GetX가 이동을 무시하거나(preventDuplicates) 이전 방의 ViewModel을 그대로 쓰고,
  /// 이전 화면이 닫힐 때 새 화면의 ViewModel까지 지워진다.
  Future<void> _closeRoomScreens() async {
    bool isRoomScreenOpen() =>
        Get.isRegistered<ChatRoomViewModel>() ||
        Get.isRegistered<DebateRoomViewModel>();

    if (!isRoomScreenOpen()) return;

    Get.until(
      (route) => route.settings.name == GetRouterName.main || route.isFirst,
    );

    // 닫힘 애니메이션이 끝나야 ViewModel이 삭제되므로 최대 1초 대기
    for (var i = 0; i < 20 && isRoomScreenOpen(); i++) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
  }

  Future<void> registerFcmToken() async {
    try {
      await initialize();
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
      await initialize();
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
