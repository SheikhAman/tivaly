import 'package:get/get.dart';
import '../../favorites/controllers/favorite_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../search/controllers/search_controller.dart';
import '../../search/providers/search_provider.dart';
import '../../settings/controllers/settings_controller.dart';
import '../controllers/dashboard_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());

    // Tab dependencies
    Get.lazyPut<HomeController>(() => HomeController());

    if (!Get.isRegistered<FavoriteController>()) {
      Get.put<FavoriteController>(FavoriteController(), permanent: true);
    }

    Get.lazyPut<SearchProvider>(() => SearchProvider());
    Get.lazyPut<AppSearchController>(
      () => AppSearchController(searchProvider: Get.find<SearchProvider>()),
    );

    Get.lazyPut<SettingsController>(() => SettingsController());
  }
}
