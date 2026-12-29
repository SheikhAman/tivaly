import 'package:get/get.dart';
import '../../modules/channel/bindings/channel_binding.dart';
import '../../modules/channel/views/channel_view.dart';
import '../../modules/common/bindings/common_binding.dart';
import '../../modules/common/views/no_internet_view.dart';
import '../../modules/common/views/unknown_route_view.dart';
import '../../modules/common/views/webview_view.dart';
import '../../modules/dashboard/bindings/dashboard_binding.dart';
import '../../modules/dashboard/views/dashboard_view.dart';
import '../../modules/favorites/bindings/favorite_binding.dart';
import '../../modules/favorites/views/favorites_view.dart';
import '../../modules/home/bindings/home_binding.dart';
import '../../modules/home/views/home_view.dart';
import '../../modules/player/bindings/player_binding.dart';
import '../../modules/player/views/player_view.dart';
import '../../modules/search/bindings/search_binding.dart';
import '../../modules/search/views/search_view.dart';
import '../../modules/settings/bindings/settings_binding.dart';
import '../../modules/settings/views/settings_view.dart';
import '../../modules/splash/bindings/splash_binding.dart';
import '../../modules/splash/views/splash_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.initial;

  static final unknownRoute = GetPage(
    name: AppRoutes.unknownRoute,
    page: () => const UnknownRouteView(),
  );

  static final routes = [
    // Splash screen -> directly opens IPTV Dashboard (No login, no onboarding)
    GetPage(
      name: AppRoutes.initial,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),

    // Core IPTV Routes
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: AppRoutes.channel,
      page: () => const ChannelView(),
      binding: ChannelBinding(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: AppRoutes.player,
      page: () => const PlayerView(),
      binding: PlayerBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.favorites,
      page: () => const FavoritesView(showAppBar: true),
      binding: FavoriteBinding(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: AppRoutes.search,
      page: () => const SearchView(),
      binding: SearchBinding(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
      transition: Transition.cupertino,
    ),

    // Common
    GetPage(
      name: AppRoutes.noInternet,
      page: () => const NoInternetView(),
      binding: CommonBinding(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: AppRoutes.webview,
      page: () => const WebViewScreen(),
      binding: CommonBinding(),
      transition: Transition.cupertino,
    ),
  ];
}
