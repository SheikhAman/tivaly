import 'package:get/get.dart';
import '../../../core/routes/app_routes.dart';

class SplashController extends GetxController {
  bool _hasNavigated = false;

  @override
  void onInit() {
    super.onInit();
    _handleNavigation();
  }

  @override
  void onReady() {
    super.onReady();
    if (!_hasNavigated) {
      _handleNavigation();
    }
  }

  Future<void> _handleNavigation() async {
    if (_hasNavigated) return;
    _hasNavigated = true;

    // Fast, clean 1-second splash directly into IPTV dashboard
    await Future.delayed(const Duration(milliseconds: 1000));
    Get.offAllNamed(AppRoutes.dashboard);
  }
}
