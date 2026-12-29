import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../favorites/controllers/favorite_controller.dart';
import '../controllers/player_controller.dart';

class FavoriteButton extends StatelessWidget {
  final PlayerController playerController;

  const FavoriteButton(this.playerController, {super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteController = Get.isRegistered<FavoriteController>()
        ? FavoriteController.to
        : Get.put(FavoriteController(), permanent: true);

    return Obx(() {
      final channel = playerController.currentChannel.value;
      final isFavorite = favoriteController.isFavorite(channel.id);

      return IconButton(
        onPressed: () => favoriteController.toggleFavorite(channel),
        icon: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isFavorite ? Colors.redAccent : Colors.white,
          size: 26,
        ),
        tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      );
    });
  }
}
