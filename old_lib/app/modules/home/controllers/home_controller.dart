import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

/// Home-screen state: which bottom-nav tab is active, and whether the
/// device is currently online (surfaced as a banner over the categories
/// tab). Favorites data itself lives in FavoriteController, not here.
class HomeController extends GetxController {
  final RxInt tabIndex = 0.obs;
  final RxBool isOnline = true.obs;

  @override
  void onInit() {
    super.onInit();
    _watchConnectivity();
  }

  void changeTab(int index) => tabIndex.value = index;

  void _watchConnectivity() {
    Connectivity().checkConnectivity().then(_updateStatus);
    Connectivity().onConnectivityChanged.listen(_updateStatus);
  }

  void _updateStatus(dynamic result) {
    final results = result is List<ConnectivityResult>
        ? result
        : [result as ConnectivityResult];
    isOnline.value = results.any((r) => r != ConnectivityResult.none);
  }
}
