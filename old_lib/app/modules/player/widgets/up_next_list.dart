import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/player_controller.dart';

class UpNextList extends StatelessWidget {
  const UpNextList(this.controller, {super.key});

  final PlayerController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentChannel = controller.currentChannel.value;
      final playlist = controller.playlist;

      if (playlist.isEmpty) {
        return const Center(
          child: Text(
            'No channels available',
            style: TextStyle(color: Colors.white54),
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: playlist.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final channel = playlist[index];

          final isSelected = channel.id == currentChannel.id;

          return ListTile(
            dense: true,
            selected: isSelected,
            selectedTileColor: Colors.white10,
            leading: Icon(
              Icons.live_tv,
              color: isSelected ? Colors.redAccent : Colors.white54,
            ),
            title: Text(
              channel.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            trailing: isSelected
                ? const Icon(Icons.play_arrow, color: Colors.redAccent)
                : null,
            onTap: () {
              if (!isSelected) {
                controller.switchTo(channel);
              }
            },
          );
        },
      );
    });
  }
}
