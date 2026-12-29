import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/models/channel.dart';
import '../../favorites/controllers/favorite_controller.dart';

class ChannelTile extends StatelessWidget {
  final Channel channel;
  final VoidCallback onTap;

  const ChannelTile({super.key, required this.channel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final favoriteController = Get.find<FavoriteController>();

    return Obx(() {
      final isFav = favoriteController.isFavorite(channel.id);
      return ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 48,
            height: 48,
            child: channel.logoUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: channel.logoUrl,
                    fit: BoxFit.contain,
                    placeholder: (_, __) => _fallbackIcon(context),
                    errorWidget: (_, __, ___) => _fallbackIcon(context),
                  )
                : _fallbackIcon(context),
          ),
        ),
        title: Text(channel.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(channel.group, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: IconButton(
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Colors.redAccent : null,
          ),
          onPressed: () => favoriteController.toggleFavorite(channel),
        ),
        onTap: onTap,
      );
    });
  }

  Widget _fallbackIcon(BuildContext context) => Container(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: const Icon(Icons.live_tv, size: 24),
      );
}
