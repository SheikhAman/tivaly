import 'package:get/get.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/channel_model.dart';
import '../../../data/providers/iptv_provider.dart';
import '../../favorites/controllers/favorite_controller.dart';

class SearchProvider {
  final IptvProvider _iptvProvider;

  SearchProvider({IptvProvider? iptvProvider})
      : _iptvProvider = iptvProvider ?? IptvProvider.instance;

  Future<List<ChannelModel>> searchChannels(String query) async {
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) return [];

    final List<ChannelModel> results = [];
    final Set<String> seenIds = {};

    // 1. Search in Favorites first
    if (Get.isRegistered<FavoriteController>()) {
      for (final channel in FavoriteController.to.favorites) {
        if (channel.name.toLowerCase().contains(lower) ||
            channel.group.toLowerCase().contains(lower)) {
          if (seenIds.add(channel.id)) {
            results.add(channel);
          }
        }
      }
    }

    // 2. Search categories in parallel for fast response
    final categoryLists = await Future.wait(
      kCategories.map((category) async {
        try {
          return await _iptvProvider.getChannels(category);
        } catch (_) {
          return <ChannelModel>[];
        }
      }),
    );

    for (final channels in categoryLists) {
      for (final channel in channels) {
        if (channel.name.toLowerCase().contains(lower) ||
            channel.group.toLowerCase().contains(lower)) {
          if (seenIds.add(channel.id)) {
            results.add(channel);
          }
        }
        if (results.length >= 60) break;
      }
      if (results.length >= 60) break;
    }

    return results;
  }
}
