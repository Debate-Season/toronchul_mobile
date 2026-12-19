import 'package:debateseason_frontend_v1/core/services/fcm_service.dart';
import 'package:debateseason_frontend_v1/core/services/shared_preferences_service.dart';
import 'package:debateseason_frontend_v1/features/auth/auth_constants.dart';
import 'package:debateseason_frontend_v1/features/auth/domain/entities/users_login_entity.dart';
import 'package:debateseason_frontend_v1/features/auth/domain/repositories/users_login_repository.dart';
import 'package:debateseason_frontend_v1/features/profile/domain/repositories/profile_repository.dart';
import 'package:debateseason_frontend_v1/utils/amplitude_util.dart';
import 'package:debateseason_frontend_v1/utils/base/ui_state.dart';
import 'package:debateseason_frontend_v1/utils/logger.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthViewModel extends GetxController {
  final SharedPreferencesService _pref = SharedPreferencesService();
  late final UsersLoginRepository _usersLoginRepository;
  late final ProfileRepository _profileRepository;

  @override
  void onInit() {
    super.onInit();

    AmplitudeUtil.trackEvent(eventName: 'Auth');
    _usersLoginRepository = Get.find<UsersLoginRepository>();
    _profileRepository = Get.find<ProfileRepository>();
    _kakaoSdkInit();
  }

  void _kakaoSdkInit() {
    KakaoSdk.init(
      nativeAppKey: dotenv.get('KAKAO_APP_KEY'),
      loggingEnabled: true,
    );
  }

  Future<UiState<(bool, bool)>> loginWithKakao() async {
    try {
      final isInstalled = await isKakaoTalkInstalled();
      OAuthToken kakaoToken;
      if (isInstalled) {
        kakaoToken = await UserApi.instance.loginWithKakaoTalk();
      } else {
        kakaoToken = await UserApi.instance.loginWithKakaoAccount();
      }

      log.d(kakaoToken.idToken);
      if (kakaoToken.idToken == null && kakaoToken.accessToken.isEmpty) {
        return UiState.failure('카카오 계정으로 로그인해주세요.');
      }

      final loginStatus = await postUsersLogin(
        idToken: kakaoToken.idToken!,
        socialType: AuthConstants.kakaoLoginType,
      );

      if (loginStatus.$1 && loginStatus.$2) {
        await _getProfile();
        await _initializeAndRegisterFcm();
      }

      return UiState.success(loginStatus);
    } catch (e, stack) {
      log.d('카카오 로그인 실패\n $e \n $stack');
      log.e('================= 카카오 로그인 에러 시작 =================');
      log.e('에러 내용: $e');
      log.e('스택 트레이스: $stack');
      log.e('================= 카카오 로그인 에러 끝 =================');
      return UiState.failure('카카오 로그인에 실패했습니다.');
    }
  }

  Future<UiState<(bool, bool)>> loginWithApple() async {
    try {
      final appleAuth = await SignInWithApple.getAppleIDCredential(scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ]);

      if (appleAuth.identityToken == null && appleAuth.identityToken!.isEmpty) {
        return UiState.failure('애플 계정으로 로그인해주세요.');
      }

      final loginStatus = await postUsersLogin(
        idToken: appleAuth.identityToken!,
        socialType: AuthConstants.appleLoginType,
      );

      if (loginStatus.$1 && loginStatus.$2) {
        await _getProfile();
        await _initializeAndRegisterFcm();
      }

      return UiState.success(loginStatus);
    } catch (e, stack) {
      log.d('애플 로그인 실패\n $e \n $stack');
      return UiState.failure('애플 로그인에 실패했습니다.');
    }
  }

  Future<void> _getProfile() async {
    try {
      final result = await _profileRepository.getProfile();

      result.when(
        loading: () {},
        success: (profile) {
          _pref.setNickname(nickname: profile.nickname);
          _pref.setCommunity(community: profile.community.name);
          _pref.setProfileStatus(profileStatus: true);
        },
        failure: (msg) {},
      );
    } catch (e, stack) {
      log.d('$e \n $stack');
    }
  }

  Future<(bool, bool)> postUsersLogin({
    required String idToken,
    required String socialType,
  }) async {
    return await _usersLoginRepository.postUsersLogin(
      entity: UsersLoginEntity(
        idToken: idToken,
        socialType: socialType,
      ),
    );
  }

  Future<void> _initializeAndRegisterFcm() async {
    try {
      // initialize()는 스플래시에서 이미 호출됨 (중복 호출 시에도 1회만 실행)
      await FcmService().registerFcmToken();
    } catch (e, stack) {
      log.e('FCM initialization failed: $e\n$stack');
    }
  }
}
