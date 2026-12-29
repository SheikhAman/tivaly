import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';
import '../../../data/models/category_model.dart';
import '../../../data/providers/playlist_provider.dart';

class HomeController extends GetxController {
  final PlaylistProvider _playlistProvider;

  HomeController({PlaylistProvider? playlistProvider})
      : _playlistProvider = playlistProvider ?? PlaylistProvider();

  final RxList<CategoryModel> categories = <CategoryModel>[...kCategories].obs;
  final RxList<CategoryModel> customPlaylists = <CategoryModel>[].obs;
  final RxString selectedFilterKey = 'all'.obs;
  final RxBool isOnline = true.obs;

  StreamSubscription<dynamic>? _connectivitySub;

  List<CategoryModel> get visibleCategories {
    if (selectedFilterKey.value == 'all') {
      return categories;
    }
    if (selectedFilterKey.value == 'custom') {
      return customPlaylists;
    }
    return categories.where((c) => c.key == selectedFilterKey.value).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _watchConnectivity();
    loadCustomPlaylists();
  }

  Future<void> loadCustomPlaylists() async {
    final saved = await _playlistProvider.getCustomPlaylists();
    customPlaylists.assignAll(saved);
    categories.assignAll([...kCategories, ...saved]);
  }

  Future<void> addCustomPlaylist(String label, String url) async {
    final saved = await _playlistProvider.addPlaylist(label, url);
    customPlaylists.assignAll(saved);
    categories.assignAll([...kCategories, ...saved]);
  }

  Future<void> updateCustomPlaylist(
    String key,
    String label,
    String url,
  ) async {
    final saved = await _playlistProvider.updatePlaylist(key, label, url);
    customPlaylists.assignAll(saved);
    categories.assignAll([...kCategories, ...saved]);
  }

  Future<void> removeCustomPlaylist(String key) async {
    final saved = await _playlistProvider.removePlaylist(key);
    customPlaylists.assignAll(saved);
    categories.assignAll([...kCategories, ...saved]);
  }

  void setFilter(String key) {
    selectedFilterKey.value = key;
  }

  void _watchConnectivity() {
    Connectivity().checkConnectivity().then(_updateStatus);
    _connectivitySub =
        Connectivity().onConnectivityChanged.listen(_updateStatus);
  }

  void _updateStatus(dynamic result) {
    if (result is List<ConnectivityResult>) {
      isOnline.value = result.any((r) => r != ConnectivityResult.none);
    } else if (result is ConnectivityResult) {
      isOnline.value = result != ConnectivityResult.none;
    }
  }

  @override
  void onClose() {
    _connectivitySub?.cancel();
    super.onClose();
  }
}
