import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../favorites/controllers/favorite_controller.dart';
import '../controllers/player_controller.dart';

class FavoriteButton extends GetView<FavoriteController> {
  const FavoriteButton(this.playerController, {super.key});

  final PlayerController playerController;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final channel = playerController.currentChannel.value;

      final isFavorite = controller.isFavorite(channel.id);

      return IconButton(
        onPressed: () {
          controller.toggleFavorite(channel);
        },
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: isFavorite ? Colors.red : Colors.white,
        ),
      );
    });
  }
}
