import 'dart:io';

import 'package:debateseason_frontend_v1/core/routers/get_router_name.dart';
import 'package:debateseason_frontend_v1/core/services/fcm_service.dart';
import 'package:debateseason_frontend_v1/core/services/pip_controller.dart';
import 'package:debateseason_frontend_v1/core/services/shared_preferences_service.dart';
import 'package:debateseason_frontend_v1/features/splash/bindings/splash_binding.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

import 'core/constants/de_colors.dart';
import 'core/routers/get_router.dart';
import 'utils/amplitude_util.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseBackgroundMessageHandler);

  final prefsService = SharedPreferencesService();
  await prefsService.init();
  if (kDebugMode) {
    final envFile = Platform.isAndroid ? '.env.dev.android' : '.env.dev.ios';
    await dotenv.load(fileName: envFile);
  } else {
    await dotenv.load(fileName: '.env.prod');
    AmplitudeUtil.init();
  }

  _initUiSettings();

  Get.put(PipController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialBinding: SplashBinding(),
      initialRoute: GetRouterName.splash,
      getPages: GetRouter.getPages,
      theme: ThemeData.light(),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(1.0)),
          child: child!,
        );

      },
    );
  }
}

void _initUiSettings() {
  // 시스템 상태바 색상 변경
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    statusBarColor: DeColors.grey120,
    statusBarIconBrightness: Brightness.light,
  ));

  // 세로 방향 고정
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
}
