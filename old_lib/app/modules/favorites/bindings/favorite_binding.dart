import 'package:get/get.dart';

import '../controllers/favorite_controller.dart';

/// Registers FavoriteController as a permanent, app-wide singleton.
///
/// Used two ways:
///  - as GetMaterialApp's `initialBinding`, so it exists before the first
///    route (Home) even builds — Home's tab, ChannelTile, and the Player
///    screen all need it immediately.
///  - as the binding for the standalone Favorites route below, guarded by
///    isRegistered so re-navigating to it doesn't recreate (and reset) it.
class FavoriteBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FavoriteController>()) {
      Get.put<FavoriteController>(FavoriteController(), permanent: true);
    }
  }
}
