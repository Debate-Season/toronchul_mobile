import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  static final SharedPreferencesService _instance =
      SharedPreferencesService._internal();

  late final SharedPreferences _prefs;

  SharedPreferencesService._internal();

  factory SharedPreferencesService() => _instance;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> setSocialType({required String socialType}) async =>
      await _prefs.setString('social_type', socialType);

  String getSocialType() => _prefs.getString('social_type') ?? '';

  Future<void> setProfileStatus({required bool profileStatus}) async =>
      await _prefs.setBool('profile_status', profileStatus);

  bool getProfileStatus() => _prefs.getBool('profile_status') ?? false;

  Future<void> setNickname({required String nickname}) async =>
      await _prefs.setString('nickname', nickname);

  String getNickname() => _prefs.getString('nickname') ?? '';

  Future<void> setCommunity({required String community}) async =>
      await _prefs.setString('community', community);

  String getCommunity() => _prefs.getString('community') ?? '';

  Future<void> setTermsStatus({required bool termsStatus}) async =>
      await _prefs.setBool('terms_status', termsStatus);

  bool getTermsStatus() => _prefs.getBool('terms_status') ?? false;

  // 범용 String 메서드들
  Future<void> setString(String key, String value) async =>
      await _prefs.setString(key, value);

  String getString(String key) => _prefs.getString(key) ?? '';

  static const _deviceIdKey = 'device_id';

  /// 앱 설치 단위의 고유 기기 ID (FCM 토큰 관리용). 없으면 UUID v4를 생성해 저장.
  String getOrCreateDeviceId() {
    final saved = _prefs.getString(_deviceIdKey);
    if (saved != null && saved.isNotEmpty) return saved;

    final newId = _generateUuidV4();
    _prefs.setString(_deviceIdKey, newId);
    return newId;
  }

  static const _foregroundNotificationKey = 'foreground_notification_enabled';

  /// 앱 실행 중(포그라운드) 채팅 알림 표시 여부. 기본값 켜짐.
  Future<void> setForegroundNotificationEnabled(bool enabled) async =>
      await _prefs.setBool(_foregroundNotificationKey, enabled);

  bool getForegroundNotificationEnabled() =>
      _prefs.getBool(_foregroundNotificationKey) ?? true;

  String _generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // version 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // variant
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  /// 로그아웃/탈퇴 시 호출. 기기 ID와 기기 단위 알림 설정은 유지한다.
  /// (기기 ID가 바뀌면 서버에 같은 FCM 토큰이 다른 deviceId로 중복 등록될 수 있음)
  Future<void> clear() async {
    final deviceId = _prefs.getString(_deviceIdKey);
    final foregroundEnabled = _prefs.getBool(_foregroundNotificationKey);
    await _prefs.clear();
    if (deviceId != null) {
      await _prefs.setString(_deviceIdKey, deviceId);
    }
    if (foregroundEnabled != null) {
      await _prefs.setBool(_foregroundNotificationKey, foregroundEnabled);
    }
  }
}
