import 'package:get/get.dart';

import '../../../data/models/channel.dart';
import '../../../data/helpers/favorites_helper.dart';

/// Owns favorite-channel state: the list itself, membership checks, and
/// toggling. Registered once as a permanent controller in main() since
/// multiple screens (channel list, favorites tab, player) all need to read
/// and update it.
class FavoriteController extends GetxController {
  final RxList<Channel> favorites = <Channel>[].obs;
  final RxSet<String> _favoriteIds = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadFavorites();
  }

  bool isFavorite(String channelId) => _favoriteIds.contains(channelId);

  Future<void> _loadFavorites() async {
    final loaded = await FavoritesHelper.instance.getAll();
    favorites.assignAll(loaded);
    _favoriteIds
      ..clear()
      ..addAll(loaded.map((c) => c.id));
  }

  Future<void> toggleFavorite(Channel channel) async {
    await FavoritesHelper.instance.toggle(channel);
    await _loadFavorites();
  }
}
