// ===========================================================================
// Project: Tivaly - Live Streaming Player (Modular GetX MVC+S)
// Environment:
//   - Flutter Version: 3.41.9 (Channel: stable)
//   - Dart SDK: 3.11.5
// Platforms: Android, iOS, Windows Desktop
// ===========================================================================

import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:media_kit/media_kit.dart';

import 'app/core/network/network_info.dart';
import 'app/core/routes/app_pages.dart';
import 'app/core/routes/app_routes.dart';
import 'app/core/services/dead_channel_service.dart';
import 'app/core/services/locale_service.dart';
import 'app/core/services/storage_service.dart';
import 'app/core/services/theme_controller.dart';
import 'app/core/values/app_colors.dart';
import 'app/core/values/app_strings.dart';
import 'app/data/providers/favorites_provider.dart';
import 'app/modules/favorites/controllers/favorite_controller.dart';
import 'app/modules/home/controllers/history_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  // Initialize MediaKit for video playback across mobile & desktop
  MediaKit.ensureInitialized();

  // Initialize Hive for playlist & favorites storage
  await Hive.initFlutter();

  // Allow portrait and landscape orientations for immersive mobile video
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  // Initialize permanent services
  await StorageService.init();
  Get.put(StorageService(), permanent: true);
  Get.put(DeadChannelService(), permanent: true);
  Get.put(LocaleService(), permanent: true);
  Get.put(ThemeController(), permanent: true);
  Get.put(NetworkInfo(), permanent: true);
  Get.put(FavoritesProvider(), permanent: true);
  Get.put(FavoriteController(), permanent: true);
  Get.put(HistoryController(), permanent: true);

  _configEasyLoading();

  runApp(const IptvApp());
}

void _configEasyLoading() {
  EasyLoading.instance
    ..displayDuration = const Duration(seconds: 2)
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    ..loadingStyle = EasyLoadingStyle.dark
    ..radius = 12
    ..maskType = EasyLoadingMaskType.black
    ..userInteractions = false;
}

class IptvApp extends StatelessWidget {
  const IptvApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.to;
    final localeService = LocaleService.to;

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return Obx(
          () {
            final isDark = themeController.isDarkMode.value;
            final overlayStyle = SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness:
                  isDark ? Brightness.light : Brightness.dark,
              systemNavigationBarColor:
                  isDark ? AppColors.scaffoldDark : Colors.white,
              systemNavigationBarIconBrightness:
                  isDark ? Brightness.light : Brightness.dark,
            );
            SystemChrome.setSystemUIOverlayStyle(overlayStyle);

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: overlayStyle,
              child: GetMaterialApp(
                title: 'Tivaly',
                debugShowCheckedModeBanner: false,
                translations: AppStrings(),
                locale: localeService.currentLocale.value,
                fallbackLocale: LocaleService.englishLocale,
                defaultTransition: Transition.cupertino,
                transitionDuration: const Duration(milliseconds: 300),
                theme: themeController.lightTheme,
                darkTheme: themeController.darkTheme,
                themeMode: themeController.themeMode,
                initialRoute: AppRoutes.initial,
                getPages: AppPages.routes,
                unknownRoute: AppPages.unknownRoute,
                builder: EasyLoading.init(
                  builder: (context, widget) {
                    return GestureDetector(
                      onTap: () =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      child: widget ?? const SizedBox(),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
