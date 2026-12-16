import 'package:debateseason_frontend_v1/common/constants/error_constants.dart';
import 'package:debateseason_frontend_v1/core/routers/get_router_name.dart';
import 'package:debateseason_frontend_v1/core/services/fcm_service.dart';
import 'package:debateseason_frontend_v1/core/services/secure_storage_service.dart';
import 'package:debateseason_frontend_v1/core/services/shared_preferences_service.dart';
import 'package:debateseason_frontend_v1/features/splash/domain/app_version_entity.dart';
import 'package:debateseason_frontend_v1/features/splash/domain/app_version_repository.dart';
import 'package:debateseason_frontend_v1/utils/amplitude_util.dart';
import 'package:debateseason_frontend_v1/utils/de_snack_bar.dart';
import 'package:debateseason_frontend_v1/utils/logger.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SplashViewModel extends GetxController {
  final storage = SecureStorageService();
  final pref = SharedPreferencesService();
  late AppVersionRepository _appVersionRepository;
  final nextRoute = ''.obs;
  final _profileStatus = false.obs;
  final appVersion = Rx<AppVersionEntity?>(null);

  bool get profileStatus => _profileStatus.value;

  @override
  void onInit() {
    super.onInit();

    AmplitudeUtil.trackEvent(eventName: 'Splash');
    _appVersionRepository = Get.find<AppVersionRepository>();
    _startSplash();
  }

  void _startSplash() async {
    await Future.wait([
      Future.delayed(const Duration(seconds: 1)),
      _initializeFcm(),
    ]);

    await getAppVersions();
  }

  Future<void> _initializeFcm() async {
    try {
      await FcmService().initialize();
    } catch (e, stack) {
      log.e('FCM initialization failed: $e\n$stack');
    }
  }

  Future<void> getAppVersions() async {
    final packageInfo = await PackageInfo.fromPlatform();
    final versionCode = int.parse(packageInfo.buildNumber);

    final appVersionRes = await _appVersionRepository.getAppVersion(
      versionCode: versionCode,
    );

    appVersionRes.when(
      loading: () {},
      success: (appVersionRes) {
        // if (appVersionRes.versionCode > versionCode) {
        //   appVersion.value = appVersionRes;
        // } else {
        //   determineNextRoute();
        // }
        determineNextRoute();
      },
      failure: (msg) {
        deSnackBar(ErrorConstants.SERVER_ERROR);
      },
    );
  }

  Future<void> determineNextRoute() async {
    final String accessToken = await storage.getAccessToken();
    final bool profileStatus = pref.getProfileStatus();
    final bool termsStatus = pref.getTermsStatus();

    log.d(
      'AccessToken : $accessToken\n'
      'ProfileStatus : $profileStatus\n'
      'TermsStatus : $termsStatus',
    );

    if (accessToken.isNotEmpty) {
      // 자동 로그인 사용자도 토큰 등록 (변경 없으면 내부에서 스킵)
      FcmService().registerFcmToken();

      if (termsStatus) {
        if (profileStatus) {
          nextRoute.value = GetRouterName.main;
        } else {
          nextRoute.value = GetRouterName.profileInput;
        }
      } else {
        _profileStatus.value = profileStatus;
        nextRoute.value = GetRouterName.terms;
      }
    } else {
      nextRoute.value = GetRouterName.auth;
    }
  }
}
