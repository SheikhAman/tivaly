import 'package:get/get.dart';
import '../../../data/models/channel_model.dart';
import '../../../data/providers/favorites_provider.dart';

/// Manages reactive favorite channel state across the app.
class FavoriteController extends GetxController {
  final FavoritesProvider provider;

  FavoriteController({FavoritesProvider? favoritesProvider})
      : provider = favoritesProvider ?? FavoritesProvider.instance;

  static FavoriteController get to => Get.find<FavoriteController>();

  final RxList<ChannelModel> favorites = <ChannelModel>[].obs;
  final RxSet<String> _favoriteIds = <String>{}.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadFavorites();
  }

  bool isFavorite(String channelId) => _favoriteIds.contains(channelId);

  Future<void> loadFavorites() async {
    isLoading.value = true;
    try {
      final loaded = await provider.getAll();
      favorites.assignAll(loaded);
      _favoriteIds
        ..clear()
        ..addAll(loaded.map((c) => c.id));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite(ChannelModel channel) async {
    await provider.toggle(channel);
    await loadFavorites();
  }
}
