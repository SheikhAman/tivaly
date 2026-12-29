import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../routes/app_pages.dart';
import '../../channel/widgets/channel_tile.dart';
import '../controllers/favorite_controller.dart';

class FavoritesView extends GetView<FavoriteController> {
  const FavoritesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: Obx(() {
        final favorites = controller.favorites;
        if (favorites.isEmpty) {
          return const Center(
            child: Text(
              'No favorites yet.\nTap the heart icon on any channel to save it.',
              textAlign: TextAlign.center,
            ),
          );
        }
        return ListView.builder(
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            final channel = favorites[index];
            return ChannelTile(
              channel: channel,
              onTap: () => Get.toNamed(
                Routes.PLAYER,
                arguments: {'channel': channel, 'playlist': favorites},
              ),
            );
          },
        );
      }),
    );
  }
}
