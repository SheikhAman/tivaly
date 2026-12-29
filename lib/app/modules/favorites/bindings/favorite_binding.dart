import 'package:get/get.dart';
import '../controllers/favorite_controller.dart';

/// Registers FavoriteController as an app-wide permanent singleton.
class FavoriteBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<FavoriteController>()) {
      Get.put<FavoriteController>(FavoriteController(), permanent: true);
    }
  }
}
